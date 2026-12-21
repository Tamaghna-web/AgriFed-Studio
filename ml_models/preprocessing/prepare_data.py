import os
import joblib
import pandas as pd
from sklearn.compose import ColumnTransformer
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import OneHotEncoder, StandardScaler

NUMERIC_FEATURES = [
    "soil_ph", "nitrogen", "phosphorus", "potassium",
    "rainfall", "temperature", "humidity", "fertilizer_usage", "cultivated_area"
]
CATEGORICAL_FEATURES = ["crop_type"]
TARGET = "yield_tonnes_per_ha"

def main():
    for d in ["datasets/farm_a", "datasets/farm_b", "datasets/farm_c", "ml_models/saved_models"]:
        os.makedirs(d, exist_ok=True)

    master_path = "datasets/master_crop_yield.csv"
    if not os.path.exists(master_path):
        raise FileNotFoundError(f"Missing {master_path}. Run adapt_kaggle_yield_df.py first.")

    df = pd.read_csv(master_path).drop_duplicates().dropna()
    X = df[NUMERIC_FEATURES + CATEGORICAL_FEATURES]
    y = df[TARGET]

    X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)

    preprocessor = ColumnTransformer([
        ("num", StandardScaler(), NUMERIC_FEATURES),
        ("cat", OneHotEncoder(handle_unknown="ignore", sparse_output=False), CATEGORICAL_FEATURES),
    ])
    preprocessor.fit(X_train)
    joblib.dump(preprocessor, "ml_models/saved_models/preprocessor.joblib")

    test_df = X_test.copy()
    test_df[TARGET] = y_test.values
    test_df.to_csv("datasets/global_test.csv", index=False)

    train_df = X_train.copy()
    train_df[TARGET] = y_train.values
    train_df = train_df.sort_values("rainfall").reset_index(drop=True)

    n = len(train_df)
    splits = {
        "farm_a": train_df.iloc[: n // 3],
        "farm_b": train_df.iloc[n // 3 : 2 * (n // 3)],
        "farm_c": train_df.iloc[2 * (n // 3) :],
    }
    for name, part in splits.items():
        out_path = f"datasets/{name}/train.csv"
        part.to_csv(out_path, index=False)
        print(f"Saved {name}: {len(part)} rows -> {out_path}")

if __name__ == "__main__":
    main()
