# SARING — Pemeriksa SMS

Aplikasi Streamlit untuk mengklasifikasikan teks SMS berbahasa Indonesia sebagai Normal, Penipuan, atau Promosi menggunakan TF-IDF dengan Multinomial Naive Bayes dan Logistic Regression.

## Privasi

Pada deployment web, pesan yang ditempel pengguna dikirim ke server hosting untuk dianalisis. Jangan masukkan OTP, kata sandi, atau informasi pribadi. Aplikasi tidak membaca SMS perangkat secara otomatis.

## Menjalankan lokal

```powershell
python -m pip install -r requirements.txt
python -m streamlit run sms_app.py
```

## Dataset dan atribusi

Dataset disediakan dalam `data/sms/dataset_sms_spam_v1.csv`. Lisensi dan penjelasan label tercantum dalam `data/sms/penjelasan.txt` dan menyatakan Creative Commons Attribution 4.0 (CC BY 4.0).

Sitasi yang disertakan bersama dataset:

> Rahmi, F. and Wibisono, Y. (2016). *Aplikasi SMS Spam Filtering pada Android menggunakan Naive Bayes*, Unpublished manuscript.

## Deployment

Pilih folder ini sebagai root repository GitHub, lalu gunakan `sms_app.py` sebagai entrypoint di Streamlit Community Cloud. Dependensi deployment ada di `requirements.txt`.
