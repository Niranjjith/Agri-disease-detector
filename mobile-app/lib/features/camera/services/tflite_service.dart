import 'dart:typed_data';
import 'dart:io';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;
import '../../../core/constants/app_constants.dart';

class TfLiteService {
  Interpreter? _interpreter;
  bool _isLoaded = false;
  
  bool get isLoaded => _isLoaded;

  Future<bool> loadModel() async {
    try {
      // Try to load from assets first
      try {
        _interpreter = await Interpreter.fromAsset(AppConstants.tfliteModelPath);
      } catch (e) {
        // If not in assets, try to load from file system
        final modelFile = File(AppConstants.tfliteModelPath);
        if (await modelFile.exists()) {
          _interpreter = Interpreter.fromFile(modelFile);
        } else {
          print('Warning: TFLite model file not found at ${AppConstants.tfliteModelPath}');
          print('Disease detection will be disabled. Please add the model file to assets/models/');
          _isLoaded = false;
          return false;
        }
      }

      _interpreter!.allocateTensors();
      _isLoaded = true;
      print('TFLite model loaded successfully');
      return true;
    } catch (e) {
      print('Error loading TFLite model: $e');
      print('Disease detection will be disabled');
      _isLoaded = false;
      return false;
    }
  }

  Future<Map<String, dynamic>?> predict(Uint8List imageBytes) async {
    if (!_isLoaded || _interpreter == null) {
      return null;
    }

    try {
      // Decode and preprocess image
      final image = img.decodeImage(imageBytes);
      if (image == null) return null;

      final resized = img.copyResize(
        image,
        width: AppConstants.imageSize,
        height: AppConstants.imageSize,
      );

      // Get input and output tensor details
      final inputTensor = _interpreter!.getInputTensors()[0];
      final outputTensor = _interpreter!.getOutputTensors()[0];
      
      // Prepare input buffer as nested list matching the expected shape
      final inputBuffer = List.generate(
        1,
        (_) => List.generate(
          AppConstants.imageSize,
          (_) => List.generate(
            AppConstants.imageSize,
            (_) => List.generate(3, (_) => 0.0),
          ),
        ),
      );

      // Fill input buffer with normalized pixel values
      for (int y = 0; y < AppConstants.imageSize; y++) {
        for (int x = 0; x < AppConstants.imageSize; x++) {
          final pixel = resized.getPixel(x, y);
          inputBuffer[0][y][x][0] = pixel.r / 255.0;
          inputBuffer[0][y][x][1] = pixel.g / 255.0;
          inputBuffer[0][y][x][2] = pixel.b / 255.0;
        }
      }

      // Prepare output buffer
      final outputSize = outputTensor.shape.reduce((a, b) => a * b);
      final outputBuffer = List.filled(outputSize, 0.0);

      // Run inference
      _interpreter!.run(inputBuffer, outputBuffer);

      // Process output
      final output = outputBuffer as List;
      final maxIndex = output.indexOf(output.reduce((a, b) => a > b ? a : b));
      final confidence = output[maxIndex];

      // Class names (should match your model)
      final classNames = ['Healthy', 'Early Blight', 'Late Blight'];
      final diseaseName = maxIndex < classNames.length
          ? classNames[maxIndex]
          : 'Unknown';

      return {
        'disease': diseaseName,
        'confidence': confidence,
        'boxes': _extractBoundingBoxes(output), // If using object detection
      };
    } catch (e) {
      print('Prediction error: $e');
      return null;
    }
  }

  List<Map<String, dynamic>> _extractBoundingBoxes(dynamic output) {
    // This is a placeholder - implement based on your model's output format
    // For object detection models, you'd parse bounding boxes here
    return [];
  }

  void dispose() {
    _interpreter?.close();
    _isLoaded = false;
  }
}
