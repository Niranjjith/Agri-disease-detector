import tensorflow as tf

def convert_to_tflite(model_path, output_path):
    model = tf.keras.models.load_model(model_path)
    
    converter = tf.lite.TFLiteConverter.from_keras_model(model)
    converter.optimizations = [tf.lite.Optimize.DEFAULT]

    tflite_model = converter.convert()

    with open(output_path, "wb") as f:
        f.write(tflite_model)

    print(f"TFLite model saved at: {output_path}")


if __name__ == "__main__":
    convert_to_tflite("trained-models/model.h5", "trained-models/model.tflite")
