# SARING — Sistem Klasifikasi SMS

Proyek dibagi menjadi 2 folder utama:

```
recsys-umkm/
├── backend/                 # Semua kode sisi server & machine learning
│   ├── auth_api.py          # API login (port 8765)
│   ├── create_admin.py      # Membuat akun admin
│   ├── reset_admin.py       # Reset akun admin
│   ├── README.md            # Dokumentasi API
│   └── ml/                  # Dataset, pelatihan & evaluasi model
│       ├── data/sms/        # Dataset SMS
│       ├── scripts/         # Evaluasi & ekspor model ke aplikasi
│       ├── reports/         # Laporan evaluasi & jurnal
│       ├── deployment/      # Paket deploy Streamlit
│       ├── sms_app.py       # Demo web Streamlit
│       └── requirements-sms.txt
└── app/                     # Aplikasi mobile Flutter
    ├── lib/ test/ assets/ android/
    ├── README.md
    └── legacy_android_sms/  # Proyek Android native lama (arsip)
```

## Menjalankan

1. **Backend API** (dari `D:\recsys-umkm`):
   ```powershell
   python -m backend.auth_api
   ```
2. **Aplikasi Flutter** (dari `D:\recsys-umkm\app`):
   ```powershell
   flutter run
   ```
3. **Demo Streamlit / skrip ML** (dari `D:\recsys-umkm\backend\ml`):
   ```powershell
   ..\..\.venv-sms\Scripts\python.exe -m streamlit run sms_app.py
   ..\..\.venv-sms\Scripts\python.exe scripts\export_sms_models_for_android.py   # update app/assets/sms_models.json
   ```
