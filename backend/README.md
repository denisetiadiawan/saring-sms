# Backend autentikasi SARING

API Python tanpa dependensi eksternal. Akun disimpan dalam SQLite; kata sandi tidak disimpan sebagai teks biasa, tetapi sebagai hash PBKDF2-HMAC-SHA256 dengan salt acak. Token sesi acak disimpan dalam database sebagai hash dan kedaluwarsa setelah 12 jam.

## Membuat akun admin

Jalankan dari `D:\recsys-umkm` di PowerShell. ID admin dipilih lewat environment variable; script meminta password tanpa menampilkannya:

```powershell
$env:SARING_ADMIN_ID = 'admin'
python -m backend.create_admin
```

Script meminta password tanpa menampilkannya. Masukkan password pilihanmu (misalnya yang sudah kamu berikan). File `backend/saring_auth.sqlite3` dibuat otomatis dan tidak boleh dimasukkan ke Git.

## Menjalankan API

```powershell
python -m backend.auth_api
```

API berjalan pada port `8765`. Endpoint:

- `GET /health` - cek server
- `POST /api/login` - JSON `{"id":"admin","password":"..."}`, mengembalikan bearer token
- `GET /api/me` - memvalidasi token pada header `Authorization: Bearer ...`
- `POST /api/change-password` - ubah password dengan password saat ini dan sesi aktif; semua sesi lama dicabut
- `POST /api/logout` - mencabut token

Untuk Android Emulator, aplikasi mengakses komputer host melalui `http://10.0.2.2:8765`. HP fisik harus memakai alamat IP LAN komputer, dan keduanya perlu berada di jaringan yang sama. HTTP tanpa TLS hanya untuk pengembangan lokal; sebelum dipakai di internet, pasang API di server HTTPS dan gunakan URL HTTPS dari aplikasi.
