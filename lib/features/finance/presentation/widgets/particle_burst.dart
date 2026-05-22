import 'dart:math';
import 'package:flutter/material.dart';

class Particle {
  Offset position;
  Offset velocity;
  double life;
  Color color;
  double size;

  Particle(this.position, this.velocity, this.life, this.color, this.size);
}

class ParticleBurst extends StatefulWidget {
  final AnimationController controller;
  const ParticleBurst({super.key, required this.controller});

  @override
  State<ParticleBurst> createState() => _ParticleBurstState();
}

class _ParticleBurstState extends State<ParticleBurst> {
  final List<Particle> particles = [];
  final Random random = Random();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_generateParticles);
    _generateInitialBurst();
  }

  void _generateInitialBurst() {
    particles.clear();
    for (int i = 0; i < 80; i++) {
      final angle = random.nextDouble() * 2 * pi;
      final speed = 2 + random.nextDouble() * 5;
      particles.add(
        Particle(
          const Offset(0, 0),
          Offset(cos(angle) * speed, sin(angle) * speed - 2),
          0.6 + random.nextDouble() * 0.8,
          Colors.primaries[random.nextInt(Colors.primaries.length)],
          3 + random.nextDouble() * 4,
        ),
      );
    }
  }

  void _generateParticles() {
    setState(() {
      for (var p in particles) {
        p.position += p.velocity;
        p.velocity *= 0.96; // friction
        p.life -= 0.018;
        p.size *= 0.97;
      }
      particles.removeWhere((p) => p.life <= 0);
    });
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        size: Size.infinite,
        painter: ParticlePainter(particles: particles),
      ),
    );
  }

  @override
  void dispose() {
    widget.controller.removeListener(_generateParticles);
    super.dispose();
  }
}

class ParticlePainter extends CustomPainter {
  final List<Particle> particles;
  ParticlePainter({required this.particles});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.6);

    for (var particle in particles) {
      final paint = Paint()
        ..color = particle.color.withOpacity(particle.life)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(
        center + particle.position,
        particle.size,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}