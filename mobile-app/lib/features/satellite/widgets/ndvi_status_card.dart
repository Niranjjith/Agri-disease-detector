import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';

class NdviStatusCard extends StatelessWidget {
  const NdviStatusCard({super.key});

  @override
  Widget build(BuildContext context) {
    // This would typically get data from state/provider
    final averageNdvi = 0.45; // Example value
    final status = _getNdviStatus(averageNdvi);
    final color = _getNdviColor(averageNdvi);

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withOpacity(0.2),
              ),
              child: Icon(
                _getNdviIcon(averageNdvi),
                color: color,
                size: 30,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'NDVI Status',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    status,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Average: ${averageNdvi.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  averageNdvi.toStringAsFixed(2),
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  'NDVI',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getNdviStatus(double ndvi) {
    if (ndvi < AppConstants.stressNdviThreshold) {
      return 'Vegetation Stress';
    } else if (ndvi < AppConstants.healthyNdviMin) {
      return 'Low Health';
    } else if (ndvi < 0.6) {
      return 'Moderate Health';
    } else {
      return 'Healthy';
    }
  }

  Color _getNdviColor(double ndvi) {
    if (ndvi < AppConstants.stressNdviThreshold) {
      return Colors.red;
    } else if (ndvi < AppConstants.healthyNdviMin) {
      return Colors.orange;
    } else if (ndvi < 0.6) {
      return Colors.yellow;
    } else {
      return Colors.green;
    }
  }

  IconData _getNdviIcon(double ndvi) {
    if (ndvi < AppConstants.stressNdviThreshold) {
      return Icons.warning;
    } else if (ndvi < AppConstants.healthyNdviMin) {
      return Icons.info;
    } else {
      return Icons.check_circle;
    }
  }
}

