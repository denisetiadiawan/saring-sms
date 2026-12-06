# Evaluasi awal model klasifikasi SMS

## Protokol eksperimen

- Dataset: `data/sms/dataset_sms_spam_v1.csv`
- Kolom masukan: `Teks`; target: `label` yang dipetakan menjadi Normal, Penipuan, dan Promosi.
- Baris awal: 1.143. Satu teks duplikat persis dengan label sama dibuang, sehingga tersisa 1.142 SMS unik.
- Pembagian: 80% data latih dan 20% data uji, stratified, `random_state=42`.
- Jumlah: 913 SMS latih dan 229 SMS uji.
- Fitur: TF-IDF dipelajari hanya dari data latih dalam scikit-learn Pipeline.
- Model: Multinomial Naive Bayes dan Logistic Regression (`max_iter=2000`).

## Hasil pada satu holdout split

| Model | Accuracy | Macro precision | Macro recall | Macro F1 |
|---|---:|---:|---:|---:|
| Multinomial Naive Bayes | 0,9258 | 0,9128 | 0,9078 | **0,9102** |
| Logistic Regression | 0,9170 | 0,9052 | 0,8919 | 0,8980 |

### Hasil kelas Penipuan

| Model | Precision | Recall | F1 | Support |
|---|---:|---:|---:|---:|
| Multinomial Naive Bayes | 0,9091 | 0,8955 | 0,9023 | 67 |
| Logistic Regression | 0,9077 | 0,8806 | 0,8939 | 67 |

### Confusion matrix

Urutan baris dan kolom: Normal, Penipuan, Promosi. Baris menunjukkan kelas sebenarnya; kolom menunjukkan prediksi.

**Multinomial Naive Bayes**

| Aktual  Prediksi | Normal | Penipuan | Promosi |
|---|---:|---:|---:|
| Normal | 111 | 1 | 2 |
| Penipuan | 3 | 60 | 4 |
| Promosi | 2 | 5 | 41 |

**Logistic Regression**

| Aktual  Prediksi | Normal | Penipuan | Promosi |
|---|---:|---:|---:|
| Normal | 112 | 0 | 2 |
| Penipuan | 4 | 59 | 4 |
| Promosi | 3 | 6 | 39 |

## Repeated stratified cross-validation

Sebagai pemeriksaan kestabilan, kedua pipeline juga dievaluasi dengan **5-fold stratified cross-validation yang diulang 5 kali** (25 hasil fold per model, seed 42). TF-IDF tetap berada di dalam pipeline, sehingga setiap fold hanya mempelajari TF-IDF dari bagian latih fold tersebut. Angka berikut adalah **rata-rata ± simpangan baku** dari 25 fold; simpangan baku bukan interval kepercayaan.

| Model | Accuracy | Macro precision | Macro recall | Macro F1 | Precision Penipuan | Recall Penipuan |
|---|---:|---:|---:|---:|---:|---:|
| Multinomial Naive Bayes | 0,9313 ± 0,0159 | 0,9235 ± 0,0179 | 0,9202 ± 0,0207 | **0,9211 ± 0,0189** | 0,9278 ± 0,0334 | **0,8913 ± 0,0403** |
| Logistic Regression | 0,9256 ± 0,0185 | **0,9247 ± 0,0176** | 0,9068 ± 0,0233 | 0,9142 ± 0,0204 | **0,9478 ± 0,0323** | 0,8794 ± 0,0489 |

## Interpretasi yang dapat dilaporkan

Pada satu holdout split, Multinomial Naive Bayes memperoleh accuracy dan Macro F1 lebih tinggi daripada Logistic Regression. Hasil repeated cross-validation menunjukkan pola rata-rata serupa untuk accuracy, macro recall, dan macro F1, sedangkan Logistic Regression memiliki macro precision dan precision kelas Penipuan sedikit lebih tinggi. Naive Bayes memiliki recall kelas Penipuan sedikit lebih tinggi. Selisihnya relatif kecil dibanding variasi antarfold; hasil ini tidak membuktikan perbedaan yang signifikan secara statistik atau bahwa satu model selalu unggul.

## Batasan dan langkah lanjutan

- Hasil holdout hanya satu pembagian; estimasi repeated cross-validation lebih informatif, tetapi fold-fold berulang berasal dari dataset yang sama dan bukan sampel independen.
- Dataset hanya berisi 1.142 SMS unik dan berasal dari 2018. Hasil tidak menjamin kinerja pada pesan atau modus penipuan masa kini.
- Analisis kesalahan awal dicatat di `reports/sms_error_analysis.md`; validasi pada data SMS yang lebih baru masih diperlukan sebelum membuat klaim penggunaan operasional.
- Rincian pasangan kelas yang tertukar ada di `reports/sms_error_analysis.md`.
- Jangan menyebut skor ini sebagai jaminan keamanan atau akurasi operasional aplikasi.
