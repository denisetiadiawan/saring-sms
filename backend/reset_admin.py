"""Create or reset the SARING admin account from secure terminal prompts."""

from __future__ import annotations

import hashlib
import os
import secrets
import sqlite3
from getpass import getpass

from backend.auth_api import (
    DB_PATH,
    ID_PATTERN,
    PBKDF2_ITERATIONS,
    _connect,
    initialize_database,
)


def main() -> None:
    user_id = os.environ.get("SARING_ADMIN_ID", "admin").strip().lower()
    if not ID_PATTERN.fullmatch(user_id):
        raise SystemExit("ID harus 3-64 karakter: huruf, angka, titik, garis bawah, atau tanda hubung.")

    password = getpass("Masukkan kata sandi admin baru (input tidak ditampilkan): ")
    confirmation = getpass("Ulangi kata sandi baru: ")
    if password != confirmation:
        raise SystemExit("Kata sandi tidak sama. Tidak ada perubahan yang disimpan.")
    if len(password) < 8:
        raise SystemExit("Kata sandi harus minimal 8 karakter. Tidak ada perubahan yang disimpan.")

    salt = secrets.token_bytes(16)
    password_hash = hashlib.pbkdf2_hmac(
        "sha256", password.encode("utf-8"), salt, PBKDF2_ITERATIONS
    )
    initialize_database()
    try:
        with _connect() as connection:
            existing = connection.execute(
                "SELECT 1 FROM users WHERE user_id = ?", (user_id,)
            ).fetchone()
            if existing:
                connection.execute(
                    "UPDATE users SET password_salt = ?, password_hash = ? WHERE user_id = ?",
                    (salt, password_hash, user_id),
                )
            else:
                connection.execute(
                    "INSERT INTO users(user_id, password_salt, password_hash, created_at) "
                    "VALUES (?, ?, ?, strftime('%s','now'))",
                    (user_id, salt, password_hash),
                )
            connection.execute("DELETE FROM sessions WHERE user_id = ?", (user_id,))
    except sqlite3.Error as error:
        raise SystemExit(f"Gagal memperbarui database autentikasi: {error}") from error

    print(f"Kata sandi untuk ID '{user_id}' berhasil diatur ulang.")
    print(f"Database yang diperbarui: {DB_PATH}")
    print("Masukkan kata sandi baru ini di aplikasi; jangan bagikan lewat chat atau screenshot.")


if __name__ == "__main__":
    main()
