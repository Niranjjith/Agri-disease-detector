import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../state/app_state.dart';
import '../../../data/remote/api_service.dart';
import '../models/weather_data.dart';
import '../widgets/weather_card.dart';
import '../services/weather_service.dart';
import '../../../core/constants/app_constants.dart';

class WeatherForecastPage extends StatefulWidget {
  const WeatherForecastPage({super.key});

  @override
  State<WeatherForecastPage> createState() => _WeatherForecastPageState();
}

class _WeatherForecastPageState extends State<WeatherForecastPage> {
  final WeatherService _weatherService = WeatherService();
  final ApiService _apiService = ApiService();
  List<WeatherData> _forecast = [];
  double? _diseaseRisk;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadWeatherData();
  }

  Future<void> _loadWeatherData() async {
    setState(() => _isLoading = true);
    
    try {
      final appState = Provider.of<AppState>(context, listen: false);
      // Get location from app state or use default
      final lat = 0.0; // Get from location service
      final lon = 0.0;
      
      final weatherJson = await _apiService.getWeatherData(lat, lon);
      final weather = WeatherData.fromJson(weatherJson);
      
      // Calculate disease risk
      final riskData = await _apiService.getDiseaseRiskForecast(
        lat,
        lon,
        weatherJson,
      );
      
      setState(() {
        _diseaseRisk = riskData['risk']?.toDouble();
        _forecast = [weather]; // Add forecast data
      });
      
      Provider.of<AppState>(context, listen: false).setCurrentWeather(weather);
      Provider.of<AppState>(context, listen: false).setDiseaseRisk(_diseaseRisk ?? 0.0);
    } catch (e) {
      print('Error loading weather: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather & Disease Risk'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadWeatherData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadWeatherData,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const WeatherCard(),
                    const SizedBox(height: 24),
                    _buildDiseaseRiskCard(),
                    const SizedBox(height: 24),
                    _buildRiskFactorsCard(),
                    const SizedBox(height: 24),
                    _buildForecastChart(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildDiseaseRiskCard() {
    final risk = _diseaseRisk ?? 0.0;
    final riskLevel = risk > AppConstants.highRiskThreshold
        ? 'High'
        : risk > AppConstants.mediumRiskThreshold
            ? 'Medium'
            : 'Low';
    final riskColor = risk > AppConstants.highRiskThreshold
        ? Colors.red
        : risk > AppConstants.mediumRiskThreshold
            ? Colors.orange
            : Colors.green;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Disease Risk Forecast',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        riskLevel,
                        style: Theme.of(context).textTheme.displaySmall?.copyWith(
                              color: riskColor,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Text(
                        '${(risk * 100).toStringAsFixed(1)}%',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 100,
                  height: 100,
                  child: CircularProgressIndicator(
                    value: risk,
                    strokeWidth: 10,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: AlwaysStoppedAnimation<Color>(riskColor),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRiskFactorsCard() {
    final weather = Provider.of<AppState>(context).currentWeather;
    if (weather == null) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Risk Factors',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            _buildRiskFactor(
              'Temperature',
              '${weather.temperature.toStringAsFixed(1)}°C',
              _getTempRisk(weather.temperature),
            ),
            const SizedBox(height: 12),
            _buildRiskFactor(
              'Humidity',
              '${weather.humidity.toStringAsFixed(1)}%',
              _getHumidityRisk(weather.humidity),
            ),
            const SizedBox(height: 12),
            _buildRiskFactor(
              'Wind Speed',
              '${weather.windSpeed.toStringAsFixed(1)} m/s',
              _getWindRisk(weather.windSpeed),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRiskFactor(String label, String value, String risk) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyLarge),
        Text(value, style: Theme.of(context).textTheme.bodyMedium),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: risk == 'Optimal' ? Colors.green.shade100 : Colors.orange.shade100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            risk,
            style: TextStyle(
              color: risk == 'Optimal' ? Colors.green : Colors.orange,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  String _getTempRisk(double temp) {
    if (temp >= AppConstants.optimalTempMin &&
        temp <= AppConstants.optimalTempMax) {
      return 'Optimal';
    }
    return 'Risk';
  }

  String _getHumidityRisk(double humidity) {
    if (humidity >= AppConstants.optimalHumidityMin &&
        humidity <= AppConstants.optimalHumidityMax) {
      return 'Optimal';
    }
    return 'Risk';
  }

  String _getWindRisk(double wind) {
    return wind > 10 ? 'Risk' : 'Optimal';
  }

  Widget _buildForecastChart() {
    if (_forecast.isEmpty) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '7-Day Forecast',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: false),
                  titlesData: FlTitlesData(show: false),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: _forecast.asMap().entries.map((e) {
                        return FlSpot(
                          e.key.toDouble(),
                          e.value.temperature,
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
}

