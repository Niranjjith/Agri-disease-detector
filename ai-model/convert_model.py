"""
Convert Keras model (.h5) to TensorFlow Lite (.tflite)
"""
import tensorflow as tf
import os

def convert_h5_to_tflite(h5_path, tflite_path):
    """Convert a Keras .h5 model to TFLite format"""
    try:
        print(f"Loading model from {h5_path}...")
        model = tf.keras.models.load_model(h5_path)
        
        print("Converting to TFLite...")
        converter = tf.lite.TFLiteConverter.from_keras_model(model)
        
        # Optional: Optimize for size/speed
        # converter.optimizations = [tf.lite.Optimize.DEFAULT]
        
        tflite_model = converter.convert()
        
        print(f"Saving to {tflite_path}...")
        with open(tflite_path, 'wb') as f:
            f.write(tflite_model)
        
        file_size = os.path.getsize(tflite_path)
        print(f"✓ Conversion successful!")
        print(f"  Model size: {file_size / 1024 / 1024:.2f} MB")
        return True
        
    except Exception as e:
        print(f"✗ Conversion failed: {e}")
        return False

if __name__ == "__main__":
    h5_model = "trained-models/model.h5"
    tflite_model = "trained-models/model.tflite"
    
    if os.path.exists(h5_model):
        convert_h5_to_tflite(h5_model, tflite_model)
    else:
        print(f"Error: {h5_model} not found!")
        print("Please ensure you have a trained model file.")


