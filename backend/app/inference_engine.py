import json
from pathlib import Path
import joblib
import pandas as pd
import tensorflow as tf

BASE_DIR = Path(__file__).resolve().parents[2]
SAVED_DIR = BASE_DIR / "ml_models" / "saved_models"

NUMERIC_FEATURES = [
    "soil_ph",
    "nitrogen",
    "phosphorus",
    "potassium",
    "rainfall",
    "temperature",
    "humidity",
    "fertilizer_usage",
    "cultivated_area",
]
CATEGORICAL_FEATURES = ["crop_type"]
ALL_FEATURES = NUMERIC_FEATURES + CATEGORICAL_FEATURES


class AgriFedEngine:
    def __init__(self, saved_dir: Path = SAVED_DIR) -> None:
        self.saved_dir = Path(saved_dir)
        self.preprocessor = joblib.load(self.saved_dir / "preprocessor.joblib")
        self.model = tf.keras.models.load_model(self.saved_dir / "global_fl_model.keras")
        self.metrics = json.loads(
            (self.saved_dir / "metrics_summary.json").read_text(encoding="utf-8")
        )

    def predict(self, payload: dict) -> float:
        missing = [k for k in ALL_FEATURES if k not in payload]
        if missing:
            raise ValueError(f"Missing required fields: {missing}")

        row = {}
        for col in NUMERIC_FEATURES:
            val = float(payload[col])
            if pd.isna(val):
                raise ValueError(f"Invalid numeric value for {col}")
            row[col] = val
        row["crop_type"] = str(payload["crop_type"]).strip().lower()

        df = pd.DataFrame([row], columns=ALL_FEATURES)
        X = self.preprocessor.transform(df)
        pred = self.model.predict(X, verbose=0).reshape(-1)[0]
        return round(float(pred), 4)

    def get_metrics(self) -> dict:
        return self.metrics