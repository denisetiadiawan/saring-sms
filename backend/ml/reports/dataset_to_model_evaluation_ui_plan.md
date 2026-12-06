# Peta kelayakan dataset ke model, evaluasi, dan UI

## Tujuan

Dokumen ini mencatat apakah data yang sudah ada dapat menghubungkan alur rekomendasi dari input pengguna sampai evaluasi dan demonstrasi UI. Dataset Kaggle Home Depot dan Retail Rocket tetap dipertahankan apa adanya. Belum ada dataset eksternal yang diunduh dan belum ada model atau UI yang dibuat.

## Fakta lokal yang sudah diperiksa

| Dataset lokal | Data yang tersedia | Yang bisa diuji | Batas penting |
|---|---|---|---|
| Home Depot Search Relevance | `search_term`, `product_uid`, judul/deskripsi produk, skor relevansi | TF-IDF/cosine untuk query-produk; ranking berbasis pasangan query-produk; metrik ranking seperti NDCG jika split disiapkan | Tidak ada user ID, histori perilaku, atau timestamp. Tidak dapat melatih MF atau mengukur cold-start pengguna. Skor relevansi bukan implicit feedback. |
| Retail Rocket | user, item, event interaksi dan timestamp (sesuai audit data lokal sebelumnya) | Membentuk implicit feedback dan menguji MF; evaluasi berbasis histori pengguna | Tidak ada teks query pencarian pengguna. ID item-nya tidak terhubung dengan katalog Home Depot. |

**Kesimpulan:** dua dataset lokal dapat menjadi dua eksperimen terpisah, tetapi tidak dapat digabung menjadi sistem hibrida. Nama item yang mirip atau kategori tidak cukup untuk menyatakan dua ID produk merujuk produk yang sama.

## Syarat minimum satu dataset yang menyatukan rancangan

Untuk mendukung query, MF, evaluasi, dan UI dalam satu alur, data perlu menyediakan:

1. Tabel pencarian/interaksi: `user_id`, `session_id` (atau ID pencarian), teks `query`, daftar/ID produk yang ditampilkan, dan produk yang diklik atau dibeli.
2. Waktu interaksi atau urutan kejadian yang jelas. Jika tidak ada, evaluasi temporal tidak boleh diklaim; alternatifnya hanya simulasi cold-start berdasarkan split pengguna/interaksi.
3. Katalog produk dengan `item_id` yang sama persis dengan ID produk pada log, serta judul/teks produk untuk TF-IDF.
4. Label relevansi atau interaksi/exposure yang cukup untuk menentukan target dan kandidat evaluasi. Klik/beli dapat menjadi implicit feedback; produk yang hanya muncul sebagai exposure perlu dibedakan dari produk yang tidak pernah ditampilkan.
5. Pengguna baru yang dapat dipisahkan secara eksplisit untuk eksperimen cold-start, serta dokumentasi lisensi dan ukuran data yang dapat diproses.

## Kandidat untuk diverifikasi: KuaiSearch-Lite

**Fakta dari dokumentasi penerbit dan repositori:** KuaiSearch melaporkan tabel user, item, recall, ranking, dan relevance. Schema Recall memuat `user_id`, `session_id`, `query`, serta ID produk yang ditampilkan/diklik/dibeli; katalog Item memiliki `item_id` dan judul/kategori; Ranking memiliki label `is_clicked` dan `is_purchased`; Relevance berisi query-produk dengan skor 0–3. Repositori juga menyebut eksperimen paper menggunakan versi Lite. [Repositori dan schema KuaiSearch](https://github.com/benchen4395/KuaiSearch)

**Fakta distribusi saat diperiksa (29 Oktober 2026):** Hugging Face menyatakan bahasa dataset Chinese dan lisensi MIT; ukuran semua file penuh tercantum 107 GB. Berkas Lite yang relevan berukuran: `recall_lite/train.jsonl` 258 MB, `items_lite/train.jsonl` 2.79 GB, `users_lite/train.jsonl` 13.4 MB, dan `rank_lite/train.jsonl` 16.7 GB. Jadi tiga file pertama berjumlah sekitar 3.06 GB (sebelum ekstraksi/konversi); ranking Lite berukuran jauh lebih besar. [Dataset card](https://huggingface.co/datasets/benchen4395/KuaiSearch/tree/main), [Recall Lite](https://huggingface.co/datasets/benchen4395/KuaiSearch/tree/main/recall_lite), [Items Lite](https://huggingface.co/datasets/benchen4395/KuaiSearch/tree/main/items_lite), [Users Lite](https://huggingface.co/datasets/benchen4395/KuaiSearch/tree/main/users_lite), [Ranking Lite](https://huggingface.co/datasets/benchen4395/KuaiSearch/tree/main/rank_lite)

## Kandidat pembanding: H&M Search Dataset (query sintetis)

**Fakta dari dataset card:** kumpulan ini dibuat sebagai data sintetis dari transaksi H&M. `queries.csv` memiliki 253.685 baris dengan `query_id`, `transaction_id`, `query_text`; `qrels.csv` memiliki `query_id`, positive article IDs (artikel dari transaksi yang dibeli), dan negative article IDs. `transaction_id` menghubungkan query ke `transactions_train.csv`, yang menghubungkan transaksi ke pengguna dan artikel; artikel dapat disambungkan ke katalog `articles.csv`. Dokumentasi sendiri mengatakan query dibuat dari transaksi, jadi ini **bukan log query asli yang tercatat dari pengguna**. [Dataset card H&M Search](https://huggingface.co/datasets/microsoft/hnm-search-data)

**Ukuran yang terlihat di repositori:** folder query 42.9 MB (`queries.csv` 15.7 MB dan `qrels.csv` 27.3 MB); data transaksi/katalog/pelanggan dalam format Parquet total 948 MB (katalog 6.38 MB, pelanggan 168 MB, transaksi 774 MB). Repositori penuh mencakup 35.3 GB, termasuk salinan CSV besar dan berkas lain; tidak perlu mengunduh semuanya untuk memeriksa subset. [Search files](https://huggingface.co/datasets/microsoft/hnm-search-data/tree/main/data/search), [processed files](https://huggingface.co/datasets/microsoft/hnm-search-data/tree/main/data/processed)

**Kecocokan rancangan:** secara struktur, query dapat disambungkan ke transaksi, pengguna, artikel yang dibeli, kandidat negatif, dan katalog. Ini memungkinkan prototipe MF+TF-IDF pada satu domain fashion dan simulasi holdout pengguna. Namun query sintetis yang dibuat dari transaksi bukan bukti bahwa query tersebut benar-benar diketik pengguna; positive/negative qrels juga bukan bukti bahwa seluruh kandidat benar-benar ditampilkan. Dataset berfokus pada H&M, bukan UMKM Indonesia. Sumber dasar H&M ditujukan untuk non-komersial/riset; syarat penggunaan harus ditinjau sebelum pemakaian. Jadi ini **lebih kecil dan lebih mudah disambungkan secara teknis daripada KuaiSearch, tetapi tidak memenuhi klaim search-query aktual maupun domain judul**.

## Kandidat pembanding: KASANDR (query pencarian asli, paket UCI perlu dicocokkan)

**Fakta dari paper KASANDR:** data mentah yang dideskripsikan berisi file Search dengan `SearchId`, `UserId`, `Timestamp`, `QueryString`, dan `isPrompt` (penanda apakah query diisi pengguna); file Offers dengan `OfferId`, `OfferViewId`, `UserId`, posisi, merchant, harga, dan timestamp; serta Click dengan `UserId`, `OfferId`, `OfferViewId`, timestamp, keywords, dan judul offer. `OfferViewId` menghubungkan search/offer yang ditampilkan; paper membahas interaksi klik dan mengevaluasi model termasuk MF dengan split temporal. Query yang dibuat otomatis dari iklan juga ada, sehingga `isPrompt` perlu dipakai untuk membedakan query yang benar-benar diketik dari query otomatis. [Paper dan schema KASANDR](https://sumitsidana.github.io/data/SIGIR17_short.pdf)

**Batas pada distribusi UCI yang diperiksa:** UCI menyebut paket `de.tar.bz2` 900.5 MB dan menampilkan train/test ringkas berisi user, offer, negara, kategori, merchant, waktu, serta feedback klik. Keterangan berkas UCI ini tidak mencantumkan Search/`QueryString` atau judul/teks katalog. Jadi keberadaan query logs di paper tidak membuktikan bahwa query mentah disertakan di paket UCI yang mudah diunduh; URL dataset mentah tambahan di paper tidak dapat diverifikasi dari halaman publik yang berhasil dibuka. UCI menyatakan lisensi CC BY 4.0. [Halaman resmi UCI](https://archive.ics.uci.edu/dataset/385/kasandr)

**Kecocokan rancangan:** jika berkas Search, Offers, dan Click mentah berhasil diperoleh dan kunci konsistensinya dikonfirmasi, KASANDR akan mendukung query nyata, interaksi pengguna-item, timestamp, dan evaluasi temporal dalam satu ekosistem. Akan tetapi, domainnya layanan perbandingan/iklan e-commerce di Eropa (paket UCI yang ditampilkan hanya Jerman), bukan UMKM Indonesia; nama merchant dianonimkan; metadata produk dan teks judul yang kaya juga belum terjamin dalam paket UCI. Untuk saat ini statusnya **kandidat paling cocok secara konsep untuk query nyata, tetapi ketersediaan subset terhubung belum terverifikasi**.

## Kandidat pembanding: Coveo SIGIR eCom 2021 (data sesi dengan query dan katalog tervectorisasi)

**Fakta dokumentasi resmi repositori:** dataset penelitian ini memiliki sekitar 5 juta sesi browsing dan lebih dari 800 ribu interaksi pencarian. `browsing_train.csv` berisi `session_id_hash`, jenis aksi, ID produk hash, dan timestamp. `search_train.csv` memiliki ID sesi, timestamp, `query_vector`, daftar produk hasil, serta produk yang diklik. Katalog `sku_to_content.csv` punya ID SKU, kategori, harga, dan `description_vector`. Query dan deskripsi produk disimpan sebagai vektor dari model pra-latih, bukan teks mentah. [README resmi dan schema](https://github.com/coveooss/SIGIR-ecom-data-challenge)

**Akses dan keterbatasan:** repositori menyatakan data penuh perlu form, informasi institusi, dan persetujuan Terms and Conditions; hanya file sampel tersedia langsung di repo. ID adalah hash, dan data mengelompokkan aksi ke sesi 30 menit, bukan ID user lintas-sesi. Dengan demikian, data mendukung evaluasi rekomendasi *dalam sesi* dan query-kandidat-click; namun tidak mendukung TF-IDF dari teks query mentah atau MF berbasis histori pengguna lintas sesi. Cosine dapat diterapkan pada vektor yang disediakan, tetapi itu berbeda dari TF-IDF. Metadata teks juga sudah direpresentasikan sebagai vektor. Dataset berasal dari toko e-commerce ukuran menengah yang dianonimkan, tetapi tidak ada bukti toko itu UMKM Indonesia. Sumber: [paper challenge](https://arxiv.org/abs/2104.09423), [repositori data](https://github.com/coveooss/SIGIR-ecom-data-challenge).

### Pemetaan potensial ke proyek

| Tahap | Sumber/field kandidat | Pemakaian |
|---|---|---|
| Query baru | Recall `query`, `user_id`, `session_id` | UI menerima pencarian; query aktual bisa masuk komponen teks. |
| Sinyal MF | `clicked_item_ids`, `purchased_item_ids` dan/atau Ranking `is_clicked`, `is_purchased` | Bangun bobot implicit feedback. Perlu tentukan bobot klik/beli dan cegah memakai target test ke histori train. |
| Teks dan katalog | Item `item_id`, `title`, kategori/brand/seller | TF-IDF dan pasangan item ID yang konsisten untuk rekomendasi. |
| Hybrid | `user_id` + riwayat item untuk MF; query saat ini + judul produk untuk cosine | Gabungkan kandidat/skor MF dan query-text. Cara gabung (normalisasi, bobot, fallback) masih keputusan desain. |
| Evaluasi | klik/beli pada Recall/Ranking; skor relevansi pada Relevance | Hitung Precision/Recall@K, NDCG@K atau metrik ranking sesuai split; laporkan evaluasi relevansi terpisah dari evaluasi perilaku jika baris tidak tersambung. |
| Cold-start | Pengguna yang di-holdout atau sesi pertama | Bandingkan MF saja dengan komponen query-text/hybrid. Klaim harus sesuai skenario split dan data yang tersedia. |
| UI demo | query, opsional user ID/riwayat; hasil item + alasan/sumber skor | Tampilkan rekomendasi saat user baru belum punya histori; gunakan katalog item sebagai nama/teks hasil. |

### Kendala yang belum terselesaikan

- KuaiSearch berasal dari pencarian e-commerce platform Kuaishou dan berbahasa Mandarin, bukan dataset yang didokumentasikan sebagai UMKM Indonesia. Ini mengurangi kesesuaian domain dengan judul secara material; jangan menyebutnya data UMKM Indonesia tanpa bukti.
- TF-IDF sederhana berbasis token kata tidak otomatis cocok untuk teks Mandarin tanpa pemisah kata; perlu tokenisasi Mandarin atau representasi karakter, dan hasilnya harus dijelaskan.
- Lite masih memiliki jutaan produk; `items_lite` sendiri berukuran 2.79 GB dan `rank_lite` 16.7 GB. Menjalankan semua ranking records mungkin terlalu berat untuk laptop.
- Dari schema ringkas di README tidak ada kolom waktu/timestamp yang disebutkan, dan pencarian teks `timestamp` di README tidak menemukan keterangan. Ini belum membuktikan bahwa kolom tersebut tidak ada pada JSONL. Sebelum klaim evaluasi temporal, header dan sampel aktual harus diperiksa. Jika tidak tersedia waktu/urutan, gunakan protokol cold-start berbasis split user/interaksi dan nyatakan keterbatasannya.
- Hubungan kunci tampak dirancang melalui ID produk, tetapi integritas nyata harus diverifikasi dengan membaca header dan sampel file yang dipilih. Nilai ID yang dianonimkan bukan masalah selama konsisten di seluruh tabel.
- Dataset Relevance adalah tabel query-item berskor; keterhubungan tiap barisnya dengan user/session tidak disebut dalam schema ringkas. Jangan menganggap label itu dapat dievaluasi sebagai label per pengguna sebelum memeriksa kolom aktual.
- Lisensi MIT pada dataset card perlu dicocokkan dengan ketentuan paper/repositori dan cara sitasi yang diwajibkan sebelum penggunaan final.

## Alur sistem yang disarankan setelah dataset diputuskan

```text
query pengguna + user_id opsional
          │
          ├── pengguna dengan histori ──> MF dari klik/beli sebelumnya ──┐
          │                                                               ├─> gabung skor/kandidat ─> daftar produk ─> UI
          └── query ─> TF-IDF query vs teks katalog ─────────────────────┘
                                                                          │
                     split train/valid/test yang bebas kebocoran <───────┘
```

Untuk pengguna tanpa histori, MF saja tidak menghasilkan preferensi personal. Hybrid harus tetap punya jalur query/konten yang mengembalikan produk. Untuk pengguna dengan histori, MF dapat menjadi sinyal tambahan. UI sebaiknya menunjukkan mode cold-start/personalized dan tidak berpura-pura memiliki histori bila user ID tidak dikenal.

## Keputusan yang direkomendasikan

**Belum ada satu dataset yang terverifikasi memenuhi judul saat ini.** KuaiSearch-Lite adalah kandidat paling dekat secara struktur karena dokumentasinya menyatakan ada query, user, katalog, klik/beli, dan cakupan cold-start. Namun bahasa/domain tidak cocok langsung dengan UMKM Indonesia, dan ukuran tiga file minimal sekitar 3.06 GB. Karena pengguna belum ingin mengubah judul/ruang lingkup, rekomendasi saat ini adalah jangan menetapkan KuaiSearch sebagai dataset utama sebelum kecocokan domain dan isi file dibuktikan. Ia hanya kandidat teknis untuk studi kelayakan.

H&M dapat menjadi kandidat untuk prototipe terhubung yang lebih ringan, tetapi hanya bila penelitian bersedia menyebut query-nya sintetis dan domainnya H&M fashion. Karena judul saat ini tidak menyebut simulasi query atau H&M, kandidat ini juga tidak boleh diam-diam diperlakukan sebagai dataset yang membuktikan klaim penelitian.

KASANDR layak diperiksa berikutnya sebagai kandidat query nyata: cari bukti bahwa file Search mentah beserta Offers/Clicks dan ID terkait masih dapat diunduh. Jika yang tersedia hanya paket UCI train/test, KASANDR kembali tidak dapat mendukung TF-IDF query karena teks query tidak ikut.

Coveo adalah opsi praktis jika fokus boleh bergeser dari rekomendasi pengguna lintas sesi menjadi rekomendasi di dalam sesi, dan dari TF-IDF ke cosine pada vektor yang sudah disediakan. Tanpa perubahan tersebut, jangan menyebutnya dataset yang memenuhi rancangan saat ini.

Tidak ada kandidat publik yang diperiksa sejauh ini yang sekaligus memenuhi query asli, identitas pengguna lintas sesi, katalog teks dan implicit feedback yang terhubung, ukuran yang ringan, serta domain UMKM Indonesia. Untuk tetap mempertahankan judul, langkah realistis adalah menemukan mitra UMKM yang dapat memberikan log anonim atau mengumpulkan data terkontrol sendiri; untuk memakai data publik, perlu menyetujui perubahan klaim/scope sesuai kandidat (KASANDR, H&M sintetis, atau Coveo sesi). Home Depot tetap eksperimen query terpisah dan Retail Rocket eksperimen MF terpisah, bukan satu hybrid.

## Status

- Pemeriksaan metadata kandidat online: selesai pada 2026-10-29.
- Kandidat pembanding H&M Search ditemukan dan metadata/dokumentasi diperiksa pada 2026-10-29; belum diunduh.
- Kandidat KASANDR diperiksa dari paper dan halaman UCI pada 2026-10-29; ketersediaan file query mentah belum terverifikasi dan belum diunduh.
- Kandidat Coveo SIGIR 2021 diperiksa dari dokumentasi repositori dan paper pada 2026-10-29; sampel repo tersedia, data penuh memerlukan form/Terms, belum diunduh.
- Pemeriksaan isi KuaiSearch-Lite yang diunduh lokal: belum dilakukan.
- Dataset eksternal, preprocessing, split evaluasi, model, dan UI: belum dibuat.
- Judul dan ruang lingkup: tidak diubah.
