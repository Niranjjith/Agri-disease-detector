import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../state/app_state.dart';

class IrrigationPredictionCard extends StatelessWidget {
  const IrrigationPredictionCard({super.key});

  @override
  Widget build(BuildContext context) {
    final sensorData = Provider.of<AppState>(context).sensorData;
    final soilMoisture = sensorData
        .where((s) => s.sensorType == 'soil_moisture')
        .firstOrNull;

    if (soilMoisture == null) {
      return const SizedBox.shrink();
    }

    final needsIrrigation = soilMoisture.value < 40;
    final prediction = _calculateIrrigationNeeds(soilMoisture.value);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  needsIrrigation ? Icons.water_drop : Icons.check_circle,
                  color: needsIrrigation ? Colors.blue : Colors.green,
                ),
                const SizedBox(width: 8),
                Text(
                  'Irrigation Prediction',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              needsIrrigation
                  ? 'Irrigation needed soon'
                  : 'Irrigation not needed',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: needsIrrigation ? Colors.blue : Colors.green,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              prediction,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (needsIrrigation) ...[
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.schedule),
                label: const Text('Schedule Irrigation'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _calculateIrrigationNeeds(double moisture) {
    if (moisture < 30) {
      return 'Critical: Soil moisture is very low. Irrigate immediately.';
    } else if (moisture < 40) {
      return 'Low: Soil moisture is below optimal. Consider irrigating within 24 hours.';
    } else if (moisture < 60) {
      return 'Optimal: Soil moisture is at a good level. Monitor regularly.';
    } else {
      return 'High: Soil moisture is sufficient. No irrigation needed.';
    }
  }
}

