# Audit awal dataset SMS Bahasa Indonesia

## Sumber dan lisensi

- Berkas: `data/sms/dataset_sms_spam_v1.csv`
- Dokumentasi yang disertakan: `data/sms/penjelasan.txt`
- Dataset diperkenalkan oleh Yudi Wibisono sebagai dataset klasifikasi SMS Bahasa Indonesia. Halaman sumber menyebut tiga kelas dan 1.143 instance: [Dataset Klasifikasi Bahasa Indonesia (SMS Spam)](https://yudiwbs.wordpress.com/2018/08/05/dataset-klasifikasi-bahasa-indonesia-sms-spam-klasifikasi-teks-dengan-scikit-learn/).
- `penjelasan.txt` menyatakan lisensi Creative Commons Attribution-ShareAlike 4.0 (CC BY-SA 4.0), versi dataset 1.0 (Agustus 2018), serta memberi atribusi yang perlu dicantumkan dalam publikasi.

## Struktur dan pemeriksaan aktual

CSV memiliki dua kolom:

| Kolom | Arti |
|---|---|
| `Teks` | Isi SMS |
| `label` | Kode kategori SMS |

Pemetaan kode kategori dari `penjelasan.txt`:

| Kode | Kategori | Jumlah | Persentase |
|---:|---|---:|---:|
| 0 | Normal | 569 | 49,8% |
| 1 | Penipuan/fraud | 335 | 29,3% |
| 2 | Promosi | 239 | 20,9% |
| **Total** |  | **1.143** | **100%** |

> Pemeriksaan file menemukan 1.143 baris data, tanpa isi teks kosong dan tanpa label kosong. Terdapat satu teks duplikat tambahan; kedua baris duplikat itu berlabel Normal. Jadi terdapat 1.142 teks unik secara persis. Pemeriksaan ini mendeteksi duplikat persis saja; kemiripan teks belum diaudit.

## Penanganan pada aplikasi

- Aplikasi membaca CSV bawaan dari `data/sms/dataset_sms_spam_v1.csv`.
- Label kode ditampilkan sebagai Normal, Penipuan, dan Promosi berdasarkan dokumentasi dataset.
- Teks kosong dibuang dan teks duplikat persis dibuang sebelum pembagian train-test.
- Pipeline TF-IDF dilatih hanya pada data latih, lalu diterapkan pada data uji.
- Pembagian data menggunakan stratifikasi agar proporsi kelas dipertahankan.

## Batasan dan pekerjaan tersisa

- Dataset berasal dari 2018. Hasil evaluasi hanya mendukung klaim performa pada dataset ini, bukan jaminan deteksi modus penipuan terbaru.
- Distribusi kelas tidak seimbang sempurna; karena itu macro precision, macro recall, macro F1, dan metrik kelas Penipuan perlu dilaporkan bersama accuracy.
- Belum ada hasil eksperimen yang dicatat. Jangan menulis algoritma mana yang lebih unggul sebelum menjalankan evaluasi dengan protokol yang ditetapkan.
- Lisensi meminta atribusi dan berbagi adaptasi dengan lisensi yang sama; pastikan ketentuan ini diikuti ketika dataset atau adaptasinya dibagikan.
- Pemeriksaan kualitas lanjutan yang disarankan: tinjau teks anomali, duplikasi setelah normalisasi, dan distribusi panjang SMS.
