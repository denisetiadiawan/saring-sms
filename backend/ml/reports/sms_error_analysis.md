# Analisis kesalahan pada holdout

Analisis memakai konfigurasi yang sama dengan evaluasi holdout: deduplikasi teks persis, split stratified 80:20, seed 42. Teks SMS tidak disalin ke laporan ini; hanya jumlah kesalahan yang dicatat.

## Jumlah prediksi salah per pasangan kelas

| Kelas sebenarnya | Prediksi keliru | Naive Bayes | Logistic Regression |
|---|---|---:|---:|
| Normal | Penipuan | 1 | 0 |
| Normal | Promosi | 2 | 2 |
| Penipuan | Normal | 3 | 4 |
| Penipuan | Promosi | 4 | 4 |
| Promosi | Normal | 2 | 3 |
| Promosi | Penipuan | 5 | 6 |
| **Total prediksi salah** |  | **17** | **19** |

## Pembacaan awal

- Kedua model paling sering menukar kategori Penipuan dan Promosi: 9 kasus untuk Naive Bayes dan 10 untuk Logistic Regression jika dihitung dua arah.
- Pesan Penipuan yang terlewat berjumlah 7 untuk Naive Bayes (3 diprediksi Normal, 4 Promosi) dan 8 untuk Logistic Regression (4 Normal, 4 Promosi).
- Prediksi Penipuan yang keliru berjumlah 6 untuk masing-masing model (pesan Normal atau Promosi diprediksi Penipuan).
- Pola jumlah ini mengisyaratkan bahwa batas antara promosi dan penipuan masih sulit bagi kedua model. Ini inferensi dari confusion matrix; sampel teks holdout sudah ditinjau terbatas untuk memahami kemungkinan tumpang tindih bahasanya.

## Catatan dari pemeriksaan contoh

Sampel holdout ditinjau secara lokal; tautan, email, dan rangkaian angka disamarkan, dan teks mentah tidak dimasukkan ke laporan.

- Beberapa SMS Normal yang diprediksi sebagai Promosi berupa pemberitahuan paket/masa aktif atau informasi pemakaian operator. Bentuk bahasanya mirip pesan pemasaran walau label dataset-nya Normal.
- Beberapa SMS Penipuan yang diprediksi sebagai Normal memakai gaya percakapan informal. Salah satunya menyebut nomor baru dan perubahan rekening; pola bahasanya berbeda dari SMS promosi massal.
- Ada SMS berlabel Penipuan yang diprediksi sebagai Promosi karena membahas bonus internet atau SMS setelah isi ulang. Sebaliknya, sebagian SMS Promosi yang diprediksi sebagai Penipuan mengandung ajakan aktivasi rekening/PIN atau tawaran gratis.
- Temuan contoh ini mendukung adanya tumpang tindih gaya bahasa dan kemungkinan batas label yang tidak selalu mudah. Karena hanya sebagian kecil contoh yang ditinjau, ini bukan analisis menyeluruh tentang semua pesan yang salah.

## Batasan

Analisis ini hanya berlaku pada 229 SMS holdout dan belum menjelaskan alasan linguistik di balik kesalahan. Pemeriksaan contoh secara manual perlu dilakukan sebelum menyimpulkan pola kata atau jenis pesan tertentu.
