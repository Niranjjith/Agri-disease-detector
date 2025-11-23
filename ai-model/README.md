# AI Model Service - Agricultural Disease Detection

FastAPI service for real-time crop disease detection using TensorFlow Lite.

## Setup

1. Install dependencies:
```bash
pip install -r requirements.txt
```

2. Place your trained TFLite model:
   - Model file should be at: `trained-models/model.tflite`
   - The model should accept 224x224 RGB images
   - Output should be class probabilities for: ["Healthy", "Early Blight", "Late Blight"]

## Running

```bash
python app.py
```

Or with uvicorn directly:
```bash
uvicorn app:app --host 0.0.0.0 --port 8000 --reload
```

## API Endpoints

### Health Check
- `GET /health` - Check service status and model loading state

### Predictions
- `POST /predict` - Single image prediction
- `POST /predict-stream` - Stream prediction (for real-time)
- `WS /ws/predict` - WebSocket endpoint for continuous predictions

### Model Management
- `POST /reload-model` - Reload the model (useful after updating model file)

## Mock Mode

If the model file is missing, corrupted, or fails to load, the service will run in **mock mode**:
- All predictions will return random but realistic results
- Responses will include `"mock": true` and a warning message
- This allows the API to run for testing even without a trained model

## Model Requirements

- **Format**: TensorFlow Lite (.tflite)
- **Input**: 224x224 RGB images
- **Output**: Class probabilities for 3 classes:
  1. Healthy
  2. Early Blight
  3. Late Blight

## Converting Your Model

If you have a trained Keras model (.h5), convert it to TFLite:

```python
import tensorflow as tf

# Load your Keras model
model = tf.keras.models.load_model('trained-models/model.h5')

# Convert to TFLite
converter = tf.lite.TFLiteConverter.from_keras_model(model)
tflite_model = converter.convert()

# Save
with open('trained-models/model.tflite', 'wb') as f:
    f.write(tflite_model)
```

## Example Request

```bash
curl -X POST "http://localhost:8000/predict" \
  -H "Content-Type: multipart/form-data" \
  -F "file=@test_image.jpg"
```

## Response Format

```json
{
  "disease": "Early Blight",
  "confidence": 0.87,
  "class_id": 1,
  "all_predictions": {
    "Healthy": 0.05,
    "Early Blight": 0.87,
    "Late Blight": 0.08
  }
}
```

If in mock mode:
```json
{
  "disease": "Early Blight",
  "confidence": 0.82,
  "class_id": 1,
  "mock": true,
  "warning": "Model not loaded. Returning mock prediction."
}
```


