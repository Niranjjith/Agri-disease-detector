from fastapi import FastAPI, File, UploadFile, WebSocket
from fastapi.responses import JSONResponse, StreamingResponse
from fastapi.middleware.cors import CORSMiddleware
import tensorflow as tf
import numpy as np
from PIL import Image
import io
import asyncio
import base64
import os
from pathlib import Path

app = FastAPI(title="Crop Disease Detection API - Real-time")

# CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Model configuration
MODEL_PATH = "trained-models/model.tflite"
CLASS_NAMES = ["Healthy", "Early Blight", "Late Blight"]

# Initialize model
interpreter = None
input_details = None
output_details = None
model_loaded = False

def load_model():
    """Load TFLite model with error handling"""
    global interpreter, input_details, output_details, model_loaded
    
    try:
        # Check if model file exists
        if not os.path.exists(MODEL_PATH):
            print(f"WARNING: Model file not found at {MODEL_PATH}")
            print("The API will run in mock mode. Predictions will return random results.")
            model_loaded = False
            return False
        
        # Check if file is not empty
        file_size = os.path.getsize(MODEL_PATH)
        if file_size == 0:
            print(f"WARNING: Model file is empty at {MODEL_PATH}")
            print("The API will run in mock mode. Predictions will return random results.")
            model_loaded = False
            return False
        
        # Try to load the model
        interpreter = tf.lite.Interpreter(model_path=MODEL_PATH)
        interpreter.allocate_tensors()
        
        input_details = interpreter.get_input_details()
        output_details = interpreter.get_output_details()
        
        print(f"✓ Model loaded successfully from {MODEL_PATH}")
        print(f"  Input shape: {input_details[0]['shape']}")
        print(f"  Output shape: {output_details[0]['shape']}")
        model_loaded = True
        return True
        
    except Exception as e:
        print(f"ERROR: Failed to load model: {e}")
        print("The API will run in mock mode. Predictions will return random results.")
        model_loaded = False
        return False

# Load model on startup
load_model()

def mock_predict():
    """Generate mock prediction for development/testing"""
    import random
    class_id = random.randint(0, len(CLASS_NAMES) - 1)
    confidence = random.uniform(0.6, 0.95)
    return {
        "disease": CLASS_NAMES[class_id],
        "confidence": confidence,
        "class_id": class_id,
        "mock": True,
        "all_predictions": {
            name: random.uniform(0.1, 0.9) if i == class_id else random.uniform(0.01, 0.3)
            for i, name in enumerate(CLASS_NAMES)
        }
    }

def preprocess(img):
    img = img.resize((224, 224))
    img = np.array(img) / 255.0
    return np.expand_dims(img, axis=0).astype(np.float32)

@app.post("/predict")
async def predict(file: UploadFile = File(...)):
    """Single image prediction endpoint"""
    try:
        if not model_loaded:
            # Return mock prediction if model not loaded
            result = mock_predict()
            result["warning"] = "Model not loaded. Returning mock prediction."
            return JSONResponse(result)
        
        img = Image.open(io.BytesIO(await file.read())).convert("RGB")
        img_array = preprocess(img)

        interpreter.set_tensor(input_details[0]['index'], img_array)
        interpreter.invoke()

        output = interpreter.get_tensor(output_details[0]['index'])
        class_id = np.argmax(output)
        confidence = float(np.max(output))

        return JSONResponse({
            "disease": CLASS_NAMES[class_id],
            "confidence": confidence,
            "class_id": int(class_id),
            "all_predictions": {
                name: float(output[0][i]) for i, name in enumerate(CLASS_NAMES)
            }
        })
    except Exception as e:
        return JSONResponse(
            {"error": str(e), "mock": True},
            status_code=500
        )

@app.post("/predict-stream")
async def predict_stream(file: UploadFile = File(...)):
    """Stream prediction results for real-time processing"""
    try:
        if not model_loaded:
            result = mock_predict()
            result["warning"] = "Model not loaded. Returning mock prediction."
            result["timestamp"] = asyncio.get_event_loop().time()
            result["boxes"] = []
            return JSONResponse(result)
        
        img = Image.open(io.BytesIO(await file.read())).convert("RGB")
        img_array = preprocess(img)

        interpreter.set_tensor(input_details[0]['index'], img_array)
        interpreter.invoke()

        output = interpreter.get_tensor(output_details[0]['index'])
        class_id = np.argmax(output)
        confidence = float(np.max(output))

        # Return with bounding box support (for object detection models)
        result = {
            "disease": CLASS_NAMES[class_id],
            "confidence": confidence,
            "class_id": int(class_id),
            "boxes": [],  # Add bounding boxes if using object detection
            "timestamp": asyncio.get_event_loop().time()
        }

        return JSONResponse(result)
    except Exception as e:
        return JSONResponse(
            {"error": str(e), "mock": True},
            status_code=500
        )

@app.websocket("/ws/predict")
async def websocket_predict(websocket: WebSocket):
    """WebSocket endpoint for real-time streaming predictions"""
    await websocket.accept()
    
    try:
        while True:
            # Receive image data
            data = await websocket.receive_bytes()
            
            if not model_loaded:
                result = mock_predict()
                result["warning"] = "Model not loaded. Returning mock prediction."
                result["timestamp"] = asyncio.get_event_loop().time()
                await websocket.send_json(result)
                continue
            
            # Decode image
            img = Image.open(io.BytesIO(data)).convert("RGB")
            img_array = preprocess(img)

            # Run inference
            interpreter.set_tensor(input_details[0]['index'], img_array)
            interpreter.invoke()

            output = interpreter.get_tensor(output_details[0]['index'])
            class_id = np.argmax(output)
            confidence = float(np.max(output))

            # Send result back
            result = {
                "disease": CLASS_NAMES[class_id],
                "confidence": confidence,
                "class_id": int(class_id),
                "timestamp": asyncio.get_event_loop().time()
            }

            await websocket.send_json(result)
            
    except Exception as e:
        await websocket.send_json({"error": str(e), "mock": True})
    finally:
        await websocket.close()

@app.get("/health")
async def health():
    """Health check endpoint"""
    return JSONResponse({
        "status": "healthy",
        "model_loaded": model_loaded,
        "model_path": MODEL_PATH,
        "model_exists": os.path.exists(MODEL_PATH) if MODEL_PATH else False,
        "classes": CLASS_NAMES
    })

@app.post("/reload-model")
async def reload_model():
    """Reload the model (useful after updating model file)"""
    success = load_model()
    return JSONResponse({
        "success": success,
        "model_loaded": model_loaded,
        "message": "Model loaded successfully" if success else "Failed to load model. Running in mock mode."
    })

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
