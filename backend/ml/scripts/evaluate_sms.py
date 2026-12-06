"""Evaluate the SMS classifiers using the app's default holdout configuration."""

from __future__ import annotations

from pathlib import Path

import pandas as pd
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import (
    accuracy_score,
    classification_report,
    confusion_matrix,
    f1_score,
    precision_score,
    recall_score,
)
from sklearn.model_selection import train_test_split
from sklearn.naive_bayes import MultinomialNB
from sklearn.pipeline import Pipeline


PROJECT_DIR = Path(__file__).resolve().parents[1]
DATASET_PATH = PROJECT_DIR / "data" / "sms" / "dataset_sms_spam_v1.csv"
LABEL_NAMES = {"0": "Normal", "1": "Penipuan", "2": "Promosi"}
TEST_SIZE = 0.20
RANDOM_SEED = 42


def main() -> None:
    data = pd.read_csv(DATASET_PATH, encoding="utf-8-sig")
    data["Teks"] = data["Teks"].astype(str).str.strip()
    data["label"] = data["label"].astype(str).str.strip().map(LABEL_NAMES)
    data = data[(data["Teks"] != "") & data["label"].notna()]

    before_deduplication = len(data)
    data = data.drop_duplicates(subset=["Teks"], keep="first")
    duplicate_count = before_deduplication - len(data)

    X_train, X_test, y_train, y_test = train_test_split(
        data["Teks"],
        data["label"],
        test_size=TEST_SIZE,
        random_state=RANDOM_SEED,
        stratify=data["label"],
    )
    labels = sorted(data["label"].unique())

    print("SMS DATASET EVALUATION")
    print(f"Rows after cleaning: {len(data)}")
    print(f"Exact duplicate texts removed: {duplicate_count}")
    print(f"Train rows: {len(X_train)}")
    print(f"Test rows: {len(X_test)}")
    print(f"Random seed: {RANDOM_SEED}")
    print(f"Test size: {TEST_SIZE:.0%}")
    print("Test label counts:")
    print(y_test.value_counts().sort_index().to_string())

    models = {
        "Multinomial Naive Bayes": MultinomialNB(),
        "Logistic Regression": LogisticRegression(max_iter=2000),
    }

    for model_name, classifier in models.items():
        pipeline = Pipeline(
            [
                ("tfidf", TfidfVectorizer()),
                ("classifier", classifier),
            ]
        )
        pipeline.fit(X_train, y_train)
        predicted = pipeline.predict(X_test)

        print(f"\nMODEL: {model_name}")
        print(f"Accuracy: {accuracy_score(y_test, predicted):.4f}")
        print(
            "Macro precision: "
            f"{precision_score(y_test, predicted, average='macro', zero_division=0):.4f}"
        )
        print(
            "Macro recall: "
            f"{recall_score(y_test, predicted, average='macro', zero_division=0):.4f}"
        )
        print(
            "Macro F1: "
            f"{f1_score(y_test, predicted, average='macro', zero_division=0):.4f}"
        )
        print("Per-class report:")
        print(
            classification_report(
                y_test,
                predicted,
                labels=labels,
                zero_division=0,
                digits=4,
            )
        )
        print(f"Confusion matrix (rows=true, columns=predicted; labels={labels}):")
        print(confusion_matrix(y_test, predicted, labels=labels))


if __name__ == "__main__":
    main()
