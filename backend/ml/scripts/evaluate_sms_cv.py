"""Repeated stratified cross-validation for the SMS classifier comparison."""

from __future__ import annotations

from pathlib import Path

import pandas as pd
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import make_scorer, precision_score, recall_score
from sklearn.model_selection import RepeatedStratifiedKFold, cross_validate
from sklearn.naive_bayes import MultinomialNB
from sklearn.pipeline import Pipeline


PROJECT_DIR = Path(__file__).resolve().parents[1]
DATASET_PATH = PROJECT_DIR / "data" / "sms" / "dataset_sms_spam_v1.csv"
LABEL_NAMES = {"0": "Normal", "1": "Penipuan", "2": "Promosi"}
N_SPLITS = 5
N_REPEATS = 5
RANDOM_SEED = 42


def main() -> None:
    data = pd.read_csv(DATASET_PATH, encoding="utf-8-sig")
    data["Teks"] = data["Teks"].astype(str).str.strip()
    data["label"] = data["label"].astype(str).str.strip().map(LABEL_NAMES)
    data = data[(data["Teks"] != "") & data["label"].notna()]
    before_deduplication = len(data)
    data = data.drop_duplicates(subset=["Teks"], keep="first")

    cv = RepeatedStratifiedKFold(
        n_splits=N_SPLITS,
        n_repeats=N_REPEATS,
        random_state=RANDOM_SEED,
    )
    scoring = {
        "accuracy": "accuracy",
        "macro_precision": "precision_macro",
        "macro_recall": "recall_macro",
        "macro_f1": "f1_macro",
        "fraud_precision": make_scorer(
            precision_score,
            labels=["Penipuan"],
            average="macro",
            zero_division=0,
        ),
        "fraud_recall": make_scorer(
            recall_score,
            labels=["Penipuan"],
            average="macro",
            zero_division=0,
        ),
    }
    models = {
        "Multinomial Naive Bayes": MultinomialNB(),
        "Logistic Regression": LogisticRegression(max_iter=2000),
    }

    print("REPEATED STRATIFIED CROSS-VALIDATION")
    print(f"Rows after cleaning: {len(data)}")
    print(f"Exact duplicate texts removed: {before_deduplication - len(data)}")
    print(f"Folds: {N_SPLITS}; repeats: {N_REPEATS}; total splits: {N_SPLITS * N_REPEATS}")
    print(f"Random seed: {RANDOM_SEED}")
    print("Scoring: accuracy, macro precision/recall/F1, Penipuan precision/recall")

    for model_name, classifier in models.items():
        pipeline = Pipeline(
            [
                ("tfidf", TfidfVectorizer()),
                ("classifier", classifier),
            ]
        )
        scores = cross_validate(
            pipeline,
            data["Teks"],
            data["label"],
            cv=cv,
            scoring=scoring,
            n_jobs=1,
            return_train_score=False,
        )
        print(f"\nMODEL: {model_name}")
        for metric_name in scoring:
            values = scores[f"test_{metric_name}"]
            print(f"{metric_name}: {values.mean():.4f} ± {values.std(ddof=1):.4f}")


if __name__ == "__main__":
    main()
