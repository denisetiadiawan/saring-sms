"""Summarize holdout errors without writing SMS text into a report."""

from __future__ import annotations

import re
from pathlib import Path

import pandas as pd
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import confusion_matrix
from sklearn.model_selection import train_test_split
from sklearn.naive_bayes import MultinomialNB
from sklearn.pipeline import Pipeline


PROJECT_DIR = Path(__file__).resolve().parents[1]
DATASET_PATH = PROJECT_DIR / "data" / "sms" / "dataset_sms_spam_v1.csv"
LABEL_NAMES = {"0": "Normal", "1": "Penipuan", "2": "Promosi"}
LABELS = ["Normal", "Penipuan", "Promosi"]


def sanitize(text: str) -> str:
    text = re.sub(
        r"(?:https?://|www\.)?[\w-]+(?:\.[\w-]+)+(?:/[^\s]*)?",
        "[TAUTAN]",
        text,
        flags=re.IGNORECASE,
    )
    text = re.sub(r"[\w.+-]+@[\w.-]+\.[A-Za-z]{2,}", "[EMAIL]", text)
    text = re.sub(r"nama\s*\d+", "[NAMA]", text, flags=re.IGNORECASE)
    text = re.sub(r"\d{4,}", "[ANGKA]", text)
    return text[:180]


def main() -> None:
    data = pd.read_csv(DATASET_PATH, encoding="utf-8-sig")
    data["Teks"] = data["Teks"].astype(str).str.strip()
    data["label"] = data["label"].astype(str).str.strip().map(LABEL_NAMES)
    data = data[(data["Teks"] != "") & data["label"].notna()]
    data = data.drop_duplicates(subset=["Teks"], keep="first")

    train_text, test_text, train_labels, test_labels = train_test_split(
        data["Teks"],
        data["label"],
        test_size=0.20,
        random_state=42,
        stratify=data["label"],
    )
    models = {
        "Multinomial Naive Bayes": MultinomialNB(),
        "Logistic Regression": LogisticRegression(max_iter=2000),
    }

    for name, classifier in models.items():
        pipeline = Pipeline(
            [
                ("tfidf", TfidfVectorizer()),
                ("classifier", classifier),
            ]
        )
        pipeline.fit(train_text, train_labels)
        predicted = pipeline.predict(test_text)
        errors = pd.DataFrame(
            {
                "text": test_text.to_numpy(),
                "actual": test_labels.to_numpy(),
                "predicted": predicted,
            }
        )

        print(f"\nMODEL: {name}")
        print("Confusion matrix (rows=true, columns=predicted):")
        print(confusion_matrix(test_labels, predicted, labels=LABELS))
        print("Misclassification counts by actual/predicted class (no SMS text shown):")
        print(
            errors[errors["actual"] != errors["predicted"]]
            .groupby(["actual", "predicted"])
            .size()
            .reindex(
                pd.MultiIndex.from_product([LABELS, LABELS]),
                fill_value=0,
            )
            .loc[lambda counts: counts > 0]
            .to_string()
        )
        print("Anonymized examples by error pair (at most 2 each):")
        for (actual, guessed), group in errors[errors["actual"] != errors["predicted"]].groupby(
            ["actual", "predicted"], sort=True
        ):
            for text in group["text"].head(2):
                print(f"{actual} -> {guessed}: {sanitize(text)}")


if __name__ == "__main__":
    main()
