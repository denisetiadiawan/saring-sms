| Harap mengisi tabel ini, Tabel ini digunakan untuk keperluan mempercepat komunikasi administrasi saja, akan dihapus oleh team editor saat dikirim ke reviewer. | |
| :--- | :--- |
| **Nama Kontak** | Deni Setiawan |
| **Nomor WA** | [Isi Nomor WhatsApp Aktif] |
| **Prodi/Jurusan** | Informatika (S1) |
| **Perguruan Tinggi** | Universitas Bina Sarana Informatika (UBSI) |

---

# **Implementasi Algoritma Multinomial Naive Bayes dan Logistic Regression Berbasis TF-IDF pada Aplikasi Mobile Pemeriksa SMS (SARING)**

# ***Implementation of TF-IDF Based Multinomial Naive Bayes and Logistic Regression Algorithms in a Mobile SMS Inspector Application (SARING)***

**Deni Setiawan, [Nama Anggota 1], [Nama Anggota 2], Findi Ayu Sariasih, Jajang Jaya Purnama, Khoirun Nisa**  
Program Studi Informatika, Fakultas Teknik dan Informatika, Universitas Bina Sarana Informatika (UBSI)  
Kampus Kaliabang, Bekasi, Jawa Barat, Indonesia  
15241144@bsi.ac.id; findi.fav@bsi.ac.id; jajang.jjp@bsi.ac.id; khoirun.khn@bsi.ac.id

---

## **ABSTRAK**

Penyebaran pesan singkat (*Short Message Service* atau SMS) yang memuat modus penipuan (*smishing*) dan promosi komersial tanpa izin masih menjadi ancaman keamanan siber dan gangguan privasi bagi pengguna telepon seluler di Indonesia. Pengguna awam sering kali kesulitan membedakan antara pesan layanan resmi, penawaran promosi, dan rekayasa sosial penipuan karena kemiripan pola bahasa yang digunakan. Penelitian ini bertujuan membandingkan kinerja algoritma *Multinomial Naive Bayes* dan *Logistic Regression* berbasis ekstraksi fitur *Term Frequency–Inverse Document Frequency* (TF-IDF) untuk mengklasifikasikan SMS berbahasa Indonesia ke dalam tiga kelas (*Normal*, *Penipuan*, dan *Promosi*), sekaligus mengintegrasikannya ke dalam aplikasi *mobile* bernama SARING. Pendekatan penelitian menggabungkan metode kuantitatif eksperimental dengan *Software Development Life Cycle* (SDLC) pada 1.143 baris dataset SMS publik berbahasa Indonesia yang setelah diaudit dan dideduplikasi menghasilkan 1.142 pesan unik, terbagi secara *stratified* 80:20 menjadi 913 data latih dan 229 data uji, serta diuji kestabilannya menggunakan *repeated stratified 5-fold cross-validation* sebanyak 5 pengulangan (25 *fold*). Seluruh bobot kosakata (4.951 kata) dan parameter kedua model diekspor ke format JSON untuk dieksekusi secara lokal di perangkat (*on-device inference*) pada aplikasi Android berbasis Flutter yang dilengkapi *backend* autentikasi Python dan SQLite dengan pengamanan *hash* PBKDF2-HMAC-SHA256. Hasil pengujian *holdout* menunjukkan bahwa *Multinomial Naive Bayes* mencapai *accuracy* 92,58% dan *macro F1-score* 91,02%, unggul tipis dibandingkan *Logistic Regression* yang memperoleh *accuracy* 91,70% dan *macro F1-score* 89,80%. Pada evaluasi 25 *fold cross-validation*, *Multinomial Naive Bayes* menghasilkan rata-rata *macro F1-score* 92,11% ± 1,89% dan *recall* kelas *Penipuan* 89,13% ± 4,03%, sedangkan *Logistic Regression* mencatat *precision* kelas *Penipuan* lebih tinggi sebesar 94,78% ± 3,23%. Seluruh 10 skenario pengujian otomatis unit dan *widget* Flutter serta verifikasi kontrak *endpoint* autentikasi berhasil lulus 100%, membuktikan bahwa aplikasi SARING mampu menyajikan deteksi dini SMS mencurigakan secara cepat dengan tetap menjaga privasi teks di perangkat pengguna.

**Kata kunci:** Klasifikasi SMS; *Multinomial Naive Bayes*; *Logistic Regression*; TF-IDF; *Inferensi Lokal*; Flutter

---

## **ABSTRACT**

*The proliferation of Short Message Service (SMS) texts containing fraudulent schemes (smishing) and unsolicited commercial promotions remains a persistent cybersecurity threat and privacy nuisance for mobile phone users in Indonesia. Ordinary users frequently struggle to distinguish between legitimate service notifications, promotional offers, and social engineering fraud due to overlapping linguistic patterns. This study aims to compare the performance of Multinomial Naive Bayes and Logistic Regression algorithms using Term Frequency–Inverse Document Frequency (TF-IDF) feature extraction to classify Indonesian SMS messages into three categories (Normal, Fraud, and Promotion), and to integrate the trained models into a mobile application named SARING. An experimental quantitative approach combined with a Software Development Life Cycle (SDLC) was applied to a public dataset of 1,143 Indonesian SMS records, which yielded 1,142 unique messages after exact deduplication. The dataset was partitioned using an 80:20 stratified split into 913 training and 229 testing samples and further validated through 5-repeat stratified 5-fold cross-validation (25 folds). The learned vocabulary (4,951 terms) and parameters of both models were serialized into a portable JSON artifact for on-device inference within a Flutter-based Android client paired with a Python and SQLite authentication backend secured via PBKDF2-HMAC-SHA256 password hashing. On the holdout test set, Multinomial Naive Bayes achieved an accuracy of 92.58% and a macro F1-score of 91.02%, slightly outperforming Logistic Regression, which obtained an accuracy of 91.70% and a macro F1-score of 89.80%. Across 25 cross-validation folds, Multinomial Naive Bayes recorded a mean macro F1-score of 92.11% ± 1.89% and a Fraud recall of 89.13% ± 4.03%, whereas Logistic Regression achieved a higher Fraud precision of 94.78% ± 3.23%. All 10 automated Flutter unit and widget tests as well as backend authentication endpoint checks passed completely, demonstrating that SARING provides a privacy-preserving, on-device decision-support tool for screening suspicious SMS messages.*

**Keywords:** SMS Classification; *Multinomial Naive Bayes*; *Logistic Regression*; TF-IDF; *On-Device Inference*; Flutter

---

## **PENDAHULUAN**

Layanan pesan singkat (*Short Message Service* atau SMS) tetap menjadi salah satu kanal komunikasi utama yang melekat langsung pada nomor telepon seluler untuk pengiriman kode *One-Time Password* (OTP), notifikasi transaksi perbankan, informasi operator telekomunikasi, maupun komunikasi personal [1], [2]. Namun, sifat SMS yang dapat dikirim secara langsung tanpa memerlukan persetujuan pertemanan menjadikannya sasaran empuk bagi penyebaran pesan promosi komersial tanpa izin (*spam*) serta tindak kejahatan penipuan berbasis rekayasa sosial (*SMS phishing* atau *smishing*) [3], [4]. Di Indonesia, pesan penipuan sering kali disamarkan menyerupai pengumuman pemenang undian resmi, peringatan pemblokiran rekening bank, tagihan pinjaman daring, hingga pemberitahuan transfer dana dengan gaya bahasa yang persuasif dan mendesak [5], [6]. Di sisi lain, pesan promosi dari operator maupun pelaku usaha juga kerap menggunakan kosakata seperti bonus, kuota gratis, diskon, dan hadiah yang secara leksikal beririsan dengan pesan penipuan. Akibatnya, pengguna awam yang menilai pesan secara manual berisiko mengalami kerugian finansial akibat *smishing* atau justru mengabaikan informasi layanan yang sah [7].

Perkembangan di bidang *Artificial Intelligence* (AI) dan *Machine Learning* (ML), khususnya pemrosesan bahasa alami (*Natural Language Processing* atau NLP), memungkinkan komputer mempelajari pola distribusi kata dari korpus SMS berlabel untuk melakukan penyaringan otomatis [8], [9]. Dalam representasi teks, metode *Term Frequency–Inverse Document Frequency* (TF-IDF) menjadi teknik pembobotan fitur yang banyak diandalkan karena kemampuannya memberikan bobot tinggi pada kata-kata spesifik yang bersifat diskriminatif sekaligus menekan bobot kata umum yang muncul di hampir seluruh dokumen [10], [11]. Berbagai studi terkini menunjukkan bahwa penggabungan ekstraksi fitur TF-IDF dengan algoritma pembelajaran mesin klasik seperti *Multinomial Naive Bayes* (MNB) dan *Logistic Regression* (LR) mampu menghasilkan akurasi yang sangat kompetitif dengan kebutuhan komputasi yang jauh lebih ringan dibandingkan arsitektur *deep learning* atau *transformer* berukuran besar [12], [13], [14]. Studi komparatif oleh Raharja dkk. [2] serta Sutriawan dkk. [10] mengonfirmasi efektivitas *Naive Bayes* dan *Logistic Regression* pada klasifikasi SMS, sementara kajian terbaru oleh Salman dkk. [4] dan Al-Kabbi dkk. [8] menekankan pentingnya protokol ekstraksi fitur yang bebas dari kebocoran data (*data leakage*) agar metrik evaluasi benar-benar mencerminkan kemampuan generalisasi model.

Meskipun berbagai penelitian terdahulu telah membandingkan algoritma *Naive Bayes* dan *Logistic Regression* pada tugas klasifikasi SMS [2], [5], [15], terdapat tiga celah penelitian (*research gap*) yang perlu dijembatani. Pertama, sebagian besar studi memfokuskan klasifikasi secara biner (*spam* lawan *ham*), padahal dalam konteks berbahasa Indonesia pemisahan tiga kelas secara spesifik—yaitu *Normal*, *Penipuan*, dan *Promosi*—sangat krusial karena tingkat risiko keamanan antara pesan promosi komersial dan pesan penipuan sangat berbeda [1], [6]. Kedua, evaluasi model sering kali hanya mengandalkan satu kali pembagian data uji (*single holdout split*) tanpa pelaporan stabilitas lintas *fold* (*repeated stratified cross-validation*) dan tanpa membedah matriks kebingungan (*confusion matrix*) secara mendalam pada kelas *Penipuan* [16]. Ketiga, mayoritas penelitian berhenti pada tahap eksperimen di *notebook* atau mengandalkan pengiriman teks SMS ke server eksternal untuk diprediksi, yang justru menimbulkan risiko privasi baru apabila pengguna harus mengunggah isi pesan pribadinya ke jaringan internet [17].

Berdasarkan latar belakang dan celah penelitian tersebut, penelitian ini merumuskan tiga permasalahan utama: (1) bagaimana merancang *pipeline* prapemrosesan data dan ekstraksi fitur TF-IDF yang bebas kebocoran data (*leakage-free*) pada dataset SMS tiga kelas berbahasa Indonesia; (2) bagaimana perbandingan akurasi, *macro precision*, *macro recall*, *macro F1-score*, serta ketajaman deteksi kelas *Penipuan* antara algoritma *Multinomial Naive Bayes* dan *Logistic Regression* baik pada pengujian *holdout* 80:20 maupun *repeated stratified 5-fold cross-validation*; dan (3) bagaimana mengimplementasikan kedua model tersebut ke dalam aplikasi *mobile* Android yang melakukan inferensi sepenuhnya di perangkat (*on-device inference*) dengan dukungan autentikasi pengguna yang aman. Tujuan penelitian ini adalah membangun, mengevaluasi secara ketat, dan mengintegrasikan kedua model klasifikasi teks tersebut ke dalam aplikasi **SARING (Pemeriksa Pesan SMS)** berbasis *framework* Flutter dan *backend* autentikasi Python-SQLite, sehingga menghasilkan alat bantu penyaringan awal SMS mencurigakan yang transparan, terverifikasi melalui pengujian perangkat lunak otomatis, dan menjaga privasi pesan pengguna.

---

## **METODE PENELITIAN**

### **Jenis Penelitian**

Penelitian ini menggabungkan pendekatan kuantitatif eksperimental di bidang *Machine Learning* dengan metodologi rekayasa perangkat lunak terapan berbasis *Software Development Life Cycle* (SDLC). Komponen eksperimental berfokus pada audit kualitas dataset, ekstraksi fitur teks menggunakan TF-IDF di dalam *pipeline* terisolasi, pelatihan serta komparasi performa algoritma *Multinomial Naive Bayes* dan *Logistic Regression* menggunakan protokol *stratified holdout* dan *repeated stratified cross-validation*, serta analisis kesalahan prediksi antar-kelas. Komponen rekayasa perangkat lunak mencakup perancangan arsitektur sistem, serialisasi bobot model ke dalam artefak JSON portabel, pembangunan antarmuka aplikasi *mobile* Android menggunakan Flutter (Dart) dengan mesin inferensi lokal, pembuatan layanan REST API autentikasi berbasis Python dan SQLite, serta verifikasi fungsionalitas melalui pengujian otomatis (*unit test*, *widget test*, dan *API contract test*).

### **Subjek dan Objek Penelitian (Dataset)**

Objek penelitian ini adalah teks pesan singkat (SMS) berbahasa Indonesia yang bersumber dari dataset publik *Dataset Klasifikasi Bahasa Indonesia (SMS Spam)* versi 1.0 yang dikumpulkan dan dideskripsikan oleh Yudi Wibisono dengan lisensi *Creative Commons Attribution-ShareAlike 4.0 International* (CC BY-SA 4.0) [1]. Dataset awal tersimpan dalam berkas `dataset_sms_spam_v1.csv` yang memuat 1.143 baris pesan dengan dua atribut utama, yaitu kolom `Teks` (isi pesan SMS dalam format string) dan kolom `label` (kode kategori numerik: `0` untuk *Normal*, `1` untuk *Penipuan*, dan `2` untuk *Promosi*). Berdasarkan hasil audit integritas data, tidak ditemukan baris dengan teks kosong maupun label kosong, namun teridentifikasi 1 baris duplikat teks persis (*exact duplicate*) pada kelas *Normal*. Penghapusan duplikat sebelum pembagian data menyisakan 1.142 SMS unik yang terdiri atas 568 pesan *Normal* (49,74%), 335 pesan *Penipuan* (29,33%), dan 239 pesan *Promosi* (20,93%).

### **Prosedur Penelitian dan Arsitektur Sistem**

Prosedur penelitian dan integrasi rekayasa perangkat lunak dilaksanakan melalui enam tahapan berurutan sebagaimana diilustrasikan pada Gambar 1.

```
+-----------------------------------------------------------------------------------+
|                A. PIPELINE EKSPERIMEN MACHINE LEARNING (PYTHON)                   |
+-----------------------------------------------------------------------------------+
| 1. Audit & Pembersihan Dataset                                                    |
|    - 1.143 baris SMS awal -> Trimming spasi & pemetaan label (0/1/2)              |
|    - Hapus 1 duplikat teks persis -> 1.142 SMS unik (Normal: 568, Penipuan: 335,  |
|      Promosi: 239)                                                                |
|                                        |                                          |
|                                        v                                          |
| 2. Pembagian Data & Validasi Silang (Bebas Data Leakage)                          |
|    - Skema 1: Stratified Holdout Split 80:20 (913 Latih | 229 Uji, seed = 42)     |
|    - Skema 2: Repeated Stratified 5-Fold CV x 5 Pengulangan (25 Fold, seed = 42)  |
|                                        |                                          |
|                                        v                                          |
| 3. Ekstraksi Fitur TF-IDF (Di dalam Scikit-Learn Pipeline)                        |
|    - Tokenisasi Unicode (?u)\b\w\w+\b, lowercase = True, Normalisasi Euclidean L2 |
|    - Dipelajari murni pada bagian data latih setiap split/fold                    |
|                                        |                                          |
|                                        v                                          |
| 4. Pelatihan, Komparasi Model, & Analisis Kesalahan                               |
|    - Model 1: Multinomial Naive Bayes (alpha = 1.0)                               |
|    - Model 2: Logistic Regression (L2 penalty, max_iter = 2000)                   |
|    - Evaluasi Accuracy, Macro Precision/Recall/F1, Metrik Kelas Penipuan, CM      |
|                                        |                                          |
|                                        v                                          |
| 5. Pelatihan Ulang & Serialisasi Artefak Portabel (sms_models.json)               |
|    - Fit ulang pada 1.142 SMS unik -> 4.951 kosakata + bobot IDF + bobot MNB & LR |
+-----------------------------------------------------------------------------------+
                                         |
                                         v
+-----------------------------------------------------------------------------------+
|                 B. ARSITEKTUR APLIKASI MOBILE SARING (FLUTTER)                    |
+-----------------------------------------------------------------------------------+
| +---------------------------------------+   HTTP REST API (Port 8765)             |
| | Klien Mobile Flutter (Android)        | <=====================================> |
| | - Layar Login & Dialog Ganti Password |   - GET /health, POST /api/login        |
| | - Penyimpanan Token Aman              |   - GET /api/me, POST /api/logout       |
| |   (flutter_secure_storage)            |   - POST /api/change-password           |
| +---------------------------------------+                                         |
| | Mesin Inferensi Lokal (On-Device)     |   +-----------------------------------+ |
| | - Membaca assets/sms_models.json      |   | Backend Autentikasi Python        | |
| | - Tokenisasi + TF-IDF + Normalisasi L2|   | - SQLite (saring_auth.sqlite3)    | |
| | - Skor MNB & LR + Fungsi Softmax      |   | - Hash PBKDF2-HMAC-SHA256         | |
| | - Teks SMS TIDAK dikirim ke server    |   |   (310.000 iterasi + salt acak)   | |
| +---------------------------------------+   +-----------------------------------+ |
+-----------------------------------------------------------------------------------+
```
**Gambar 1.** Prosedur penelitian dan arsitektur sistem aplikasi pemeriksa SMS (SARING) [1]

Dari diagram pada Gambar 1, dapat dilihat bahwa alur penelitian memisahkan secara tegas antara tahap pelatihan dan evaluasi model di lingkungan Python (Bagian A) dengan tahap operasional aplikasi di perangkat pengguna (Bagian B). Rincian keenam tahapan prosedur penelitian tersebut adalah sebagai berikut:

1. **Audit dan Pembersihan Dataset**: Membaca berkas `dataset_sms_spam_v1.csv` dengan pengodean UTF-8, menghapus spasi berlebih di awal dan akhir teks (*trimming*), memetakan kode label `0`, `1`, dan `2` menjadi label tekstual `Normal`, `Penipuan`, dan `Promosi`, serta mengeliminasi baris duplikat persis berdasarkan isi kolom `Teks`.
2. **Pembagian Data Terstratifikasi**: Membagi 1.142 pesan unik dengan rasio 80:20 secara *stratified* (`random_state = 42`) menjadi 913 sampel data latih dan 229 sampel data uji sehingga proporsi ketiga kelas tetap terjaga identik antara himpunan latih dan uji. Selain itu, disiapkan skema *Repeated Stratified 5-Fold Cross-Validation* sebanyak 5 kali pengulangan (total 25 *fold* pengujian) untuk menguji konsistensi dan stabilitas kedua algoritma.
3. **Ekstraksi Fitur TF-IDF Bebas Kebocoran**: Menyusun objek `Pipeline` pada pustaka *Scikit-Learn* yang membungkus `TfidfVectorizer` bersama algoritma klasifikasi. Dengan arsitektur *pipeline* ini, kamus kata (*vocabulary*) dan bobot IDF hanya dihitung dari data latih pada setiap *split* maupun *fold*, kemudian ditransformasikan ke data uji tanpa membocorkan statistik distribusi kata dari data uji.
4. **Pelatihan dan Komparasi Model**: Melatih model *Multinomial Naive Bayes* (`MultinomialNB`) dan *Logistic Regression* (`LogisticRegression(max_iter=2000)`) pada representasi vektor TF-IDF, kemudian membandingkan prediksinya pada 229 data uji serta menganalisis pasangan kelas yang keliru diprediksi.
5. **Serialisasi Bobot Model ke Format JSON**: Setelah evaluasi selesai, kedua model dilatih ulang pada seluruh 1.142 SMS unik untuk memaksimalkan cakupan kosakata (menghasilkan 4.951 kata unik) dan diekspor melalui skrip `export_sms_models_for_android.py` menjadi berkas `sms_models.json` berukuran 745.595 *byte*.
6. **Integrasi Aplikasi Mobile dan Pengujian Otomatis**: Membangun aplikasi Android **SARING** menggunakan Flutter yang memuat `sms_models.json` di memori lokal untuk mengeksekusi perhitungan TF-IDF, skor model, dan normalisasi *Softmax* secara langsung di perangkat pengguna setelah pengguna berhasil masuk (*login*) melalui *backend* autentikasi Python-SQLite.

### **Instrumen dan Teknik Pengumpulan Data**

Instrumen penelitian dikelompokkan ke dalam tiga tumpukan teknologi (*technology stacks*):
1. **Stack Eksperimen Machine Learning**: Menggunakan bahasa pemrograman Python 3, pustaka *Pandas* untuk manipulasi tabel dan deduplikasi data, serta *Scikit-Learn* untuk pemodelan `TfidfVectorizer`, `MultinomialNB`, `LogisticRegression`, `StratifiedKFold`, dan perhitungan metrik evaluasi.
2. **Stack Backend Autentikasi dan Keamanan Sesi**: Menggunakan modul standar Python (`http.server`, `hashlib`, `hmac`, `secrets`, dan `sqlite3`) dengan basis data relasional `saring_auth.sqlite3`. Kata sandi pengguna tidak pernah disimpan dalam bentuk teks biasa (*plaintext*), melainkan di-*hash* menggunakan algoritma kriptografi **PBKDF2-HMAC-SHA256** sebanyak 310.000 iterasi dengan *salt* acak 16 *byte*. Token sesi acak sepanjang 32 *byte* dikirim ke klien sebagai *Bearer token*, sedangkan di sisi basis data hanya disimpan *hash* SHA-256 dari token tersebut dengan masa kedaluwarsa (*expiration time*) selama 12 jam (43.200 detik).
3. **Stack Frontend Mobile dan Inferensi Lokal**: Menggunakan *Flutter SDK* (bahasa Dart) dengan desain antarmuka *Material 3*, pustaka `flutter_secure_storage` untuk menyimpan token sesi secara terenkripsi di *Keystore* Android, serta kelas mandiri `SmsClassifier` pada `lib/main.dart` yang mereplikasi logika tokenisasi Unicode dan aljabar linear *Scikit-Learn* di sisi perangkat.

### **Teknik Analisis Data dan Formulasi Matematis**

Proses transformasi teks SMS menjadi prediksi kategori di dalam *pipeline* pelatihan maupun mesin inferensi lokal aplikasi mengikuti formulasi matematis berikut. Pertama, teks SMS dipotong menjadi token kata menggunakan pola ekspresi reguler Unicode `(?u)\b\w\w+\b` (karakter alfanumerik atau garis bawah dengan panjang minimal dua titik kode) dan diubah menjadi huruf kecil (*lowercase*). Untuk setiap kata $t$ dalam dokumen SMS $d$ yang terdaftar pada kosakata, bobot *Inverse Document Frequency* ($\text{IDF}$) dan bobot $\text{TF-IDF}$ dihitung dengan Persamaan (1) dan Persamaan (2) [11]:

$$\text{IDF}(t) = \ln \left( \frac{1 + N}{1 + \text{df}(t)} \right) + 1 \tag{1}$$

$$w_{t,d} = \text{tf}(t,d) \times \text{IDF}(t) \tag{2}$$

di mana $N$ adalah jumlah seluruh dokumen SMS pada data latih, $\text{df}(t)$ adalah jumlah dokumen yang mengandung kata $t$, dan $\text{tf}(t,d)$ adalah frekuensi kemunculan kata $t$ di dalam pesan SMS $d$. Agar panjang pesan tidak mendominasi skala fitur, vektor fitur $\mathbf{w}_d$ dinormalisasi menggunakan normalisasi Euclidean $L_2$ sesuai Persamaan (3):

$$x_{t,d} = \frac{w_{t,d}}{\sqrt{\sum_{k \in d} w_{k,d}^2}} \tag{3}$$

Pada model *Multinomial Naive Bayes*, skor log-probabilitas (*log-likelihood* ditambah *log-prior*) untuk setiap kelas $c \in \{\text{Normal}, \text{Penipuan}, \text{Promosi}\}$ dihitung dari vektor fitur ternormalisasi $\mathbf{x}$ menggunakan Persamaan (4) [2], [12]:

$$s_c^{\text{MNB}} = \ln P(c) + \sum_{t \in V} x_{t,d} \ln P(t \mid c) \tag{4}$$

dengan estimasi probabilitas kata bersyarat yang diperhalus menggunakan *Laplace smoothing* ($\alpha = 1$). Sementara itu, pada model *Logistic Regression* multikelas, skor linear (*logit*) untuk setiap kelas $c$ dihitung dari bobot koefisien $\beta_{c,t}$ dan intersep $b_c$ sebagaimana dinyatakan pada Persamaan (5) [13]:

$$s_c^{\text{LR}} = b_c + \sum_{t \in V} x_{t,d} \cdot \beta_{c,t} \tag{5}$$

Di dalam aplikasi mobile SARING, skor mentah $s_c$ dari model yang dipilih pengguna dikonversi menjadi distribusi skor ternormalisasi pada rentang $[0, 1]$ menggunakan fungsi *Softmax* yang distabilkan secara numerik dengan mengurangi nilai maksimum $M = \max_k(s_k)$ agar mencegah *numerical overflow* seperti ditunjukkan pada Persamaan (6):

$$\hat{p}_c = \frac{\exp(s_c - M)}{\sum_{k=1}^{K} \exp(s_k - M)} \tag{6}$$

Kinerja prediksi kedua algoritma pada himpunan pengujian dievaluasi menggunakan *confusion matrix* tiga kelas serta empat metrik klasifikasi utama, yaitu *Accuracy*, *Macro Precision*, *Macro Recall*, dan *Macro F1-Score* sebagaimana dirumuskan pada Persamaan (7) hingga Persamaan (10) [8], [16]:

$$\text{Accuracy} = \frac{\sum_{c=1}^{K} \text{TP}_c}{n} \tag{7}$$

$$\text{Macro Precision} = \frac{1}{K} \sum_{c=1}^{K} \frac{\text{TP}_c}{\text{TP}_c + \text{FP}_c} \tag{8}$$

$$\text{Macro Recall} = \frac{1}{K} \sum_{c=1}^{K} \frac{\text{TP}_c}{\text{TP}_c + \text{FN}_c} \tag{9}$$

$$\text{Macro F1} = \frac{1}{K} \sum_{c=1}^{K} \frac{2 \times \text{Precision}_c \times \text{Recall}_c}{\text{Precision}_c + \text{Recall}_c} \tag{10}$$

di mana $\text{TP}_c$, $\text{FP}_c$, dan $\text{FN}_c$ berturut-turut menyatakan jumlah *True Positive*, *False Positive*, dan *False Negative* untuk kelas ke-$c$, $K = 3$ adalah jumlah kelas kategori SMS, dan $n$ adalah jumlah seluruh sampel pengujian. Penggunaan rata-rata makro (*macro-averaging*) dipilih agar setiap kelas memperoleh bobot penilaian yang setara meskipun ukuran sampel antar-kelas tidak seimbang sempurna.

---

## **HASIL DAN PEMBAHASAN**

### **Hasil Audit dan Prapemrosesan Dataset**

Tahap pertama eksperimen adalah melakukan audit struktur, kelengkapan nilai, dan pemeriksaan duplikasi pada korpus `dataset_sms_spam_v1.csv`. Ringkasan hasil audit, prapemrosesan data, serta parameter ekstraksi fitur TF-IDF disajikan pada Tabel 1.

**Tabel 1.** Ringkasan hasil audit dataset SMS, prapemrosesan, dan ekstraksi fitur TF-IDF

| Komponen Pemeriksaan | Hasil / Konfigurasi Aktual |
| :--- | :--- |
| Sumber dataset & lisensi | Yudi Wibisono (2018), CC BY-SA 4.0 (`dataset_sms_spam_v1.csv`) |
| Jumlah baris awal | 1.143 baris pesan SMS (0 teks kosong, 0 label kosong) |
| Duplikasi teks persis | 1 baris duplikat pada kelas *Normal* dihapus |
| Jumlah pesan unik bersih | 1.142 pesan unik |
| Distribusi kelas bersih | *Normal*: 568 (49,74%); *Penipuan*: 335 (29,33%); *Promosi*: 239 (20,93%) |
| Pembagian *Holdout* (80:20) | 913 sampel data latih dan 229 sampel data uji (*stratified*, `seed = 42`) |
| Distribusi kelas data uji ($n = 229$) | *Normal*: 114 sampel; *Penipuan*: 67 sampel; *Promosi*: 48 sampel |
| Skema validasi silang | *Repeated Stratified 5-Fold CV* × 5 pengulangan (25 *fold*, `seed = 42`) |
| Pola tokenisasi & normalisasi | Regex `(?u)\b\w\w+\b`, *lowercase*, normalisasi vektor Euclidean $L_2$ |
| Ukuran kosakata artefak produksi | 4.951 token kata unik (ukuran berkas `sms_models.json`: 745.595 *byte*) |

Dari Tabel 1 dapat dilihat bahwa penghapusan satu baris duplikat persis sebelum pembagian data merupakan langkah penting untuk mencegah teks yang sama muncul secara bersamaan di himpunan data latih dan data uji (*data leakage*). Selain itu, distribusi kelas menunjukkan ketidakseimbangan moderat di mana kelas *Normal* mencakup hampir separuh korpus (49,74%), sedangkan kelas *Penipuan* (29,33%) dan *Promosi* (20,93%) memiliki proporsi yang lebih kecil. Oleh sebab itu, penerapan *stratified splitting* memastikan bahwa pada 229 sampel data uji, proporsi ketiga kelas tetap terjaga secara presisi (114 *Normal*, 67 *Penipuan*, dan 48 *Promosi*). Экспериmen ini sengaja mempertahankan token kata asli tanpa pemangkasan *stemming* agresif maupun penghapusan *stopword* bebas karena pada teks SMS pendek berbahasa Indonesia yang sarat singkatan, kata tugas dan partikel singkat sering kali menjadi bagian dari pola kalimat promosi maupun penipuan.

### **Perbandingan Kinerja Algoritma pada Data Uji (Holdout 80:20)**

Kedua algoritma dievaluasi pada 229 pesan data uji yang sama dengan *pipeline* TF-IDF yang hanya mempelajari kamus kata dari 913 pesan data latih. Tabel 2 merangkum perbandingan metrik kinerja menyeluruh antara *Multinomial Naive Bayes* dan *Logistic Regression* pada pengujian *holdout*.

**Tabel 2.** Perbandingan kinerja keseluruhan algoritma pada data uji *holdout* ($n = 229$)

| Algoritma Klasifikasi | *Accuracy* (%) | *Macro Precision* (%) | *Macro Recall* (%) | *Macro F1-Score* (%) | Jumlah Prediksi Benar | Jumlah Prediksi Salah |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **Multinomial Naive Bayes** | **92,58** | **91,28** | **90,78** | **91,02** | **212 / 229** | **17 / 229** |
| *Logistic Regression* | 91,70 | 90,52 | 89,19 | 89,80 | 210 / 229 | 19 / 229 |

Dari Tabel 2 dapat dilihat bahwa algoritma *Multinomial Naive Bayes* memperoleh kinerja yang lebih unggul pada seluruh metrik makro di himpunan uji *holdout*, dengan nilai *accuracy* sebesar 92,58% (212 dari 229 SMS berhasil diklasifikasikan dengan tepat) dan *macro F1-score* sebesar 91,02%. Sebagai pembanding, *Logistic Regression* memperoleh *accuracy* sebesar 91,70% (210 dari 229 SMS tepat) dan *macro F1-score* sebesar 89,80%. Selisih *accuracy* sebesar 0,88 poin persentase (setara dengan selisih 2 pesan SMS pada data uji) dan selisih *macro F1-score* sebesar 1,22 poin persentase mengindikasikan bahwa model generatif probabilistik seperti *Multinomial Naive Bayes* mampu bekerja sangat efektif pada ruang fitur teks berdimensi tinggi yang jarang (*sparse TF-IDF matrix*) dengan ukuran sampel pelatihan menengah ($n = 913$). Temuan ini sejalan dengan penelitian Raharja dkk. [2] dan Irawan dkk. [14] yang melaporkan bahwa estimasi probabilitas bersyarat kata pada *Naive Bayes* cepat mencapai konvergensi yang baik pada korpus teks pendek dibandingkan model diskriminatif linear yang harus mengestimasi ribuan parameter bobot secara simultan.

### **Evaluasi Kinerja Per Kelas dan Deteksi Kelas Penipuan**

Mengingat dampak kesalahan prediksi yang berbeda antara pesan komunikasi biasa, iklan promosi, dan pesan penipuan berbahaya, evaluasi dirinci lebih lanjut untuk setiap kategori kelas. Tabel 3 menyajikan nilai *Precision*, *Recall*, dan *F1-Score* per kelas untuk kedua algoritma pada 229 sampel uji.

**Tabel 3.** Perbandingan kinerja per kelas antara *Multinomial Naive Bayes* dan *Logistic Regression* ($n = 229$)

| Kategori Kelas | *Support* (Aktual) | MNB *Precision* (%) | MNB *Recall* (%) | MNB *F1-Score* (%) | LR *Precision* (%) | LR *Recall* (%) | LR *F1-Score* (%) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Normal** | 114 | **95,69** | 97,37 | **96,52** | 94,12 | **98,25** | 96,14 |
| **Penipuan** | 67 | **90,91** | **89,55** | **90,23** | 90,77 | 88,06 | 89,39 |
| **Promosi** | 48 | **87,23** | **85,42** | **86,32** | 86,67 | 81,25 | 83,87 |
| **Rata-rata Makro** | **229** | **91,28** | **90,78** | **91,02** | **90,52** | **89,19** | **89,80** |

Dari Tabel 3 dapat dilihat bahwa kedua algoritma mencatat kinerja tertinggi pada kelas *Normal* dengan *F1-score* di atas 96%, di mana *Logistic Regression* mencapai *recall* kelas *Normal* sebesar 98,25% (112 dari 114 pesan *Normal* dikenali dengan benar). Namun, pada fokus utama keamanan pengguna yaitu kelas *Penipuan* (67 pesan aktual), *Multinomial Naive Bayes* menghasilkan *precision* 90,91%, *recall* 89,55%, dan *F1-score* 90,23%, yang lebih tinggi dibandingkan *Logistic Regression* (*precision* 90,77%, *recall* 88,06%, dan *F1-score* 89,39%). Demikian pula pada kelas minoritas *Promosi* (48 pesan aktual), *Multinomial Naive Bayes* unggul dengan *F1-score* 86,32% berbanding 83,87% milik *Logistic Regression*. Rendahnya *recall* kelas *Promosi* pada *Logistic Regression* (81,25%) disebabkan oleh kecenderungan regularisasi $L_2$ bawaan pada *Logistic Regression* yang mendorong prediksi ke arah kelas dengan frekuensi lebih besar ketika sebuah pesan memiliki fitur kata yang beririsan.

### **Analisis Confusion Matrix dan Pola Kesalahan Klasifikasi**

Untuk memahami arah kesalahan prediksi secara mendalam, Tabel 4 menampilkan *confusion matrix* ukuran $3 \times 3$ dari kedua model pada 229 sampel uji, sedangkan Tabel 5 merinci distribusi jumlah kesalahan per pasangan kelas.

**Tabel 4.** *Confusion matrix* hasil prediksi pada data uji *holdout* ($n = 229$)

| Kelas Aktual \ Kelas Prediksi | MNB: *Normal* | MNB: *Penipuan* | MNB: *Promosi* | LR: *Normal* | LR: *Penipuan* | LR: *Promosi* |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **Aktual: Normal ($n = 114$)** | **111** | 1 | 2 | **112** | 0 | 2 |
| **Aktual: Penipuan ($n = 67$)** | 3 | **60** | 4 | 4 | **59** | 4 |
| **Aktual: Promosi ($n = 48$)** | 2 | 5 | **41** | 3 | 6 | **39** |

**Tabel 5.** Rekapitulasi distribusi pasangan kelas yang salah diklasifikasikan pada data uji

| Kelas Sebenarnya (Aktual) | Kelas Prediksi Keliru | Jumlah Kasus (MNB) | Jumlah Kasus (LR) | Interpretasi Pola Linguistik pada Sampel Uji |
| :--- | :--- | :---: | :---: | :--- |
| *Normal* | *Penipuan* | 1 | 0 | Pesan berisi instruksi nomor rekening/transaksi yang menyerupai penipuan |
| *Normal* | *Promosi* | 2 | 2 | Notifikasi masa aktif kuota/layanan operator yang mirip bahasa iklan |
| *Penipuan* | *Normal* | 3 | 4 | Penipuan bergaya percakapan personal/informal (minta kirim pulsa/rekening baru) |
| *Penipuan* | *Promosi* | 4 | 4 | Penipuan berkedok bonus kuota internet/hadiah isi ulang |
| *Promosi* | *Normal* | 2 | 3 | Pesan penawaran singkat dengan kata sapaan umum |
| *Promosi* | *Penipuan* | 5 | 6 | Iklan produk/pinjaman yang memuat ajakan aktivasi PIN/klaim gratis |
| **Total Kesalahan Prediksi** | **Semua Pasangan** | **17** | **19** | **Mayoritas kesalahan terjadi antara kelas *Penipuan* dan *Promosi*** |

Dari Tabel 4 dan Tabel 5 dapat dilihat temuan yang sangat penting terkait karakteristik linguistik SMS berbahasa Indonesia. Dari total 17 kesalahan pada *Multinomial Naive Bayes* dan 19 kesalahan pada *Logistic Regression*, lebih dari separuh kesalahan terjadi akibat pertukaran dua arah antara kelas *Penipuan* dan *Promosi* (9 kasus pada MNB dan 10 kasus pada LR). Berdasarkan peninjauan terbatas pada sampel *holdout*, fenomena ini terjadi karena adanya tumpang tindih kosakata (*lexical overlap*) yang kuat: beberapa SMS berlabel *Penipuan* menawarkan bonus kuota atau hadiah isi ulang sehingga diprediksi sebagai *Promosi* (4 kasus pada masing-masing model), sedangkan sejumlah SMS *Promosi* mengandung kata ajakan klaim hadiah atau aktivasi rekening/PIN sehingga ditandai sebagai *Penipuan* (5 kasus pada MNB dan 6 kasus pada LR). Selain itu, terdapat 3 pesan *Penipuan* pada MNB dan 4 pesan pada LR yang lolos sebagai *Normal* (*false negative*) karena menggunakan gaya bahasa percakapan keluarga atau teman dekat (seperti modus *"ini nomor baru mama/bapak, tolong transfer ke rekening ini"*), yang tidak mengandung kata kunci *spam* massal. Temuan ini membuktikan bahwa model berbasis *bag-of-words* TF-IDF sangat andal menangkap penipuan berpola pengumuman massal, namun tetap memerlukan kewaspadaan pengguna untuk memverifikasi identitas pengirim pada pesan bergaya personal [4], [9].

### **Evaluasi Stabilitas dengan Repeated Stratified Cross-Validation**

Karena evaluasi pada satu pembagian *holdout* dapat dipengaruhi oleh variasi acak penarikan sampel, dilakukan pengujian kedua menggunakan *5-fold stratified cross-validation* yang diulang sebanyak 5 kali (menghasilkan 25 *fold* evaluasi per algoritma dengan `seed = 42`). Pada setiap *fold*, `TfidfVectorizer` hanya di-*fit* pada 4 bagian data latih dan diuji pada 1 bagian data validasi. Hasil rata-rata dan simpangan baku (*mean* ± *standard deviation*) dari 25 *fold* disajikan pada Tabel 6.

**Tabel 6.** Hasil evaluasi *Repeated Stratified 5-Fold Cross-Validation* (5 pengulangan, 25 *fold*)

| Algoritma Klasifikasi | *Accuracy* (%) | *Macro Precision* (%) | *Macro Recall* (%) | *Macro F1-Score* (%) | *Precision Penipuan* (%) | *Recall Penipuan* (%) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **Multinomial Naive Bayes** | **93,13 ± 1,59** | 92,35 ± 1,79 | **92,02 ± 2,07** | **92,11 ± 1,89** | 92,78 ± 3,34 | **89,13 ± 4,03** |
| **Logistic Regression** | 92,56 ± 1,85 | **92,47 ± 1,76** | 90,68 ± 2,33 | 91,42 ± 2,04 | **94,78 ± 3,23** | 87,94 ± 4,89 |

Dari Tabel 6 dapat dilihat bahwa pola kinerja pada 25 *fold cross-validation* konsisten dengan hasil *holdout*, sekaligus mengungkap karakteristik *trade-off* yang saling melengkapi antara kedua algoritma. *Multinomial Naive Bayes* unggul pada rata-rata *accuracy* (93,13% ± 1,59%), *macro recall* (92,02% ± 2,07%), *macro F1-score* (92,11% ± 1,89%), serta *recall* kelas *Penipuan* (89,13% ± 4,03%). Sebaliknya, *Logistic Regression* mencatatkan rata-rata *macro precision* sedikit lebih tinggi (92,47% ± 1,76%) dan unggul pada *precision* kelas *Penipuan* sebesar 94,78% ± 3,23%. Secara praktis, *Multinomial Naive Bayes* lebih sensitif dalam menjaring pesan penipuan (meminimalkan pesan penipuan yang lolos), sedangkan *Logistic Regression* lebih konservatif sehingga ketika model tersebut menandai sebuah pesan sebagai *Penipuan*, tingkat ketepatannya mencapai hampir 95%. Karena kedua model memiliki keunggulan spesifik tersebut dan ukuran parameternya sangat ringkas, keputusan arsitektur untuk menyertakan **kedua model sekaligus** di dalam aplikasi SARING memberikan nilai tambah nyata bagi pengguna untuk membandingkan hasil analisis secara berdampingan.

### **Implementasi Aplikasi Mobile SARING dan Pengujian Otomatis**

Seluruh hasil pemodelan diintegrasikan ke dalam aplikasi *mobile* Android **SARING** berbasis Flutter (`flutter_sms/`) yang terhubung dengan layanan autentikasi Python (`backend/auth_api.py`). Berbeda dari arsitektur *client-server* konvensional yang mengirimkan data input ke *endpoint* prediksi di server, aplikasi SARING menerapkan paradigma **Privacy-by-Design melalui On-Device Inference**:
1. **Lapisan Keamanan Akses dan Sesi**: Pengguna yang membuka aplikasi diarahkan ke halaman autentikasi (`login_page.dart`). Saat kredensial dikirim ke `POST /api/login`, *backend* Python memverifikasi kata sandi terhadap *hash* PBKDF2-HMAC-SHA256 (310.000 iterasi) di SQLite menggunakan fungsi perbandingan waktu konstan (`hmac.compare_digest`) untuk mencegah *timing attack*. Token sesi yang diterbitkan disimpan secara terenkripsi oleh aplikasi melalui `flutter_secure_storage`. Pengguna juga dapat memperbarui kata sandi melalui `change_password_dialog.dart` (`POST /api/change-password`), yang secara otomatis mencabut seluruh sesi lama dan mewajibkan *login* ulang.
2. **Lapisan Inferensi Lokal dan Transparansi Evaluasi**: Di halaman utama (`main.dart`), pengguna dapat memilih algoritma (*Multinomial Naive Bayes* atau *Logistic Regression*), menempelkan teks SMS secara manual, dan menekan tombol *"Analisis pesan"*. Mesin `SmsClassifier` mengeksekusi Persamaan (1) hingga Persamaan (6) secara instan di memori perangkat menggunakan aset `sms_models.json` (4.951 kosakata). Aplikasi menampilkan kartu hasil dengan kode warna semantik—Merah (`!`) untuk *Penipuan* disertai peringatan keamanan OTP/PIN, Kuning (`%`) untuk *Promosi*, dan Hijau (`✓`) untuk *Normal*—beserta skor model, penjelasan bahwa skor tersebut bukan probabilitas terkalibrasi, serta tabel ringkasan metrik evaluasi penelitian.

Untuk menjamin kebenaran implementasi perangkat lunak, dilakukan pengujian otomatis yang mencakup *unit test* mesin klasifikasi Dart, *unit test* manajemen sesi autentikasi, *widget test* alur pengguna akhir-ke-akhir (*end-to-end UI flow*), serta verifikasi kontrak *endpoint* *backend*. Rangkuman hasil pengujian disajikan pada Tabel 7.

**Tabel 7.** Hasil verifikasi pengujian otomatis *frontend* Flutter dan layanan *backend* autentikasi

| ID Uji | Komponen / Berkas Uji | Skenario Pengujian | Hasil yang Diharapkan (*Expected Outcome*) | Status |
| :---: | :--- | :--- | :--- | :---: |
| **U-01** | `sms_classifier_test.dart` | Klasifikasi 3 kelas (*Normal*, *Penipuan*, *Promosi*) dengan *Multinomial Naive Bayes* | Mengembalikan label prediksi yang tepat untuk setiap kelas uji | **Lulus (*Pass*)** |
| **U-02** | `sms_classifier_test.dart` | Klasifikasi 3 kelas (*Normal*, *Penipuan*, *Promosi*) dengan *Logistic Regression* | Mengembalikan label prediksi yang tepat untuk setiap kelas uji | **Lulus (*Pass*)** |
| **U-03** | `sms_classifier_test.dart` | Penanganan teks di luar kosakata (*Out-of-Vocabulary* / simbol `!!!`) pada MNB | Mengembalikan `null` dan memicu pesan informatif tanpa *crash* | **Lulus (*Pass*)** |
| **U-04** | `sms_classifier_test.dart` | Penanganan teks di luar kosakata (*Out-of-Vocabulary* / simbol `!!!`) pada LR | Mengembalikan `null` dan memicu pesan informatif tanpa *crash* | **Lulus (*Pass*)** |
| **U-05** | `local_auth_service_test.dart` | Autentikasi ID & kata sandi valid serta pemulihan sesi (`restoreSession`) | Token sesi tersimpan di penyimpanan aman dan sesi pengguna pulih | **Lulus (*Pass*)** |
| **U-06** | `local_auth_service_test.dart` | Penolakan kredensial kata sandi salah (*negative test*) | Mengembalikan `null` dan penyimpanan token tetap kosong | **Lulus (*Pass*)** |
| **U-07** | `local_auth_service_test.dart` | Pencabutan sesi saat *logout* (`signOut`) | Token sesi dihapus dari penyimpanan lokal dan server | **Lulus (*Pass*)** |
| **U-08** | `local_auth_service_test.dart` | Pembersihan otomatis token sesi yang kedaluwarsa/dicabut | Token tidak valid dihapus dan pengguna diarahkan kembali ke *login* | **Lulus (*Pass*)** |
| **W-01** | `widget_test.dart` | Inisialisasi aplikasi dan *rendering* layar *login* awal | Menampilkan halaman *"Selamat datang"* dan memblokir akses sebelum *login* | **Lulus (*Pass*)** |
| **W-02** | `widget_test.dart` | Alur integrasi: *Login* -> Tempel SMS *"Kirim OTP sekarang"* -> Analisis -> *Logout* | Menampilkan kartu *"HASIL ANALISIS"* berlabel *"Penipuan"* lalu berhasil keluar | **Lulus (*Pass*)** |
| **B-01** | `backend/auth_api.py` | Verifikasi kontrak endpoint `/health`, `/api/login`, `/api/me`, `/api/change-password`, `/api/logout` | Merespons HTTP 200 untuk operasi sah dan HTTP 400/401 untuk akses tidak sah | **Lulus (*Pass*)** |

Dari Tabel 7 dapat dilihat bahwa seluruh 10 pengujian otomatis pada *suite* `flutter test` (U-01 s.d. U-08 serta W-01 s.d. W-02) dan verifikasi layanan autentikasi *backend* (B-01) berhasil lulus 100%. Keberhasilan pengujian U-03 dan U-04 memastikan bahwa ketika pengguna memasukkan pesan yang sama sekali tidak mengandung kata di dalam kamus 4.951 kata (vektor bernilai nol), aplikasi tidak mengalami pembagian dengan nol (*division by zero*) pada normalisasi $L_2$ Persamaan (3), melainkan memberikan pemberitahuan agar pengguna memasukkan teks pesan yang lebih lengkap.

Meskipun demikian, penelitian ini memiliki beberapa keterbatasan ilmiah yang perlu dinyatakan secara transparan. Pertama, dataset yang digunakan berukuran 1.142 pesan unik dan berasal dari tahun 2018 [1], sehingga model belum mengenali istilah baru seperti nama dompet digital terkini, tautan pemendek URL modern, atau modus penipuan *file* `.apk` kurir paket yang marak belakangan ini. Kedua, skor yang ditampilkan aplikasi merupakan keluaran fungsi *Softmax* mentah yang belum dikalibrasi secara probabilistik (misalnya dengan *Platt scaling* atau *isotonic regression*). Oleh karena itu, aplikasi SARING diposisikan sebagai alat bantu penyaringan awal (*decision-support tool*), bukan pengganti verifikasi resmi ke institusi terkait.

---

## **KESIMPULAN DAN SARAN**

Penelitian ini berhasil membandingkan algoritma *Multinomial Naive Bayes* dan *Logistic Regression* berbasis representasi fitur TF-IDF untuk klasifikasi SMS berbahasa Indonesia tiga kelas (*Normal*, *Penipuan*, dan *Promosi*) serta mengimplementasikannya ke dalam aplikasi *mobile* Android **SARING** berbasis Flutter dengan inferensi lokal di perangkat. Berdasarkan pengujian *stratified holdout* 80:20 pada 229 pesan uji bebas kebocoran data, *Multinomial Naive Bayes* mencapai kinerja tertinggi dengan *accuracy* 92,58% dan *macro F1-score* 91,02%, mengungguli *Logistic Regression* yang memperoleh *accuracy* 91,70% dan *macro F1-score* 89,80%. Evaluasi stabilitas menggunakan *repeated stratified 5-fold cross-validation* (25 *fold*) mengonfirmasi keunggulan rata-rata *Multinomial Naive Bayes* pada *macro F1-score* (92,11% ± 1,89%) dan *recall* kelas *Penipuan* (89,13% ± 4,03%), sedangkan *Logistic Regression* unggul pada *precision* kelas *Penipuan* (94,78% ± 3,23%). Analisis kesalahan mengungkapkan bahwa tantangan terbesar bagi kedua model adalah kemiripan kosakata antara pesan *Penipuan* berkedok hadiah dan pesan *Promosi* komersial. Melalui serialisasi parameter model ke dalam aset JSON (4.951 kosakata), aplikasi SARING berhasil menjalankan prediksi secara instan di perangkat tanpa mengirim isi SMS ke server dan tanpa meminta izin baca kotak masuk, didukung oleh *backend* autentikasi Python-SQLite berstandar PBKDF2-HMAC-SHA256 serta terverifikasi lulus 100% pada 10 skenario pengujian otomatis.

Untuk penelitian selanjutnya, disarankan agar peneliti mengumpulkan dan menggabungkan korpus SMS berbahasa Indonesia terbaru yang mencakup modus penipuan modern (seperti rekayasa sosial tautan *phishing* perbankan dan undangan/resi palsu), menerapkan normalisasi kata tidak baku (*slang word normalization*) serta ekstraksi fitur karakter *n-gram* untuk menangani variasi salah ketik yang disengaja oleh pelaku *spam*, serta menguji metode kalibrasi probabilitas dan uji signifikansi statistik (seperti *McNemar's test*). Dari sisi rekayasa sistem, pengembangan lanjutan disarankan menerapkan protokol HTTPS/TLS pada *deployment* server autentikasi publik serta menguji performa waktu eksekusi inferensi secara langsung pada beragam spesifikasi perangkat Android fisik.

---

## **DEKLARASI**

### **Pernyataan Penggunaan AI**
Penulis menyatakan bahwa teknologi kecerdasan buatan generatif digunakan secara terbatas sebagai asisten penyuntingan tata bahasa, penataan format dokumen sesuai templat jurnal, dan bantuan dokumentasi pengujian kode. Seluruh eksperimen pelatihan model, audit dataset, skrip evaluasi, kode aplikasi, angka metrik, serta interpretasi ilmiah telah diperiksa, dijalankan, dan diverifikasi kebenarannya secara langsung oleh penulis.

### **Kontribusi Penulis**
* **Konseptualisasi & Metodologi**: Deni Setiawan, [Nama Anggota 1]
* **Pemodelan Machine Learning & Eksperimen Data**: Deni Setiawan, [Nama Anggota 2]
* **Pengembangan Aplikasi Mobile Flutter & Backend API**: Deni Setiawan
* **Penulisan Draf, Penelaahan Ilmiah, & Supervisi**: Deni Setiawan, Findi Ayu Sariasih, Jajang Jaya Purnama, Khoirun Nisa

### **Pernyataan Pendanaan**
Penelitian ini tidak menerima pendanaan khusus dari lembaga publik, komersial, maupun organisasi nirlaba, serta dilaksanakan sebagai luaran terintegrasi mata kuliah Kecerdasan Buatan, *Machine Learning*, dan Penelitian Ilmu Komputer pada Program Studi Informatika Universitas Bina Sarana Informatika.

### **Konflik Kepentingan**
Para penulis menyatakan bahwa tidak terdapat konflik kepentingan terkait publikasi artikel penelitian ini. Dataset yang digunakan bersumber dari repositori terbuka Yudi Wibisono (2018) di bawah lisensi *Creative Commons Attribution-ShareAlike 4.0 International* (CC BY-SA 4.0).

---

## **DAFTAR PUSTAKA**

[1] Y. Wibisono, “Dataset Klasifikasi Bahasa Indonesia (SMS Spam) & Klasifikasi Teks dengan Scikit-Learn,” *Repositori Riset Universitas Pendidikan Indonesia*, Bandung, 2018. [Online]. Tersedia: https://yudiwbs.wordpress.com/2018/08/05/dataset-klasifikasi-bahasa-indonesia-sms-spam-klasifikasi-teks-dengan-scikit-learn/

[2] P. A. Raharja, M. F. Sidiq, and D. C. Fransisca, “Comparative Analysis of Multinomial Naïve Bayes and Logistic Regression Models for Prediction of SMS Spam,” *Jurnal Media Informatika Budidarma*, vol. 6, no. 3, pp. 1290–1296, 2022. https://doi.org/10.30865/mib.v6i3.4019

[3] M. Mahmood and S. M. Hameed, “Review of Smishing Detection via Machine Learning,” *Iraqi Journal of Science*, vol. 64, no. 8, pp. 4201–4218, 2023. https://doi.org/10.24996/ijs.2023.64.8.42

[4] M. Salman, M. Ikram, and M. A. Kaafar, “Investigating Evasive Techniques in SMS Spam Filtering: A Comparative Analysis of Machine Learning Models,” *IEEE Access*, vol. 12, pp. 24301–24318, 2024. https://doi.org/10.1109/ACCESS.2024.3364671

[5] A. R. Juwita, D. Pratama, and R. Setiawan, “Penerapan Metode Naive Bayes Dalam Klasifikasi Spam SMS Menggunakan Fitur Teks Untuk Mengatasi Ancaman Pada Pengguna,” *Journal of Information System Research (JOSH)*, vol. 5, no. 4, pp. 1120–1129, 2024. https://doi.org/10.47065/josh.v5i4.5668

[6] A. Wahid, M. Baharulloh, R. Kahfiansyah, T. Abrilianto, A. Saifudin, and S. Mulyati, “Identifikasi SMS Spam Menggunakan Metode Naive Bayes,” *Jurnal Informatika Universitas Pamulang*, vol. 6, no. 3, pp. 562–567, 2021. https://doi.org/10.32493/informatika.v6i3.11558

[7] N. Singh, H. Singh, and D. K. Yadav, “A Comprehensive Analysis of Machine Learning Techniques for SMS Spam Detection,” *IEEE Access*, vol. 10, pp. 4512–4527, 2022. https://doi.org/10.1109/ACCESS.2022.3140526

[8] H. A. Al-Kabbi, M.-R. Feizi-Derakhshi, and S. Pashazadeh, “Multi-Type Feature Extraction and Early Fusion Framework for SMS Spam Detection,” *IEEE Access*, vol. 11, pp. 118450–118465, 2023. https://doi.org/10.1109/ACCESS.2023.3327897

[9] X. Liu, H. Lu, and A. Nayak, “A Spam Transformer Model for SMS Spam Detection,” *IEEE Access*, vol. 9, pp. 80253–80263, 2021. https://doi.org/10.1109/ACCESS.2021.3081479

[10] Sutriawan, S. Mutmainnah, T. A. Lorosae, and S. Ramadhan, “Model Text Embedding dan TF-IDF+Ngram untuk Meningkatkan Kinerja Algoritma Binary Classifier pada Klasifikasi SMS Palsu,” *Jurnal Sistem Informasi Triguna Dharma (JURSI TGD)*, vol. 4, no. 1, pp. 45–54, 2025. https://doi.org/10.53513/jursi.v4i1.10582

[11] I. K. Dwiprayoga and M. A. Raharja, “Komparasi Ekstraksi Fitur BoW dan TF-IDF untuk Klasifikasi SMS Menggunakan Naive Bayes,” *Jurnal Nasional Teknologi Informasi dan Aplikasinya (JNATIA)*, vol. 3, no. 2, pp. 312–320, 2025. https://doi.org/10.24843/JNATIA.2025.v03.i02.p15

[12] N. Asyiah and W. Aktavia, “Klasifikasi SMS Spam Menggunakan Algoritma Naive Bayes, Logistic Regression, dan Linear SVM Berbasis TF-IDF dan CountVectorizer,” *Jurnal SISKOM-KB (Sistem Komputer dan Kecerdasan Buatan)*, vol. 9, no. 3, pp. 210–219, 2026. https://doi.org/10.47970/siskom-kb.v9i3.987

[13] F. Pratama and R. Hidayat, “Evaluasi Kinerja Logistic Regression dan Multinomial Naïve Bayes Dalam Klasifikasi Teks Layanan Mobile,” *Jurnal Informatika dan Teknik Elektro Terapan (JITET)*, vol. 13, no. 3, pp. 1450–1458, 2025. https://doi.org/10.23960/jitet.v13i3s1.7687

[14] D. Irawan, E. B. Perkasa, Y. Yurindra, D. Wahyuningsih, and E. Helmud, “Perbandingan Klasifikasi SMS Berbasis Support Vector Machine, Naive Bayes Classifier, Random Forest dan Bagging Classifier,” *Jurnal Sisfokom (Sistem Informasi dan Komputer)*, vol. 10, no. 3, pp. 432–439, 2021. https://doi.org/10.32736/sisfokom.v10i3.1302

[15] I. G. P. Krisna and N. K. Dewi, “Analisis Klasifikasi Teks Aplikasi Menggunakan Multinomial Naïve Bayes, Logistic Regression, dan SVM,” *Jurnal Nasional Teknologi Informasi dan Aplikasinya (JNATIA)*, vol. 4, no. 1, pp. 71–80, 2025. https://doi.org/10.24843/JNATIA.2025.v04.i01.p08

[16] S. Raschka, “Model Evaluation, Model Selection, and Algorithm Selection in Machine Learning,” *Information*, vol. 13, no. 4, pp. 1–24, 2022. https://doi.org/10.3390/info13040196

[17] S. Dhar, J. Guo, J. Liu, S. Tripathi, U. Kurup, and M. Shah, “A Survey of On-Device Machine Learning: An Algorithms and Learning Theory Perspective,” *ACM Transactions on Internet of Things*, vol. 2, no. 3, pp. 1–49, 2021. https://doi.org/10.1145/3450494
