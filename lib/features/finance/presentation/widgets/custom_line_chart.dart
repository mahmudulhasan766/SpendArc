// lib/features/finance/presentation/widgets/custom_line_chart.dart
import 'package:flutter/material.dart';
import 'package:spend_arc/features/finance/data/models/transaction.dart';

class CustomLineChart extends StatelessWidget {
  final List<Transaction> transactions;
  const CustomLineChart({super.key, required this.transactions});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
      ),
      child: CustomPaint(
        size: const Size(double.infinity, 200),
        painter: LineChartPainter(transactions: transactions),
      ),
    );
  }
}

class LineChartPainter extends CustomPainter {
  final List<Transaction> transactions;

  LineChartPainter({required this.transactions});

  @override
  void paint(Canvas canvas, Size size) {
    if (transactions.isEmpty) return;

    final sorted = transactions.where((t) => t.isExpense).toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    if (sorted.isEmpty) return;

    final points = <Offset>[];
    final maxAmount = sorted.map((t) => t.amount).reduce((a, b) => a > b ? a : b);
    final minAmount = 0.0;

    final widthStep = size.width / (sorted.length - 1);

    for (int i = 0; i < sorted.length; i++) {
      final x = i * widthStep;
      final normalized = (sorted[i].amount - minAmount) / (maxAmount - minAmount);
      final y = size.height - (normalized * size.height * 0.85);
      points.add(Offset(x, y));
    }

    // Draw gradient area
    final path = Path()..moveTo(0, size.height);
    for (var point in points) {
      path.lineTo(point.dx, point.dy);
    }
    path.lineTo(size.width, size.height);
    path.close();

    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.purple.withOpacity(0.4), Colors.transparent],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    // Draw smooth line
    final linePaint = Paint()
      ..color = const Color(0xFF8B5CF6)
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final pathLine = Path();
    for (int i = 0; i < points.length - 1; i++) {
      final p1 = points[i];
      final p2 = points[i + 1];
      pathLine.moveTo(p1.dx, p1.dy);
      pathLine.quadraticBezierTo(
        (p1.dx + p2.dx) / 2,
        p1.dy,
        p2.dx,
        p2.dy,
      );
    }
    canvas.drawPath(pathLine, linePaint);

    // Dots
    for (var point in points) {
      canvas.drawCircle(point, 4, Paint()..color = Colors.white);
      canvas.drawCircle(point, 2.5, Paint()..color = const Color(0xFF8B5CF6));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}