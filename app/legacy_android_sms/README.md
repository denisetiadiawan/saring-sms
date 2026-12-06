# Pemeriksa SMS Android

APK Android sederhana untuk memeriksa teks SMS yang ditempel pengguna. Kedua model dan TF-IDF berjalan lokal di perangkat; aplikasi tidak meminta izin membaca SMS dan tidak mengirim teks ke server. Model disimpan dalam `app/src/main/assets/sms_models.json`.

## Buat model lokal dari dataset

Dari folder utama proyek, jalankan:

```powershell
.\.venv-sms\Scripts\python.exe scripts\export_sms_models_for_android.py
```

Perintah ini membuat `app/src/main/assets/sms_models.json` berdasarkan dataset lokal. Jangan bagikan artefak ini jika lisensi dataset melarang redistribusi.

## Buka dan buat APK

1. Di Android Studio, pilih **File > Open**, lalu pilih folder `D:\recsys-umkm\android_sms` (folder yang berisi `settings.gradle.kts`). Pilih **New Window** jika ditanya.
2. Tunggu Gradle mengunduh Gradle 8.13 dan dependency proyek.
3. Jika diminta, pasang Android SDK platform 36 dan pilih JDK 17 melalui pengaturan Android Studio.
4. Tunggu Gradle Sync selesai, lalu pilih **Build > Build Bundle(s) / APK(s) > Build APK(s)**.
5. APK debug berada di `app/build/outputs/apk/debug/app-debug.apk`.

Proyek ini memakai Jetpack Compose dan butuh koneksi internet saat Gradle pertama kali mengunduh dependency. Gradle Wrapper 8.13 sudah disertakan. Setelah dependency terunduh dan APK dibuat, aplikasi klasifikasi berjalan offline. Android Studio harus mendukung Android Gradle Plugin 8.13.2. Pastikan Android Studio memakai JDK 17.

## Catatan penelitian

APK memakai model yang dilatih ulang pada seluruh 1.142 baris unik agar bisa memberi prediksi untuk teks baru. Angka evaluasi penelitian tetap berasal dari pembagian train-test dan repeated cross-validation yang dilaporkan terpisah; hasil pada pesan contoh buatan tidak menggantikan evaluasi tersebut. Skor yang ditampilkan adalah keluaran model, bukan probabilitas yang terkalibrasi.
