import 'dart:math';

import 'package:material_ui/material_ui.dart';

class RadarChart extends StatelessWidget {
  final Map<String, int> stats;

  const RadarChart({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(200, 200),
      painter: RadarChartPainter(stats),
    );
  }
}

class RadarChartPainter extends CustomPainter {
  final Map<String, int> stats;
  final List<String> labels;
  final double maxStatValue = 20;

  RadarChartPainter(this.stats)
      : labels = stats.keys.toList(growable: false);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 * 0.8;
    final angle = 2 * pi / labels.length;

    final paintGrid = Paint()
      ..color = Colors.grey[300]!
      ..style = PaintingStyle.stroke;

    final paintPolygon = Paint()
      ..color = Colors.orange.withValues(alpha: 0.6)
      ..style = PaintingStyle.fill;

    final paintLines = Paint()
      ..color = Colors.grey[400]!
      ..style = PaintingStyle.stroke;

    // Draw spider web grid (5 layers)
    for (int i = 1; i <= 5; i++) {
      final r = radius * i / 5;
      final path = Path();
      for (int j = 0; j < labels.length; j++) {
        final x = center.dx + r * sin(angle * j);
        final y = center.dy - r * cos(angle * j);
        if (j == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();
      canvas.drawPath(path, paintGrid);
    }

    // Draw axis lines
    for (int i = 0; i < labels.length; i++) {
      final x = center.dx + radius * sin(angle * i);
      final y = center.dy - radius * cos(angle * i);
      canvas.drawLine(center, Offset(x, y), paintLines);
    }

    // Draw filled polygon for stats
    final path = Path();
    for (int i = 0; i < labels.length; i++) {
      final statValue = stats[labels[i]]!.toDouble();
      final r = radius * (statValue / maxStatValue);
      final x = center.dx + r * sin(angle * i);
      final y = center.dy - r * cos(angle * i);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    canvas.drawPath(path, paintPolygon);

    // Draw labels
    final textPainter = TextPainter(
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );

    for (int i = 0; i < labels.length; i++) {
      final x = center.dx + (radius + 15) * sin(angle * i);
      final y = center.dy - (radius + 15) * cos(angle * i);

      textPainter.text = TextSpan(
          text: labels[i], style: TextStyle(color: Colors.black, fontSize: 12));
      textPainter.layout();
      textPainter.paint(
          canvas, Offset(x - textPainter.width / 2, y - textPainter.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant RadarChartPainter oldDelegate) =>
      oldDelegate.stats != stats;
}
