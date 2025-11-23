import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../state/app_state.dart';
import '../../../data/remote/api_service.dart';
import '../models/sensor_data.dart';
import '../widgets/sensor_card.dart';
import '../widgets/irrigation_prediction_card.dart';

class AnalyticsDashboardPage extends StatefulWidget {
  const AnalyticsDashboardPage({super.key});

  @override
  State<AnalyticsDashboardPage> createState() => _AnalyticsDashboardPageState();
}

class _AnalyticsDashboardPageState extends State<AnalyticsDashboardPage> {
  final ApiService _apiService = ApiService();
  List<SensorData> _sensorData = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSensorData();
  }

  Future<void> _loadSensorData() async {
    setState(() => _isLoading = true);
    
    try {
      // Replace with actual farm ID
      final data = await _apiService.getSensorData('farm_1');
      setState(() {
        _sensorData = data.map((json) => SensorData.fromJson(json)).toList();
      });
      
      Provider.of<AppState>(context, listen: false).setSensorData(_sensorData);
    } catch (e) {
      print('Error loading sensor data: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Farm Analytics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadSensorData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadSensorData,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildOverviewCards(),
                    const SizedBox(height: 24),
                    const IrrigationPredictionCard(),
                    const SizedBox(height: 24),
                    _buildSensorCharts(),
                    const SizedBox(height: 24),
                    _buildSensorList(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildOverviewCards() {
    if (_sensorData.isEmpty) {
      return const SizedBox.shrink();
    }

    final soilMoisture = _sensorData
        .where((s) => s.sensorType == 'soil_moisture')
        .firstOrNull;
    final ph = _sensorData.where((s) => s.sensorType == 'ph').firstOrNull;
    final temperature = _sensorData
        .where((s) => s.sensorType == 'temperature')
        .firstOrNull;

    return Row(
      children: [
        Expanded(
          child: SensorCard(
            title: 'Soil Moisture',
            value: soilMoisture?.value ?? 0.0,
            unit: '%',
            icon: Icons.water_drop,
            color: Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: SensorCard(
            title: 'pH Level',
            value: ph?.value ?? 0.0,
            unit: '',
            icon: Icons.science,
            color: Colors.purple,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: SensorCard(
            title: 'Temperature',
            value: temperature?.value ?? 0.0,
            unit: '°C',
            icon: Icons.thermostat,
            color: Colors.orange,
          ),
        ),
      ],
    );
  }

  Widget _buildSensorCharts() {
    if (_sensorData.isEmpty) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sensor Trends (24h)',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: true),
                  titlesData: FlTitlesData(show: true),
                  borderData: FlBorderData(show: true),
                  lineBarsData: [
                    LineChartBarData(
                      spots: _sensorData.asMap().entries.map((e) {
                        return FlSpot(
                          e.key.toDouble(),
                          e.value.value,
                        );
                      }).toList(),
                      isCurved: true,
                      color: Theme.of(context).colorScheme.primary,
                      barWidth: 3,
                      dotData: FlDotData(show: false),
                      belowBarData: BarAreaData(show: false),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSensorList() {
    if (_sensorData.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: Text(
              'No sensor data available',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ),
      );
    }

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              'All Sensors',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _sensorData.length,
            itemBuilder: (context, index) {
              final sensor = _sensorData[index];
              return ListTile(
                leading: Icon(_getSensorIcon(sensor.sensorType)),
                title: Text(sensor.sensorType.replaceAll('_', ' ').toUpperCase()),
                subtitle: Text('Last updated: ${_formatTime(sensor.timestamp)}'),
                trailing: Text(
                  '${sensor.value.toStringAsFixed(1)} ${sensor.unit}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  IconData _getSensorIcon(String type) {
    switch (type) {
      case 'soil_moisture':
        return Icons.water_drop;
      case 'ph':
        return Icons.science;
      case 'temperature':
        return Icons.thermostat;
      case 'ec':
        return Icons.electric_bolt;
      default:
        return Icons.sensors;
    }
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}

