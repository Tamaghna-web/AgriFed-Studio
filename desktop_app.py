import os
os.environ.setdefault("TF_CPP_MIN_LOG_LEVEL", "2")

import tkinter as tk
from tkinter import ttk, messagebox
from backend.app.inference_engine import AgriFedEngine

engine = AgriFedEngine()

root = tk.Tk()
root.title("AgriFed — Yield Predictor")
root.geometry("520x540")

fields = [
    ("soil_ph", "6.5"),
    ("nitrogen", "85"),
    ("phosphorus", "42"),
    ("potassium", "40"),
    ("rainfall", "180"),
    ("temperature", "27.5"),
    ("humidity", "72"),
    ("fertilizer_usage", "120"),
    ("cultivated_area", "2.4"),
]

entries = {}
frame = ttk.Frame(root, padding=16)
frame.pack(fill="both", expand=True)

for row_idx, (key, default) in enumerate(fields):
    ttk.Label(frame, text=key).grid(row=row_idx, column=0, sticky="w", pady=4)
    var = tk.StringVar(value=default)
    ttk.Entry(frame, textvariable=var, width=24).grid(row=row_idx, column=1, pady=4, padx=8)
    entries[key] = var

crop_row = len(fields)
ttk.Label(frame, text="crop_type").grid(row=crop_row, column=0, sticky="w", pady=4)
crop_var = tk.StringVar(value="rice")
ttk.Combobox(frame, textvariable=crop_var, values=["rice", "wheat", "maize", "cotton"], width=21).grid(
    row=crop_row, column=1, pady=4, padx=8
)

result_var = tk.StringVar(value="Predicted Yield: —")

def on_predict():
    try:
        payload = {k: float(v.get()) for k, v in entries.items()}
        payload["crop_type"] = crop_var.get().strip()
        pred = engine.predict(payload)
        result_var.set(f"Predicted Yield: {pred} tonnes/ha")
    except Exception as exc:
        messagebox.showerror("Prediction Error", str(exc))

ttk.Button(frame, text="Predict Yield", command=on_predict).grid(row=crop_row + 1, column=0, columnspan=2, pady=14)
ttk.Label(frame, textvariable=result_var, font=("Segoe UI", 12, "bold")).grid(row=crop_row + 2, column=0, columnspan=2)

root.mainloop()