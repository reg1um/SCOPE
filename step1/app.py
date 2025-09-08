from fastapi import FastAPI
from joblib import load
import os

app = FastAPI()

model_path = "regression.joblib"
model = None

def load_model():
    global model
    if model is None:
        if os.path.exists(model_path):
            model = load(model_path)
        else:
            raise FileNotFoundError(f"Model file {model_path} not found")
    return model


@app.get("/predict")
async def predict():
    return {"y_pred": 2}

# Curl used for example
# curl -X POST http://127.0.0.1:8000/predict \
#  -H "Content-Type: application/json" \
#  -d '{"size": 100, "number_of_bedrooms": 1, "has_a_garden": false}'

@app.post("/predict")
async def predict_post(data: dict):
    try:
        # Load model if not already loaded
        model_instance = load_model()
        
        # Extract features from the input data
        features = [
            data["size"],
            data["number_of_bedrooms"],
            int(data["has_a_garden"]),
        ]
        # Make prediction using the loaded model
        y_pred = model_instance.predict([features])[0]
        return {"y_pred": float(y_pred)}
    except Exception as e:
        return {"error": str(e)}
