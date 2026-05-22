import 'package:flutter/material.dart';

class ArcMeter extends StatefulWidget {
  final double percentage; // 0.0 - 1.0
  const ArcMeter({super.key, required this.percentage});

  @override
  State<ArcMeter> createState() => _ArcMeterState();
}

class _ArcMeterState extends State<ArcMeter> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
    _animation = Tween<double>(begin: 0, end: widget.percentage).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _controller.forward();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return CustomPaint(
          size: const Size(200, 200),
          painter: ArcMeterPainter(progress: _animation.value),
        );
      },
    );
  }
}

class ArcMeterPainter extends CustomPainter {
  final double progress;
  ArcMeterPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 20;

    // Background
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -2.4, 4.8, false,
      Paint()..color = Colors.grey.withOpacity(0.15)..strokeWidth = 28..style = PaintingStyle.stroke..strokeCap = StrokeCap.round,
    );

    // Progress
    final paint = Paint()
      ..shader = const SweepGradient(
        colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
        startAngle: -2.4,
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..strokeWidth = 28
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -2.4,
      4.8 * progress,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}