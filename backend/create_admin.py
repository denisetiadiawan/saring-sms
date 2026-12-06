"""Create the first SARING API account from environment variables."""

import os
import sqlite3
from getpass import getpass

from backend.auth_api import create_user


def main() -> None:
    user_id = os.environ.get("SARING_ADMIN_ID", "admin")
    password = getpass("Kata sandi admin (input tidak ditampilkan): ")
    try:
        create_user(user_id, password)
    except ValueError as error:
        raise SystemExit(str(error)) from error
    except sqlite3.IntegrityError as error:
        raise SystemExit(f"ID '{user_id}' sudah terdaftar di database.") from error
    print(f"Akun ID '{user_id.strip().lower()}' berhasil dibuat di database lokal.")


if __name__ == "__main__":
    main()
