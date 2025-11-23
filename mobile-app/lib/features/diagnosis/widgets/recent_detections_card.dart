import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../state/app_state.dart';
import '../models/disease_detection.dart';

class RecentDetectionsCard extends StatelessWidget {
  const RecentDetectionsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final detections = Provider.of<AppState>(context).detectionHistory;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Detections',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                if (detections.isNotEmpty)
                  TextButton(
                    onPressed: () {},
                    child: const Text('View All'),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (detections.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Icon(Icons.camera_alt_outlined, size: 48, color: Colors.grey),
                      const SizedBox(height: 8),
                      Text(
                        'No detections yet',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              )
            else
              ...detections.take(5).map((detection) => _buildDetectionItem(context, detection)),
          ],
        ),
      ),
    );
  }

  Widget _buildDetectionItem(BuildContext context, DiseaseDetection detection) {
    return ListTile(
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: _getDiseaseColor(detection.diseaseName).withOpacity(0.2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          _getDiseaseIcon(detection.diseaseName),
          color: _getDiseaseColor(detection.diseaseName),
        ),
      ),
      title: Text(detection.diseaseName),
      subtitle: Text(_formatTime(detection.timestamp)),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '${(detection.confidence * 100).toStringAsFixed(0)}%',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: _getDiseaseColor(detection.diseaseName),
                ),
          ),
        ],
      ),
      onTap: () {},
    );
  }

  Color _getDiseaseColor(String disease) {
    if (disease.toLowerCase().contains('healthy')) return Colors.green;
    if (disease.toLowerCase().contains('blight')) return Colors.red;
    return Colors.orange;
  }

  IconData _getDiseaseIcon(String disease) {
    if (disease.toLowerCase().contains('healthy')) return Icons.check_circle;
    return Icons.warning;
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

