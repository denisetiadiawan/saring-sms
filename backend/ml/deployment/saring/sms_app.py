"""Aplikasi demo yang membandingkan model klasifikasi SMS Indonesia."""

from __future__ import annotations

import io
import html
from pathlib import Path
from typing import Any

import pandas as pd
import streamlit as st
from sklearn.base import clone
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import (
    accuracy_score,
    classification_report,
    confusion_matrix,
    f1_score,
    make_scorer,
    precision_score,
    recall_score,
)
from sklearn.model_selection import RepeatedStratifiedKFold, cross_validate, train_test_split
from sklearn.naive_bayes import MultinomialNB
from sklearn.pipeline import Pipeline


PROJECT_DIR = Path(__file__).resolve().parent
DATASET_PATH = PROJECT_DIR / "data" / "sms" / "dataset_sms_spam_v1.csv"
LABEL_NAMES = {"0": "Normal", "1": "Penipuan", "2": "Promosi"}


@st.cache_data(show_spinner=False)
def repeated_cv_summary(texts: tuple[str, ...], labels: tuple[str, ...]) -> pd.DataFrame:
    """Return repeated stratified CV means and standard deviations for this data."""
    cv = RepeatedStratifiedKFold(n_splits=5, n_repeats=5, random_state=42)
    scoring: dict[str, Any] = {
        "accuracy": "accuracy",
        "macro_f1": "f1_macro",
    }
    fraud_class = next(
        (label for label in sorted(set(labels)) if label.strip().lower() in {"penipuan", "fraud", "scam"}),
        None,
    )
    if fraud_class:
        scoring["fraud_precision"] = make_scorer(
            precision_score,
            labels=[fraud_class],
            average="macro",
            zero_division=0,
        )
        scoring["fraud_recall"] = make_scorer(
            recall_score,
            labels=[fraud_class],
            average="macro",
            zero_division=0,
        )

    models = {
        "Multinomial Naive Bayes": MultinomialNB(),
        "Logistic Regression": LogisticRegression(max_iter=2000),
    }
    rows = []
    for model_name, classifier in models.items():
        pipeline = Pipeline(
            [
                ("tfidf", TfidfVectorizer()),
                ("classifier", classifier),
            ]
        )
        scores = cross_validate(
            pipeline,
            texts,
            labels,
            cv=cv,
            scoring=scoring,
            n_jobs=1,
            return_train_score=False,
        )
        row: dict[str, str] = {"Model": model_name}
        for metric_key, display_name in [
            ("accuracy", "Accuracy"),
            ("macro_f1", "Macro F1"),
            ("fraud_precision", "Precision Penipuan"),
            ("fraud_recall", "Recall Penipuan"),
        ]:
            if metric_key in scoring:
                values = scores[f"test_{metric_key}"]
                row[display_name] = f"{values.mean():.3f} ± {values.std(ddof=1):.3f}"
        rows.append(row)
    return pd.DataFrame(rows)

st.set_page_config(
    page_title="SARING — Pemeriksa SMS",
    page_icon="S",
    layout="wide",
    initial_sidebar_state="expanded",
)

st.markdown(
    """
    <style>
    :root {--navy:#172B4D; --navy-dark:#10213A; --blue:#2563EB; --bg:#F5F7FA;
           --surface:#FFFFFF; --border:#E2E8F0; --text:#1E293B; --muted:#64748B;}
    .stApp {background:var(--bg); color:var(--text);}
    .block-container {max-width: 1240px; padding-top: 1.6rem; padding-bottom: 3rem;}
    [data-testid="stSidebar"] {background:#fff; border-right:1px solid var(--border);}
    [data-testid="stSidebar"] > div:first-child {padding-top:1.2rem;}
    [data-testid="stSidebar"] [data-testid="stMarkdownContainer"] p {color:var(--muted);}
    [data-testid="stMetric"] {background:#fff; border:1px solid var(--border); padding:1rem 1.1rem; border-radius:9px;}
    [data-testid="stMetricLabel"] {color:var(--muted);}
    [data-testid="stMetricValue"] {color:var(--navy);}
    div[data-testid="stTabs"] button[role="tab"] {font-weight:600; color:var(--muted);}
    div[data-testid="stTabs"] button[role="tab"][aria-selected="true"] {color:var(--blue);}
    [data-testid="stTextArea"] textarea {border-radius:7px; border-color:var(--border); background:#fff;}
    [data-testid="stSelectbox"] [data-baseweb="select"] > div {border-radius:7px;}
    [data-testid="stDataFrame"], [data-testid="stTable"] {border:1px solid var(--border); border-radius:8px; overflow:hidden;}
    div[data-testid="stExpander"] {border-radius:8px; border-color:var(--border); background:#fff;}
    [data-testid="stAlert"] {border-radius:8px;}
    div[data-testid="stRadio"] > label {font-weight:600; color:var(--navy);}
    .brand-row {display:flex; align-items:center; gap:.7rem; margin:.25rem 0 1.2rem;}
    .brand-mark {display:flex; align-items:center; justify-content:center; width:38px; height:38px;
        border-radius:8px; background:var(--navy); color:#fff; font-weight:800; font-size:1.1rem;}
    .brand-name {font-size:1.25rem; letter-spacing:.08em; color:var(--navy); font-weight:750; line-height:1.1;}
    .brand-subtitle {font-size:.68rem; letter-spacing:.08em; color:var(--muted); margin-top:.22rem;}
    .page-kicker {font-size:.75rem; color:var(--blue); letter-spacing:.08em; font-weight:700; text-transform:uppercase; margin-bottom:.35rem;}
    .page-title {font-size:1.75rem; line-height:1.2; color:var(--navy); font-weight:700; margin:0 0 .4rem;}
    .page-description {font-size:1rem; color:var(--muted); margin:0 0 1.5rem;}
    .result-panel {background:#fff; border:1px solid var(--border); border-left:4px solid var(--result-color);
        border-radius:9px; padding:1rem 1.2rem; margin:1rem 0 .8rem;}
    .result-kicker {font-size:.7rem; text-transform:uppercase; letter-spacing:.08em; color:var(--muted); font-weight:700;}
    .result-label {font-size:1.55rem; font-weight:750; color:var(--result-color); margin:.18rem 0 .35rem;}
    .result-meta {color:var(--muted); font-size:.9rem;}
    .privacy-note {background:#F8FAFC; border:1px solid var(--border); border-radius:8px; padding:.8rem .9rem;
        color:var(--muted); font-size:.83rem; line-height:1.5;}
    .class-row {display:flex; align-items:center; gap:.55rem; padding:.35rem 0; color:var(--text);}
    .class-dot {width:9px; height:9px; border-radius:50%; display:inline-block;}
    div.stButton > button[kind="primaryFormSubmit"], div.stButton > button[kind="primary"] {
        background:var(--blue); color:#fff; border:0; border-radius:7px; min-height:2.75rem; font-weight:650;
    }
    div.stButton > button[kind="primaryFormSubmit"]:hover, div.stButton > button[kind="primary"]:hover {
        background:#1D4ED8; color:#fff; border:0;
    }
    </style>
    """,
    unsafe_allow_html=True,
)

with st.sidebar:
    st.markdown(
        '<div class="brand-row"><div class="brand-mark">S</div><div>'
        '<div class="brand-name">SARING</div><div class="brand-subtitle">SMS CLASSIFICATION SYSTEM</div></div></div>',
        unsafe_allow_html=True,
    )
    st.divider()
    active_page = st.radio(
        "Navigasi",
        ["Pemeriksa SMS", "Hasil Evaluasi", "Tentang Dataset"],
        label_visibility="collapsed",
        key="active_page",
    )
    st.divider()
    st.markdown("**Kategori yang dikenali**")
    st.markdown(
        '<div class="class-row"><span class="class-dot" style="background:#15803D"></span>Normal</div>'
        '<div class="class-row"><span class="class-dot" style="background:#DC2626"></span>Penipuan</div>'
        '<div class="class-row"><span class="class-dot" style="background:#D97706"></span>Promosi</div>',
        unsafe_allow_html=True,
    )
    st.divider()
    use_upload = st.toggle("Gunakan dataset CSV lain", value=False)
    uploaded = None
    if use_upload:
        uploaded = st.file_uploader("Pilih dataset CSV", type=["csv"])
    st.divider()
    st.markdown(
        '<div class="privacy-note">Privasi<br>Pesan yang kamu tempel dikirim ke server hosting untuk dianalisis. '
        'Hindari memasukkan OTP, kata sandi, atau informasi pribadi. Aplikasi tidak membaca SMS otomatis.</div>',
        unsafe_allow_html=True,
    )

st.markdown(
    f'<div class="page-kicker">SARING / {html.escape(active_page.upper())}</div>'
    f'<h1 class="page-title">{html.escape(active_page)}</h1>'
    '<p class="page-description">' + {
        "Pemeriksa SMS": "Periksa indikasi kategori pesan SMS menggunakan model Machine Learning.",
        "Hasil Evaluasi": "Perbandingan kinerja model pada data uji dengan pembagian yang sama.",
        "Tentang Dataset": "Ringkasan data yang digunakan untuk melatih dan mengevaluasi model.",
    }[active_page] + '</p>',
    unsafe_allow_html=True,
)

if use_upload:
    if uploaded is None:
        st.info("Unggah dataset CSV melalui panel kiri untuk memulai.")
        st.stop()
    try:
        raw_bytes = uploaded.getvalue()
        try:
            data = pd.read_csv(io.BytesIO(raw_bytes), encoding="utf-8-sig")
        except UnicodeDecodeError:
            data = pd.read_csv(io.BytesIO(raw_bytes), encoding="latin-1")
        data_source = uploaded.name
    except Exception as exc:
        st.error(f"CSV tidak dapat dibaca: {exc}")
        st.stop()
else:
    if not DATASET_PATH.exists():
        st.error(f"Dataset bawaan tidak ditemukan: `{DATASET_PATH}`")
        st.stop()
    try:
        data = pd.read_csv(DATASET_PATH, encoding="utf-8-sig")
        data_source = "Dataset SMS bawaan proyek"
    except Exception as exc:
        st.error(f"Dataset bawaan tidak dapat dibaca: {exc}")
        st.stop()

if data.empty or len(data.columns) < 2:
    st.error("CSV harus berisi data dan minimal dua kolom.")
    st.stop()

with st.sidebar.expander("Pengaturan data", expanded=False):
    st.caption(f"Sumber: {data_source}")
    text_default = list(data.columns).index("Teks") if "Teks" in data.columns else 0
    label_default = list(data.columns).index("label") if "label" in data.columns else min(1, len(data.columns) - 1)
    text_col = st.selectbox("Kolom isi SMS", options=list(data.columns), index=text_default)
    label_col = st.selectbox("Kolom kategori", options=list(data.columns), index=label_default)

if text_col == label_col:
    st.warning("Pilih kolom teks dan kolom kategori yang berbeda.")
    st.stop()

clean = data[[text_col, label_col]].dropna().copy()
clean[text_col] = clean[text_col].astype(str).str.strip()
clean[label_col] = clean[label_col].astype(str).str.strip()
clean = clean[(clean[text_col] != "") & (clean[label_col] != "")]

if (
    not use_upload
    and text_col == "Teks"
    and label_col == "label"
    and set(clean[label_col].unique()).issubset(LABEL_NAMES)
):
    clean[label_col] = clean[label_col].map(LABEL_NAMES)

conflicting_duplicates = clean.groupby(text_col)[label_col].nunique().gt(1).sum()
if conflicting_duplicates:
    st.error(
        f"Ditemukan {conflicting_duplicates} teks yang sama dengan label berbeda. "
        "Periksa data tersebut sebelum evaluasi agar pembagian data tidak menyesatkan."
    )
    st.stop()

duplicate_count = int(clean.duplicated(subset=[text_col]).sum())
if duplicate_count:
    clean = clean.drop_duplicates(subset=[text_col], keep="first")

class_counts = clean[label_col].value_counts()
if len(class_counts) < 2:
    st.error("Dataset harus memiliki minimal dua kategori.")
    st.stop()
if class_counts.min() < 2:
    st.error("Setiap kategori perlu minimal dua contoh untuk evaluasi.")
    st.stop()

with st.sidebar:
    st.caption(f"Data siap: {len(clean):,} SMS · {len(class_counts)} kategori")
    if duplicate_count:
        st.caption(f"{duplicate_count} teks duplikat dibuang sebelum pembagian data.")

with st.sidebar.expander("Pengaturan evaluasi", expanded=False):
    st.caption("Pengaturan lanjutan untuk mengulang eksperimen dengan pembagian data yang sama.")
    test_size = st.slider("Porsi data untuk pengujian", 0.15, 0.40, 0.20, 0.05)
    seed = st.number_input("Angka pengacak (seed)", min_value=0, value=42, step=1)

try:
    X_train, X_test, y_train, y_test = train_test_split(
        clean[text_col],
        clean[label_col],
        test_size=test_size,
        random_state=int(seed),
        stratify=clean[label_col],
    )
except ValueError as exc:
    st.error(f"Pembagian data gagal. Ubah ukuran data uji atau periksa jumlah data per kategori. Detail: {exc}")
    st.stop()

models: dict[str, Any] = {
    "Multinomial Naive Bayes": MultinomialNB(),
    "Logistic Regression": LogisticRegression(max_iter=2000),
}
results: dict[str, dict[str, Any]] = {}
labels_sorted = sorted(clean[label_col].unique())

for model_name, classifier in models.items():
    evaluation_pipeline = Pipeline(
        [
            ("tfidf", TfidfVectorizer()),
            ("classifier", classifier),
        ]
    )
    evaluation_pipeline.fit(X_train, y_train)
    predicted = evaluation_pipeline.predict(X_test)

    # The app's prediction model is then refit on all labeled data.
    serving_pipeline = Pipeline(
        [
            ("tfidf", TfidfVectorizer()),
            ("classifier", clone(classifier)),
        ]
    )
    serving_pipeline.fit(clean[text_col], clean[label_col])
    results[model_name] = {
        "pipeline": serving_pipeline,
        "accuracy": accuracy_score(y_test, predicted),
        "macro_precision": precision_score(y_test, predicted, average="macro", zero_division=0),
        "macro_recall": recall_score(y_test, predicted, average="macro", zero_division=0),
        "macro_f1": f1_score(y_test, predicted, average="macro", zero_division=0),
        "report": classification_report(y_test, predicted, output_dict=True, zero_division=0),
        "confusion": confusion_matrix(y_test, predicted, labels=labels_sorted),
    }

best_model_name = max(results, key=lambda name: results[name]["macro_f1"])
if active_page == "Pemeriksa SMS":
    st.subheader("Periksa isi pesan")
    st.write("Pilih algoritma yang ingin dicoba, lalu tempel isi SMS.")
    st.caption("Model untuk prediksi dilatih dengan seluruh data berlabel. Metrik penelitian tetap dihitung dari data uji yang disisihkan.")
    chosen_model = st.radio(
        "Model klasifikasi",
        options=list(results),
        horizontal=True,
        key="prediction_model",
        help="Keduanya memakai TF-IDF dan diuji menggunakan pembagian data yang sama.",
    )
    previous_prediction = st.session_state.get("sms_prediction")
    if previous_prediction and previous_prediction["model"] != chosen_model:
        st.session_state.pop("sms_prediction", None)
    clear_col, _ = st.columns([1, 5])
    if clear_col.button("Hapus pesan", key="clear_sms", width="stretch"):
        st.session_state["sms_message"] = ""
        st.session_state.pop("sms_prediction", None)
    with st.form("sms_prediction_form", clear_on_submit=False):
        message = st.text_area(
            "Isi pesan SMS",
            height=145,
            placeholder="Tempel atau ketik isi pesan SMS di sini...",
            help="Pada versi web yang di-hosting, teks dikirim ke server aplikasi untuk dianalisis.",
            key="sms_message",
        )
        submitted = st.form_submit_button("Periksa Pesan", type="primary", width="stretch")

    if submitted:
        if not message.strip():
            st.warning("Tempelkan isi SMS terlebih dahulu.")
        else:
            selected = results[chosen_model]
            model_pipeline = selected["pipeline"]
            predicted_label = model_pipeline.predict([message.strip()])[0]
            probabilities = model_pipeline.predict_proba([message.strip()])[0]
            predicted_classes = model_pipeline.classes_
            confidence = float(max(probabilities))
            st.session_state["sms_prediction"] = {
                "message": message.strip(),
                "label": str(predicted_label),
                "model": chosen_model,
                "score": confidence,
                "distribution": {str(label): float(value) for label, value in zip(predicted_classes, probabilities)},
            }

    prediction = st.session_state.get("sms_prediction")
    if prediction:
        label_lower = prediction["label"].strip().lower()
        if label_lower in {"penipuan", "fraud", "scam"}:
            result_color = "#DC2626"
        elif label_lower in {"promosi", "promo", "promotion"}:
            result_color = "#D97706"
        else:
            result_color = "#15803D"
        st.markdown(
            '<div class="result-panel" style="--result-color:' + result_color + '">'
            '<div class="result-kicker">Hasil pemeriksaan</div>'
            '<div class="result-label">' + html.escape(prediction["label"]) + '</div>'
            '<div class="result-meta">Model: ' + html.escape(prediction["model"]) + '</div></div>',
            unsafe_allow_html=True,
        )
        st.progress(prediction["score"], text=f"Skor prediksi model: {prediction['score']:.1%}")
        st.caption("Skor ini bukan probabilitas yang telah dikalibrasi dan bukan jaminan kebenaran.")
        with st.expander("Lihat pesan yang diperiksa"):
            st.text(prediction["message"])
        st.markdown("**Distribusi skor model per kategori**")
        distribution = pd.Series(prediction["distribution"], name="Skor")
        st.bar_chart(distribution, horizontal=True, x_label="Skor model", y_label="Kategori")
        if label_lower in {"penipuan", "fraud", "scam"}:
            st.error("Waspada. Jangan kirim uang atau bagikan OTP, kata sandi, dan data pribadi sebelum memverifikasi pengirim.")
        st.caption("Gunakan hasil ini sebagai pengingat untuk memeriksa pesan, bukan sebagai satu-satunya dasar keputusan.")

elif active_page == "Hasil Evaluasi":
    st.subheader("Perbandingan pada data uji")
    st.caption(f"Kedua model diuji dengan {len(X_test):,} SMS yang sama.")
    st.success(f"Macro F1 tertinggi pada pengujian ini: **{best_model_name}**. Hasil ini berlaku untuk pembagian data yang sedang dipakai.")
    metric_rows = [
        (["accuracy", "macro_f1"], ["Accuracy", "Macro F1"]),
        (["macro_precision", "macro_recall"], ["Precision makro", "Recall makro"]),
    ]
    for metric_keys, metric_labels in metric_rows:
        metric_cols = st.columns(2)
        for column, metric, label in zip(metric_cols, metric_keys, metric_labels):
            column.metric(label, f"{results[best_model_name][metric]:.3f}")

    comparison = pd.DataFrame(
        [
            {
                "Model": name,
                "Accuracy": result["accuracy"],
                "Precision makro": result["macro_precision"],
                "Recall makro": result["macro_recall"],
                "F1 makro": result["macro_f1"],
            }
            for name, result in results.items()
        ]
    )
    st.dataframe(
        comparison,
        width="stretch",
        hide_index=True,
        column_config={
            "Model": st.column_config.TextColumn("Model", width="medium"),
            "Accuracy": st.column_config.NumberColumn("Accuracy", format="%.3f", width="small"),
            "Precision makro": st.column_config.NumberColumn("Prec. makro", format="%.3f", width="small"),
            "Recall makro": st.column_config.NumberColumn("Recall makro", format="%.3f", width="small"),
            "F1 makro": st.column_config.NumberColumn("F1 makro", format="%.3f", width="small"),
        },
        alt="Perbandingan metrik kedua model klasifikasi",
    )
    st.markdown("**Perbandingan accuracy dan macro F1**")
    st.bar_chart(
        comparison.set_index("Model")[["Accuracy", "F1 makro"]],
        y_label="Skor",
        horizontal=True,
        color=["#2563EB", "#172B4D"],
        alt="Perbandingan accuracy dan macro F1 pada data uji yang sama",
    )
    st.caption("Macro F1 memberi bobot yang sama pada Normal, Penipuan, dan Promosi. Angka ini belum membuktikan model akan selalu lebih baik pada data lain.")

    st.subheader("Evaluasi berulang")
    st.caption("Repeated stratified 5-fold CV diulang 5 kali (25 fold); TF-IDF dilatih ulang hanya pada bagian latih setiap fold.")
    if class_counts.min() < 5:
        st.info("Cross-validation 5-fold memerlukan sedikitnya 5 SMS pada setiap kategori.")
    elif st.button("Hitung hasil cross-validation", key="run_repeated_cv"):
        st.session_state["show_repeated_cv"] = True

    if st.session_state.get("show_repeated_cv", False) and class_counts.min() >= 5:
        with st.spinner("Menghitung 25 fold untuk setiap model..."):
            cv_summary = repeated_cv_summary(
                tuple(clean[text_col].astype(str)),
                tuple(clean[label_col].astype(str)),
            )
        st.dataframe(
            cv_summary,
            width="stretch",
            hide_index=True,
            alt="Rata-rata dan simpangan baku metrik repeated cross-validation untuk dua model",
        )
        st.caption("Format nilai adalah rata-rata ± simpangan baku antarfold, bukan interval kepercayaan. Fold berulang memakai dataset yang sama.")

    detail_model = st.selectbox("Lihat rincian model", options=list(results), key="detail_model")
    detail = results[detail_model]
    detail_left, detail_right = st.columns(2)
    with detail_left:
        st.markdown("**Perkiraan dibanding label sebenarnya**")
        st.caption("Baris menunjukkan label sebenarnya; kolom menunjukkan prediksi model.")
        st.dataframe(
            pd.DataFrame(detail["confusion"], index=labels_sorted, columns=labels_sorted),
            width="stretch",
            alt="Matriks kebingungan model untuk tiga kategori SMS",
        )
    with detail_right:
        st.markdown("**Precision, recall, dan F1 per kategori**")
        class_report = {
            label: detail["report"].get(label, {})
            for label in labels_sorted
        }
        st.dataframe(pd.DataFrame(class_report).T, width="stretch", alt="Precision, recall, dan F1 untuk setiap kategori SMS")

elif active_page == "Tentang Dataset":
    st.subheader("Tentang dataset")
    info_cols = st.columns(3)
    info_cols[0].metric("Jumlah SMS", f"{len(clean):,}")
    info_cols[1].metric("Jumlah kategori", f"{len(class_counts)}")
    info_cols[2].metric("Sumber", "Dataset bawaan" if not use_upload else "File unggahan")
    st.write(f"Nama sumber: **{data_source}**")
    if duplicate_count:
        st.info(f"{duplicate_count} baris teks duplikat dibuang sebelum evaluasi agar SMS yang sama tidak muncul pada data latih dan data uji.")
    st.markdown("**Jumlah contoh per kategori**")
    st.bar_chart(
        class_counts.rename_axis("Kategori").to_frame("Jumlah"),
        alt="Jumlah SMS pada kategori Normal, Penipuan, dan Promosi",
    )
    with st.expander("Lihat beberapa contoh data"):
        st.dataframe(
            clean[[text_col, label_col]].head(8),
            width="stretch",
            alt="Contoh isi SMS beserta kategorinya",
        )
    st.warning("Dataset ini berasal dari 2018. Hasil penelitian mengukur performa pada dataset ini, bukan jaminan aplikasi mengenali semua modus penipuan terbaru.")
    with st.expander("Penjelasan metrik"):
        st.markdown(
            "- **Accuracy:** bagian prediksi yang benar dari seluruh SMS uji.\n"
            "- **Precision:** seberapa sering prediksi suatu kategori benar.\n"
            "- **Recall:** seberapa banyak SMS dari kategori itu berhasil ditemukan.\n"
            "- **F1:** ringkasan keseimbangan precision dan recall.\n"
            "- **Macro:** rata-rata metrik dengan bobot yang sama untuk setiap kategori."
        )

st.divider()
st.markdown(
    '<div class="privacy-note">Prototipe penelitian · TF-IDF · Multinomial Naive Bayes dan Logistic Regression. '
    'Hasil model dapat keliru dan hanya digunakan sebagai informasi.</div>',
    unsafe_allow_html=True,
)
