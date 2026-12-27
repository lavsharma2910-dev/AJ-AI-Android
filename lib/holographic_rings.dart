import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Lightweight, decorative orbital rings for the abstract AJ AI Core.
class HolographicRings extends StatefulWidget {
  const HolographicRings({
    super.key,
    this.size = 155,
  });

  final double size;

  @override
  State<HolographicRings> createState() => _HolographicRingsState();
}

class _HolographicRingsState extends State<HolographicRings>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rotation = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 9),
  )..repeat();

  @override
  void dispose() {
    _rotation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox.square(
        dimension: widget.size,
        child: CustomPaint(
          painter: _OrbitalRingPainter(_rotation),
        ),
      ),
    );
  }
}

class _OrbitalRingPainter extends CustomPainter {
  _OrbitalRingPainter(this.rotation) : super(repaint: rotation);

  final Animation<double> rotation;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height);
    canvas.save();
    canvas.translate(center.dx, center.dy);

    _drawRing(
      canvas,
      radius: radius,
      angle: rotation.value * math.pi * 2,
      width: 2.0,
      opacity: 0.78,
    );
    _drawRing(
      canvas,
      radius: radius * 0.86,
      angle: -rotation.value * math.pi * 2 * 0.72 + 0.7,
      width: 1.25,
      opacity: 0.48,
    );

    canvas.restore();
  }

  void _drawRing(
    Canvas canvas, {
    required double radius,
    required double angle,
    required double width,
    required double opacity,
  }) {
    canvas.save();
    canvas.rotate(angle);
    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: radius * 0.94,
      height: radius * 0.30,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..shader = LinearGradient(
        colors: [
          const Color(0xFF42C8FF).withOpacity(opacity),
          const Color(0xFF7B72FF).withOpacity(opacity),
          const Color(0xFFE6F5FF).withOpacity(opacity * 0.7),
        ],
      ).createShader(rect);
    canvas.drawOval(rect, paint);

    final nodeAngle = angle * 1.8;
    final node = Offset(
      math.cos(nodeAngle) * rect.width / 2,
      math.sin(nodeAngle) * rect.height / 2,
    );
    canvas.drawCircle(
      node,
      width * 2.1,
      Paint()..color = const Color(0xFFB9F0FF).withOpacity(opacity),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _OrbitalRingPainter oldDelegate) =>
      oldDelegate.rotation != rotation;
}
