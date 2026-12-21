import os
os.environ.setdefault("TF_CPP_MIN_LOG_LEVEL", "2")

from backend.app.inference_engine import AgriFedEngine

engine = AgriFedEngine()
print("AgriFed ready. Press Ctrl+C to exit.\n")

while True:
    try:
        payload = {
            "soil_ph": float(input("soil_ph [6.5]: ") or 6.5),
            "nitrogen": float(input("nitrogen [85]: ") or 85),
            "phosphorus": float(input("phosphorus [42]: ") or 42),
            "potassium": float(input("potassium [40]: ") or 40),
            "rainfall": float(input("rainfall [180]: ") or 180),
            "temperature": float(input("temperature [27.5]: ") or 27.5),
            "humidity": float(input("humidity [72]: ") or 72),
            "fertilizer_usage": float(input("fertilizer_usage [120]: ") or 120),
            "cultivated_area": float(input("cultivated_area [2.4]: ") or 2.4),
            "crop_type": (input("crop_type [rice]: ") or "rice").strip(),
        }
        print(f"Predicted Yield: {engine.predict(payload)} tonnes/ha\n")
    except KeyboardInterrupt:
        print("\nExiting.")
        break
    except Exception as exc:
        print(f"Error: {exc}\n")