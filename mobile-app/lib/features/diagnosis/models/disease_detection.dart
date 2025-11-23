class DiseaseDetection {
  final String id;
  final String diseaseName;
  final double confidence;
  final String? imagePath;
  final double? latitude;
  final double? longitude;
  final DateTime timestamp;
  final List<BoundingBox>? boundingBoxes;
  final bool synced;

  DiseaseDetection({
    required this.id,
    required this.diseaseName,
    required this.confidence,
    this.imagePath,
    this.latitude,
    this.longitude,
    required this.timestamp,
    this.boundingBoxes,
    this.synced = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'disease_name': diseaseName,
      'confidence': confidence,
      'image_path': imagePath,
      'latitude': latitude,
      'longitude': longitude,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'bounding_boxes': boundingBoxes?.map((b) => b.toJson()).toList(),
      'synced': synced ? 1 : 0,
    };
  }

  factory DiseaseDetection.fromJson(Map<String, dynamic> json) {
    return DiseaseDetection(
      id: json['id'] ?? json['id'],
      diseaseName: json['disease_name'] ?? json['diseaseName'],
      confidence: (json['confidence'] ?? 0.0).toDouble(),
      imagePath: json['image_path'] ?? json['imagePath'],
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
      timestamp: DateTime.fromMillisecondsSinceEpoch(
        json['timestamp'] ?? json['timestamp'],
      ),
      boundingBoxes: json['bounding_boxes'] != null
          ? (json['bounding_boxes'] as List)
              .map((b) => BoundingBox.fromJson(b))
              .toList()
          : null,
      synced: (json['synced'] ?? 0) == 1,
    );
  }
}

class BoundingBox {
  final double x;
  final double y;
  final double width;
  final double height;
  final String label;
  final double confidence;

  BoundingBox({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.label,
    required this.confidence,
  });

  Map<String, dynamic> toJson() {
    return {
      'x': x,
      'y': y,
      'width': width,
      'height': height,
      'label': label,
      'confidence': confidence,
    };
  }

  factory BoundingBox.fromJson(Map<String, dynamic> json) {
    return BoundingBox(
      x: (json['x'] ?? 0.0).toDouble(),
      y: (json['y'] ?? 0.0).toDouble(),
      width: (json['width'] ?? 0.0).toDouble(),
      height: (json['height'] ?? 0.0).toDouble(),
      label: json['label'] ?? '',
      confidence: (json['confidence'] ?? 0.0).toDouble(),
    );
  }
}

