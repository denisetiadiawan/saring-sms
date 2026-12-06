# SARING - Pemeriksa SMS

Aplikasi Android berbasis Flutter untuk memeriksa teks SMS berbahasa Indonesia secara manual. Aplikasi menyediakan model Multinomial Naive Bayes dan Logistic Regression dengan keluaran Normal, Penipuan, atau Promosi.

## Cara kerja dan batasan

- Pengguna menempelkan teks SMS sendiri; aplikasi tidak membaca kotak masuk atau mengirim teks ke server.
- Login memakai ID dan kata sandi yang diverifikasi oleh backend Python di folder `../backend`. Token sesi disimpan melalui penyimpanan aman platform Android.
- Saat sudah masuk, tekan ikon kunci di header untuk mengubah kata sandi. Form meminta kata sandi saat ini, kata sandi baru minimal 8 karakter, dan konfirmasi. Setelah sukses, aplikasi mengakhiri sesi supaya pengguna masuk lagi dengan kata sandi baru.
- Password hanya dipakai backend untuk verifikasi; aplikasi tidak menyimpannya. Backend menyimpan hash kata sandi dengan salt acak dan menggunakan token sesi kedaluwarsa.
- Jalankan backend sesuai petunjuk `../backend/README.md` sebelum login. URL default aplikasi `http://10.0.2.2:8765` untuk Android Emulator. Untuk ponsel fisik, gunakan alamat IP LAN komputer lewat `--dart-define=AUTH_API_BASE_URL=http://ALAMAT-IP-KOMPUTER:8765`.
- Koneksi HTTP hanya untuk pengembangan di jaringan lokal. Untuk pemakaian melalui internet, pasang backend pada hosting HTTPS dan ubah base URL aplikasi menjadi alamat HTTPS.
- TF-IDF dan model dijalankan di perangkat menggunakan `assets/sms_models.json`.
- Skor yang ditampilkan adalah keluaran model dan belum dikalibrasi sebagai probabilitas. Hasil dapat keliru dan bukan pengganti verifikasi pengirim melalui kanal resmi.
- Untuk mengubah model, perbarui JSON dari proses pelatihan yang terdokumentasi. Jangan melatih atau mengevaluasi model pada data uji.

## Persiapan

Proyek ini sudah memiliki Android runner di folder `android/`; tidak perlu menjalankan `flutter create` lagi. Buka folder `app` di Android Studio, pastikan Flutter/Dart dan Android SDK tersedia, lalu jalankan dari terminal proyek:

```powershell
flutter pub get
flutter doctor
flutter devices
```

Jika Flutter belum ada di `PATH` pada komputer ini, gunakan SDK yang sudah terpasang:

```powershell
& 'C:\xampp\htdocs\webpro_ci4\vendor\phpunit\phpunit\src\flutter\bin\flutter.bat' pub get
```

### Menyiapkan login backend

Buka dua terminal PowerShell dari folder `D:\recsys-umkm`.

Di terminal pertama, buat akun admin lalu jalankan API. Script meminta kata sandi secara tersembunyi:

```powershell
$env:SARING_ADMIN_ID = 'admin'
python -m backend.create_admin
python -m backend.auth_api
```

Di terminal kedua, jalankan aplikasi Flutter dari folder `app`:

```powershell
cd D:\recsys-umkm\app
flutter run
```

Emulator Android menggunakan alamat backend `10.0.2.2:8765` secara default. Backend harus tetap berjalan saat login digunakan. Detail API dan konfigurasi ponsel fisik ada di [`../backend/README.md`](../backend/README.md).

Pilih emulator di Android Studio Device Manager atau hubungkan ponsel dengan USB debugging, lalu jalankan:

```powershell
flutter run
```

## Pemeriksaan kode

```powershell
flutter analyze
flutter test
```

Test classifier memakai model fixture kecil untuk memeriksa dua algoritma, tiga label, dan teks yang tidak memiliki kata dalam kosakata. Widget test juga memeriksa layar utama dan alur menampilkan hasil.

## Membuat APK

APK debug untuk uji lokal:

```powershell
flutter build apk --debug
```

Untuk APK yang lebih kecil per arsitektur:

```powershell
flutter build apk --release --split-per-abi
```

Hasil build berada di `build/app/outputs/flutter-apk/`. Konfigurasi proyek saat ini menandatangani varian release dengan debug key agar mudah diuji. APK tersebut hanya untuk pengujian; sebelum distribusi publik, siapkan signing key release sendiri dan jangan simpan kata sandinya di repositori.

## Dataset dan atribusi

Model berasal dari dataset klasifikasi SMS Bahasa Indonesia yang dideskripsikan oleh Yudi Wibisono (2018). Cantumkan atribusi dan patuhi lisensi CC BY-SA 4.0 untuk dataset maupun adaptasinya: <https://yudiwbs.wordpress.com/2018/08/05/dataset-klasifikasi-bahasa-indonesia-sms-spam-klasifikasi-teks-dengan-scikit-learn/>. Untuk angka evaluasi penelitian, gunakan laporan evaluasi hasil holdout atau cross-validation; jangan menyamakan skor dari pesan contoh dengan hasil penelitian.

Proyek native Android lama tersimpan terpisah di `legacy_android_sms/` (tidak ikut dibangun oleh Flutter).
