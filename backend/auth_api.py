"""Small standard-library authentication API for the SARING Flutter app."""

from __future__ import annotations

import hashlib
import hmac
import json
import os
import re
import secrets
import sqlite3
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urlparse


ROOT = Path(__file__).resolve().parent
DB_PATH = Path(os.environ.get("SARING_AUTH_DB", ROOT / "saring_auth.sqlite3"))
HOST = os.environ.get("SARING_AUTH_HOST", "0.0.0.0")
PORT = int(os.environ.get("SARING_AUTH_PORT", "8765"))
SESSION_TTL_SECONDS = 12 * 60 * 60
PBKDF2_ITERATIONS = 310_000
MAX_BODY_BYTES = 8_192
ID_PATTERN = re.compile(r"^[a-zA-Z0-9_.-]{3,64}$")


def _connect(db_path: Path = DB_PATH) -> sqlite3.Connection:
    db_path.parent.mkdir(parents=True, exist_ok=True)
    connection = sqlite3.connect(db_path, timeout=10)
    connection.row_factory = sqlite3.Row
    connection.execute("PRAGMA foreign_keys = ON")
    return connection


def initialize_database(db_path: Path = DB_PATH) -> None:
    with _connect(db_path) as connection:
        connection.execute(
            """CREATE TABLE IF NOT EXISTS users (
                user_id TEXT PRIMARY KEY COLLATE NOCASE,
                password_salt BLOB NOT NULL,
                password_hash BLOB NOT NULL,
                created_at INTEGER NOT NULL
            )"""
        )
        connection.execute(
            """CREATE TABLE IF NOT EXISTS sessions (
                token_hash TEXT PRIMARY KEY,
                user_id TEXT NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
                expires_at INTEGER NOT NULL
            )"""
        )


def create_user(user_id: str, password: str, db_path: Path = DB_PATH) -> None:
    normalized_id = user_id.strip().lower()
    if not ID_PATTERN.fullmatch(normalized_id):
        raise ValueError("ID harus 3–64 karakter: huruf, angka, titik, garis bawah, atau tanda hubung.")
    if len(password) < 8:
        raise ValueError("Kata sandi harus minimal 8 karakter.")
    initialize_database(db_path)
    salt = secrets.token_bytes(16)
    password_hash = hashlib.pbkdf2_hmac(
        "sha256", password.encode("utf-8"), salt, PBKDF2_ITERATIONS
    )
    with _connect(db_path) as connection:
        connection.execute(
            "INSERT INTO users(user_id, password_salt, password_hash, created_at) VALUES (?, ?, ?, ?)",
            (normalized_id, salt, password_hash, int(time.time())),
        )


def authenticate(user_id: str, password: str, db_path: Path = DB_PATH) -> str | None:
    normalized_id = user_id.strip().lower()
    with _connect(db_path) as connection:
        user = connection.execute(
            "SELECT user_id, password_salt, password_hash FROM users WHERE user_id = ?",
            (normalized_id,),
        ).fetchone()
        if user is None:
            return None
        candidate = hashlib.pbkdf2_hmac(
            "sha256", password.encode("utf-8"), user["password_salt"], PBKDF2_ITERATIONS
        )
        if not hmac.compare_digest(candidate, user["password_hash"]):
            return None

        token = secrets.token_urlsafe(32)
        token_hash = hashlib.sha256(token.encode("ascii")).hexdigest()
        now = int(time.time())
        connection.execute("DELETE FROM sessions WHERE expires_at <= ?", (now,))
        connection.execute(
            "INSERT INTO sessions(token_hash, user_id, expires_at) VALUES (?, ?, ?)",
            (token_hash, user["user_id"], now + SESSION_TTL_SECONDS),
        )
        return token


def session_user(token: str, db_path: Path = DB_PATH) -> str | None:
    token_hash = hashlib.sha256(token.encode("utf-8")).hexdigest()
    now = int(time.time())
    with _connect(db_path) as connection:
        row = connection.execute(
            "SELECT user_id FROM sessions WHERE token_hash = ? AND expires_at > ?",
            (token_hash, now),
        ).fetchone()
        return row["user_id"] if row else None


def change_password(
    token: str,
    current_password: str,
    new_password: str,
    db_path: Path = DB_PATH,
) -> str | None:
    """Change a password; return an error message or None on success."""
    if len(new_password) < 8:
        return "Kata sandi baru harus minimal 8 karakter."

    token_hash = hashlib.sha256(token.encode("utf-8")).hexdigest()
    now = int(time.time())
    with _connect(db_path) as connection:
        session = connection.execute(
            "SELECT user_id FROM sessions WHERE token_hash = ? AND expires_at > ?",
            (token_hash, now),
        ).fetchone()
        if session is None:
            return "Sesi tidak valid atau sudah berakhir. Silakan masuk kembali."

        user = connection.execute(
            "SELECT password_salt, password_hash FROM users WHERE user_id = ?",
            (session["user_id"],),
        ).fetchone()
        candidate = hashlib.pbkdf2_hmac(
            "sha256", current_password.encode("utf-8"), user["password_salt"], PBKDF2_ITERATIONS
        )
        if not hmac.compare_digest(candidate, user["password_hash"]):
            return "Kata sandi saat ini salah."

        salt = secrets.token_bytes(16)
        password_hash = hashlib.pbkdf2_hmac(
            "sha256", new_password.encode("utf-8"), salt, PBKDF2_ITERATIONS
        )
        connection.execute(
            "UPDATE users SET password_salt = ?, password_hash = ? WHERE user_id = ?",
            (salt, password_hash, session["user_id"]),
        )
        # Revoke all sessions; require a fresh login with the new password.
        connection.execute("DELETE FROM sessions WHERE user_id = ?", (session["user_id"],))
    return None


def revoke_session(token: str, db_path: Path = DB_PATH) -> None:
    token_hash = hashlib.sha256(token.encode("utf-8")).hexdigest()
    with _connect(db_path) as connection:
        connection.execute("DELETE FROM sessions WHERE token_hash = ?", (token_hash,))


class AuthHandler(BaseHTTPRequestHandler):
    server_version = "SARINGAuth/1.0"

    def log_message(self, format: str, *args: object) -> None:
        # Avoid logging credentials, request bodies, or bearer tokens.
        super().log_message(format, *args)

    def _send_json(self, status: int, payload: dict[str, object]) -> None:
        body = json.dumps(payload).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.send_header("X-Content-Type-Options", "nosniff")
        self.end_headers()
        self.wfile.write(body)

    def _send_docs(self) -> None:
        body = b"""<!doctype html><html lang='id'><meta charset='utf-8'>
<meta name='viewport' content='width=device-width,initial-scale=1'>
<title>SARING Auth API</title><body style='font:16px system-ui;max-width:760px;margin:48px auto;padding:0 20px;color:#172a25'>
<h1>SARING - Auth API</h1><p>Backend login aktif. Untuk emulator Android, aplikasi memakai <code>10.0.2.2:8765</code>.</p>
<h2>Endpoint</h2><ul><li><code>GET /health</code> - status backend</li>
<li><code>POST /api/login</code> - JSON <code>{"id":"admin","password":"..."}</code>, menghasilkan token</li>
<li><code>GET /api/me</code> - validasi header <code>Authorization: Bearer &lt;token&gt;</code></li>
<li><code>POST /api/change-password</code> - ubah password dengan verifikasi password saat ini</li>
<li><code>POST /api/logout</code> - mencabut token</li></ul>
<p>Login harus dilakukan dari aplikasi. Jangan memasukkan password ke URL atau halaman ini.</p>
<p>HTTP hanya untuk pengujian lokal; gunakan HTTPS jika backend dipasang di internet.</p></body></html>"""
        self.send_response(200)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)

    def _read_json(self) -> dict[str, object] | None:
        try:
            length = int(self.headers.get("Content-Length", "0"))
        except ValueError:
            return None
        if length < 1 or length > MAX_BODY_BYTES:
            return None
        if "application/json" not in self.headers.get("Content-Type", "").lower():
            return None
        try:
            value = json.loads(self.rfile.read(length))
        except (UnicodeDecodeError, json.JSONDecodeError):
            return None
        return value if isinstance(value, dict) else None

    def _bearer_token(self) -> str | None:
        scheme, _, token = self.headers.get("Authorization", "").partition(" ")
        return token.strip() if scheme.lower() == "bearer" and token.strip() else None

    def do_GET(self) -> None:
        route = urlparse(self.path).path
        if route in ("/", "/docs"):
            self._send_docs()
            return
        if route == "/health":
            self._send_json(200, {"status": "ok"})
            return
        if route == "/api/me":
            token = self._bearer_token()
            user_id = session_user(token) if token else None
            if user_id is None:
                self._send_json(401, {"error": "Sesi tidak valid atau sudah berakhir."})
            else:
                self._send_json(200, {"id": user_id})
            return
        self._send_json(404, {"error": "Endpoint tidak ditemukan."})

    def do_POST(self) -> None:
        route = urlparse(self.path).path
        if route == "/api/login":
            data = self._read_json()
            if data is None or not isinstance(data.get("id"), str) or not isinstance(data.get("password"), str):
                self._send_json(400, {"error": "ID dan kata sandi wajib diisi."})
                return
            token = authenticate(data["id"], data["password"])
            if token is None:
                self._send_json(401, {"error": "ID atau kata sandi salah."})
            else:
                self._send_json(200, {"token": token, "token_type": "Bearer", "expires_in": SESSION_TTL_SECONDS})
            return
        if route == "/api/logout":
            token = self._bearer_token()
            if token:
                revoke_session(token)
            self._send_json(200, {"status": "signed_out"})
            return
        if route == "/api/change-password":
            data = self._read_json()
            if (
                data is None
                or not isinstance(data.get("current_password"), str)
                or not isinstance(data.get("new_password"), str)
            ):
                self._send_json(400, {"error": "Kata sandi saat ini dan kata sandi baru wajib diisi."})
                return
            token = self._bearer_token()
            if token is None:
                self._send_json(401, {"error": "Sesi tidak valid atau sudah berakhir."})
                return
            error = change_password(token, data["current_password"], data["new_password"])
            if error is not None:
                status = 400 if len(data["new_password"]) < 8 else 401
                self._send_json(status, {"error": error})
            else:
                self._send_json(200, {"status": "password_changed"})
            return
        self._send_json(404, {"error": "Endpoint tidak ditemukan."})


def main() -> None:
    initialize_database()
    server = ThreadingHTTPServer((HOST, PORT), AuthHandler)
    print(f"SARING auth API aktif pada http://{HOST}:{PORT}")
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\nServer dihentikan.")
    finally:
        server.server_close()


if __name__ == "__main__":
    main()
