# Proyek klasifikasi SMS

## Status

- Aplikasi demo berada di `sms_app.py` dan terpisah dari notebook serta data proyek rekomendasi.
- Dataset SMS disimpan di `data/sms/dataset_sms_spam_v1.csv`; keterangan label dan lisensi ada di `data/sms/penjelasan.txt`.
- Aplikasi memuat dataset tersebut secara otomatis. Kolom `Teks` dan `label` dipilih secara default; label 0/1/2 ditampilkan sebagai Normal/Penipuan/Promosi sesuai keterangan dataset.
- Aplikasi juga tetap menyediakan opsi mengunggah CSV lain.
- Antarmuka memakai tema terang, legenda visual untuk tiga kategori SMS, form pemeriksaan pesan, dan tab terpisah untuk hasil evaluasi serta ringkasan data.
- Halaman evaluasi dan dataset dilengkapi keterangan metrik dan ringkasan jumlah kategori agar hasil mudah dibaca.
- Tab evaluasi menyediakan holdout split dan tombol untuk menghitung repeated stratified 5-fold CV sebanyak 5 kali; hasil CV dihitung saat diminta dan di-cache untuk sesi yang sama.
- Metrik holdout dihitung pada data uji. Pipeline untuk mencoba pesan kemudian dilatih ulang memakai seluruh data berlabel.
- Pipeline membandingkan Multinomial Naive Bayes dan Logistic Regression dengan TF-IDF. Data uji dipisahkan secara stratified; TF-IDF hanya dipelajari dari data latih melalui `Pipeline`.
- Hasil yang ditampilkan mencakup accuracy, macro precision/recall/F1, confusion matrix, dan skor per kelas.
- Audit struktur, label, kelas, lisensi, dan duplikasi dicatat di `reports/sms_dataset_audit.md`.
- Aplikasi menghapus satu duplikasi teks persis sebelum pembagian train-test.
- Evaluasi holdout 80:20 dan repeated stratified 5-fold CV (5 pengulangan) sudah dijalankan; metode, hasil, dan batasannya dicatat di `reports/sms_model_comparison.md`.
- Analisis jumlah salah klasifikasi dan tinjauan terbatas contoh holdout dicatat di `reports/sms_error_analysis.md`; teks mentah tidak disalin ke laporan.
- Skrip evaluasi yang dapat dijalankan ulang tersedia di `scripts/evaluate_sms.py` dan `scripts/evaluate_sms_cv.py`.
- Proyek Android native terpisah disiapkan di `android_sms/`, menggunakan Jetpack Compose dan aset model lokal untuk inferensi offline. Pengguna menempelkan SMS sendiri; aplikasi tidak membaca inbox.
- Model Multinomial Naive Bayes, Logistic Regression, dan bobot TF-IDF untuk APK diekspor ke `android_sms/app/src/main/assets/sms_models.json` dari seluruh 1.142 baris unik.

## Cara menjalankan

Buka terminal di folder `backend\ml`. Environment aplikasi SMS yang terpisah ada di `.venv-sms`. Untuk membuka aplikasi:

```powershell
..\..\.venv-sms\Scripts\python.exe -m streamlit run sms_app.py
```

Dataset bawaan akan dimuat dari `data/sms/`. Untuk mengulang evaluasi awal:

```powershell
..\..\.venv-sms\Scripts\python.exe scripts\evaluate_sms.py
```

Dependency tercantum di `requirements-sms.txt`; instal ulang hanya jika environment baru dibuat atau dependency berubah. Jangan mengubah dataset lama di `data/raw/`.

## Aplikasi Android

Proyek Android native disimpan terpisah dari aplikasi Streamlit. Aplikasi utama kini Flutter di folder `app/` (lihat `app/README.md`); proyek native lama diarsipkan di `app/legacy_android_sms/`. Untuk memperbarui model dari dataset, jalankan `..\..\.venv-sms\Scripts\python.exe scripts\export_sms_models_for_android.py` dari folder `backend\ml` (hasil ditulis ke `app/assets/sms_models.json`).

## Langkah penelitian berikutnya

1. Tinjau tampilan aplikasi di browser dan coba pesan contoh dari setiap kategori.
2. Tambahkan pemeriksaan teks mirip/duplikat setelah normalisasi dan pertimbangkan validasi pada data lebih baru.
3. Susun jurnal dengan protokol, hasil yang benar-benar terukur, interpretasi, atribusi dataset, dan batasan.

## Batasan

Prediksi model adalah bantuan penyaringan, bukan kepastian. Skor tertinggi dari `predict_proba` bukan jaminan probabilitas yang terkalibrasi. Aplikasi ini tidak membaca SMS perangkat secara otomatis.
