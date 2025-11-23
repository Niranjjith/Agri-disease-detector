import 'package:google_maps_flutter/google_maps_flutter.dart';

class NdviData {
  final String id;
  final double averageNdvi;
  final List<NdviZone> zones;
  final DateTime timestamp;

  NdviData({
    required this.id,
    required this.averageNdvi,
    required this.zones,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'average_ndvi': averageNdvi,
      'zones': zones.map((z) => z.toJson()).toList(),
      'timestamp': timestamp.millisecondsSinceEpoch,
    };
  }

  factory NdviData.fromJson(Map<String, dynamic> json) {
    return NdviData(
      id: json['id'] ?? '',
      averageNdvi: (json['average_ndvi'] ?? json['averageNdvi'] ?? 0.0).toDouble(),
      zones: (json['zones'] ?? []).map((z) => NdviZone.fromJson(z)).toList(),
      timestamp: DateTime.fromMillisecondsSinceEpoch(
        json['timestamp'] ?? DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }
}

class NdviZone {
  final String id;
  final double ndvi;
  final List<LatLng> coordinates;
  final LatLng center;

  NdviZone({
    required this.id,
    required this.ndvi,
    required this.coordinates,
    required this.center,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ndvi': ndvi,
      'coordinates': coordinates.map((c) => {'lat': c.latitude, 'lng': c.longitude}).toList(),
      'center': {'lat': center.latitude, 'lng': center.longitude},
    };
  }

  factory NdviZone.fromJson(Map<String, dynamic> json) {
    return NdviZone(
      id: json['id'] ?? '',
      ndvi: (json['ndvi'] ?? 0.0).toDouble(),
      coordinates: (json['coordinates'] ?? []).map((c) {
        return LatLng(
          (c['lat'] ?? c['latitude'] ?? 0.0).toDouble(),
          (c['lng'] ?? c['longitude'] ?? 0.0).toDouble(),
        );
      }).toList(),
      center: LatLng(
        (json['center']?['lat'] ?? json['center']?['latitude'] ?? 0.0).toDouble(),
        (json['center']?['lng'] ?? json['center']?['longitude'] ?? 0.0).toDouble(),
      ),
    );
  }
}

