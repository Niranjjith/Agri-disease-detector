import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:uuid/uuid.dart';
import '../../../state/app_state.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/remote/api_service.dart';
import '../../../data/local/database_helper.dart';
import '../../diagnosis/models/disease_detection.dart';
import '../services/tflite_service.dart';
import '../widgets/detection_overlay.dart';

class RealtimeCameraPage extends StatefulWidget {
  const RealtimeCameraPage({super.key});

  @override
  State<RealtimeCameraPage> createState() => _RealtimeCameraPageState();
}

class _RealtimeCameraPageState extends State<RealtimeCameraPage> {
  CameraController? _controller;
  List<CameraDescription>? _cameras;
  bool _isInitialized = false;
  bool _isDetecting = false;
  DiseaseDetection? _currentDetection;
  Timer? _detectionTimer;
  final TfLiteService _tfliteService = TfLiteService();
  final ApiService _apiService = ApiService();
  Position? _currentPosition;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
    _getCurrentLocation();
  }

  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras != null && _cameras!.isNotEmpty) {
        _controller = CameraController(
          _cameras![0],
          ResolutionPreset.high,
          enableAudio: false,
        );

        await _controller!.initialize();
        
        // Try to load model, but don't fail if it's missing
        final modelLoaded = await _tfliteService.loadModel();
        if (!modelLoaded) {
          print('Camera initialized but disease detection is disabled (model not found)');
        }
        
        setState(() => _isInitialized = true);
        
        // Only start detection if model is loaded
        if (modelLoaded) {
          _startDetection();
        }
      }
    } catch (e) {
      print('Error initializing camera: $e');
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return;
        }
      }

      _currentPosition = await Geolocator.getCurrentPosition();
    } catch (e) {
      print('Error getting location: $e');
    }
  }

  void _startDetection() {
    _detectionTimer?.cancel();
    // Only start detection if model is loaded
    if (!_tfliteService.isLoaded) {
      return;
    }
    _detectionTimer = Timer.periodic(
      const Duration(milliseconds: AppConstants.detectionIntervalMs),
      (_) => _detectDisease(),
    );
  }

  Future<void> _detectDisease() async {
    if (!_isInitialized || _controller == null || !_controller!.value.isInitialized || _isDetecting) {
      return;
    }

    setState(() => _isDetecting = true);
    Provider.of<AppState>(context, listen: false).setDetecting(true);

    try {
      final image = await _controller!.takePicture();
      final imageBytes = await image.readAsBytes();
      
      // Run on-device inference
      final result = await _tfliteService.predict(imageBytes);
      
      if (result != null && result['confidence'] > AppConstants.confidenceThreshold) {
        final detection = DiseaseDetection(
          id: const Uuid().v4(),
          diseaseName: result['disease'],
          confidence: result['confidence'],
          imagePath: image.path,
          latitude: _currentPosition?.latitude,
          longitude: _currentPosition?.longitude,
          timestamp: DateTime.now(),
          boundingBoxes: result['boxes'],
        );

        setState(() => _currentDetection = detection);
        Provider.of<AppState>(context, listen: false).setCurrentDetection(detection);

        // Save to local database
        await DatabaseHelper.instance.insertDetection(detection.toJson());

        // Try to sync if online
        if (Provider.of<AppState>(context, listen: false).isOnline) {
          try {
            await _apiService.uploadDetection(detection.toJson());
          } catch (e) {
            print('Failed to sync detection: $e');
          }
        }

        // Show notification for high confidence detections
        if (result['confidence'] > 0.7) {
          _showDetectionAlert(detection);
        }
      }
    } catch (e) {
      print('Detection error: $e');
    } finally {
      setState(() => _isDetecting = false);
      Provider.of<AppState>(context, listen: false).setDetecting(false);
    }
  }

  void _showDetectionAlert(DiseaseDetection detection) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Disease Detected!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Disease: ${detection.diseaseName}'),
            Text('Confidence: ${(detection.confidence * 100).toStringAsFixed(1)}%'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _detectionTimer?.cancel();
    _controller?.dispose();
    _tfliteService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized || _controller == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Initializing camera...'),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Real-time Detection'),
        actions: [
          IconButton(
            icon: Icon(_isDetecting ? Icons.stop : Icons.play_arrow),
            onPressed: () {
              if (_isDetecting) {
                _detectionTimer?.cancel();
              } else {
                _startDetection();
              }
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          CameraPreview(_controller!),
          if (_currentDetection != null)
            DetectionOverlay(
              detection: _currentDetection!,
            ),
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: _buildDetectionInfo(),
          ),
        ],
      ),
    );
  }

  Widget _buildDetectionInfo() {
    if (_currentDetection == null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Row(
          children: [
            Icon(Icons.search, color: Colors.white),
            SizedBox(width: 8),
            Text(
              'Scanning for diseases...',
              style: TextStyle(color: Colors.white),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: Colors.orange,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _currentDetection!.diseaseName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Confidence: ${(_currentDetection!.confidence * 100).toStringAsFixed(1)}%',
            style: const TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}
