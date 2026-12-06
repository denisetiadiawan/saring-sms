"""Train both SMS models on all unique rows and export portable inference weights."""

from __future__ import annotations

import json
from pathlib import Path

import pandas as pd
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.naive_bayes import MultinomialNB
from sklearn.pipeline import Pipeline


PROJECT_DIR = Path(__file__).resolve().parents[1]
DATASET_PATH = PROJECT_DIR / "data" / "sms" / "dataset_sms_spam_v1.csv"
# backend/ml -> root project -> app/assets
OUTPUT_PATH = PROJECT_DIR.parents[1] / "app" / "assets" / "sms_models.json"
LABEL_NAMES = {"0": "Normal", "1": "Penipuan", "2": "Promosi"}


def main() -> None:
    data = pd.read_csv(DATASET_PATH, encoding="utf-8-sig")
    data["Teks"] = data["Teks"].astype(str).str.strip()
    data["label"] = data["label"].astype(str).str.strip().map(LABEL_NAMES)
    data = data[(data["Teks"] != "") & data["label"].notna()]
    data = data.drop_duplicates(subset=["Teks"], keep="first")

    vectorizer = TfidfVectorizer()
    features = vectorizer.fit_transform(data["Teks"])
    labels = data["label"]
    class_order = sorted(labels.unique().tolist())

    naive_bayes = MultinomialNB().fit(features, labels)
    logistic_regression = LogisticRegression(max_iter=2000).fit(features, labels)

    artifact = {
        "schemaVersion": 1,
        "trainingRows": int(len(data)),
        "classOrder": class_order,
        "vectorizer": {
            "tokenPattern": r"(?u)\b\w\w+\b",
            "lowercase": True,
            "norm": "l2",
            "vocabulary": vectorizer.vocabulary_,
            "idf": vectorizer.idf_.tolist(),
        },
        "models": {
            "Multinomial Naive Bayes": {
                "type": "multinomial_nb",
                "classLogPrior": naive_bayes.class_log_prior_.tolist(),
                "featureLogProb": naive_bayes.feature_log_prob_.tolist(),
            },
            "Logistic Regression": {
                "type": "logistic_regression",
                "coefficients": logistic_regression.coef_.tolist(),
                "intercepts": logistic_regression.intercept_.tolist(),
            },
        },
    }

    OUTPUT_PATH.parent.mkdir(parents=True, exist_ok=True)
    with OUTPUT_PATH.open("w", encoding="utf-8", newline="\n") as output_file:
        json.dump(artifact, output_file, ensure_ascii=False, separators=(",", ":"))
    print(f"Exported {len(data)} unique SMS rows to {OUTPUT_PATH}")
    print(f"Vocabulary size: {len(vectorizer.vocabulary_)}")
    print(f"Model classes: {class_order}")
    print(f"Artifact size: {OUTPUT_PATH.stat().st_size:,} bytes")


if __name__ == "__main__":
    main()
