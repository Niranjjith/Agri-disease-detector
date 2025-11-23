import 'package:flutter/material.dart';
import '../../diagnosis/models/disease_detection.dart';

class DetectionOverlay extends StatelessWidget {
  final DiseaseDetection detection;

  const DetectionOverlay({
    super.key,
    required this.detection,
  });

  @override
  Widget build(BuildContext context) {
    if (detection.boundingBoxes == null || detection.boundingBoxes!.isEmpty) {
      return const SizedBox.shrink();
    }

    return CustomPaint(
      painter: DetectionPainter(
        boundingBoxes: detection.boundingBoxes!,
        diseaseName: detection.diseaseName,
        confidence: detection.confidence,
      ),
      child: Container(),
    );
  }
}

class DetectionPainter extends CustomPainter {
  final List<BoundingBox> boundingBoxes;
  final String diseaseName;
  final double confidence;

  DetectionPainter({
    required this.boundingBoxes,
    required this.diseaseName,
    required this.confidence,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    for (final box in boundingBoxes) {
      final rect = Rect.fromLTWH(
        box.x * size.width,
        box.y * size.height,
        box.width * size.width,
        box.height * size.height,
      );

      canvas.drawRect(rect, paint);

      // Draw label
      final label = '${box.label} ${(box.confidence * 100).toStringAsFixed(0)}%';
      textPainter.text = TextSpan(
        text: label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.bold,
          backgroundColor: Colors.red,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(rect.left, rect.top - textPainter.height),
      );
    }
  }

  @override
  bool shouldRepaint(DetectionPainter oldDelegate) {
    return oldDelegate.boundingBoxes != boundingBoxes ||
        oldDelegate.diseaseName != diseaseName ||
        oldDelegate.confidence != confidence;
  }
}

