import numpy as np
import pandas as pd

src = "datasets/raw_kaggle/yield_df.csv"
out = "datasets/master_crop_yield.csv"

df = pd.read_csv(src).drop_duplicates().dropna(subset=["Item", "hg/ha_yield"])
rng = np.random.default_rng(42)

adapted = pd.DataFrame({
    "crop_type": df["Item"].astype(str),
    "soil_ph": np.round(rng.uniform(5.8, 7.5, size=len(df)), 2),
    "nitrogen": np.round(rng.uniform(40, 120, size=len(df)), 1),
    "phosphorus": np.round(rng.uniform(20, 80, size=len(df)), 1),
    "potassium": np.round(rng.uniform(30, 110, size=len(df)), 1),
    "rainfall": pd.to_numeric(df.get("average_rain_fall_mm_per_year", 1000), errors="coerce").fillna(1000.0),
    "temperature": pd.to_numeric(df.get("avg_temp", 25.0), errors="coerce").fillna(25.0),
    "humidity": np.round(rng.uniform(50, 85, size=len(df)), 1),
    "fertilizer_usage": pd.to_numeric(df.get("pesticides_tonnes", 100), errors="coerce").fillna(100.0),
    "cultivated_area": np.round(rng.uniform(1.0, 20.0, size=len(df)), 2),
    "yield_tonnes_per_ha": (pd.to_numeric(df["hg/ha_yield"], errors="coerce") / 10000.0).round(4),
}).dropna(subset=["yield_tonnes_per_ha"])

adapted.to_csv(out, index=False)
print(f"Wrote {len(adapted)} rows -> {out}")
