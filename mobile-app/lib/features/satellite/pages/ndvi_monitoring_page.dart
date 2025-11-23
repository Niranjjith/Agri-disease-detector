import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../../../data/remote/api_service.dart';
import '../../../core/constants/app_constants.dart';
import '../widgets/ndvi_status_card.dart';
import '../models/ndvi_data.dart';

class NdviMonitoringPage extends StatefulWidget {
  const NdviMonitoringPage({super.key});

  @override
  State<NdviMonitoringPage> createState() => _NdviMonitoringPageState();
}

class _NdviMonitoringPageState extends State<NdviMonitoringPage> {
  final ApiService _apiService = ApiService();
  GoogleMapController? _mapController;
  NdviData? _ndviData;
  bool _isLoading = true;
  Position? _currentPosition;
  Set<Polygon> _polygons = {};
  Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return;
      }

      _currentPosition = await Geolocator.getCurrentPosition();
      await _loadNdviData();
    } catch (e) {
      print('Error getting location: $e');
    }
  }

  Future<void> _loadNdviData() async {
    if (_currentPosition == null) return;

    setState(() => _isLoading = true);

    try {
      final data = await _apiService.getNdviData(
        _currentPosition!.latitude,
        _currentPosition!.longitude,
      );

      setState(() {
        _ndviData = NdviData.fromJson(data);
        _updateMapOverlays();
      });
    } catch (e) {
      print('Error loading NDVI data: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _updateMapOverlays() {
    if (_ndviData == null || _currentPosition == null) return;

    final polygons = <Polygon>{};
    final markers = <Marker>{};

    // Create polygons for different NDVI zones
    for (final zone in _ndviData!.zones) {
      final color = _getNdviColor(zone.ndvi);
      polygons.add(
        Polygon(
          polygonId: PolygonId(zone.id),
          points: zone.coordinates,
          fillColor: color.withOpacity(0.5),
          strokeColor: color,
          strokeWidth: 2,
        ),
      );

      // Add marker for stress zones
      if (zone.ndvi < AppConstants.stressNdviThreshold) {
        markers.add(
          Marker(
            markerId: MarkerId(zone.id),
            position: zone.center,
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueRed,
            ),
            infoWindow: InfoWindow(
              title: 'Vegetation Stress',
              snippet: 'NDVI: ${zone.ndvi.toStringAsFixed(2)}',
            ),
          ),
        );
      }
    }

    setState(() {
      _polygons = polygons;
      _markers = markers;
    });
  }

  Color _getNdviColor(double ndvi) {
    if (ndvi < AppConstants.stressNdviThreshold) {
      return Colors.red; // Stress
    } else if (ndvi < AppConstants.healthyNdviMin) {
      return Colors.orange; // Low
    } else if (ndvi < 0.6) {
      return Colors.yellow; // Moderate
    } else {
      return Colors.green; // Healthy
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_currentPosition == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('NDVI Monitoring')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Crop Health (NDVI)'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadNdviData,
          ),
        ],
      ),
      body: Column(
        children: [
          if (_ndviData != null) const NdviStatusCard(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: LatLng(
                        _currentPosition!.latitude,
                        _currentPosition!.longitude,
                      ),
                      zoom: AppConstants.defaultZoom,
                    ),
                    onMapCreated: (controller) {
                      _mapController = controller;
                    },
                    polygons: _polygons,
                    markers: _markers,
                    mapType: MapType.satellite,
                  ),
          ),
        ],
      ),
    );
  }
}

