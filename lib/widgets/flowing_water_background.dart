import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Full-screen 60fps CustomPainter rendering 4 layered translucent water/wind
/// silk ribbons drifting smoothly over a crisp `#F8FAFC` canvas.
class FlowingWaterWindBackground extends StatefulWidget {
  const FlowingWaterWindBackground({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  State<FlowingWaterWindBackground> createState() =>
      _FlowingWaterWindBackgroundState();
}

class _FlowingWaterWindBackgroundState extends State<FlowingWaterWindBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF8FAFC),
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return CustomPaint(
                  painter: _WaterWindRibbonPainter(progress: _controller.value),
                  size: Size.infinite,
                );
              },
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

class _WaterWindRibbonPainter extends CustomPainter {
  const _WaterWindRibbonPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress * 2 * math.pi;

    // 4 translucent silk ribbons in ice-blue, aqua, pale cyan, and subtle mint
    _drawSilkRibbon(
      canvas: canvas,
      size: size,
      color: const Color(0xFFE0F2FE).withAlpha(215),
      strokeColor: const Color(0xFFBAE6FD).withAlpha(140),
      baseYFactor: 0.24,
      amplitude: size.height * 0.065,
      thickness: size.height * 0.22,
      phase: t,
      frequency: 1.3,
    );

    _drawSilkRibbon(
      canvas: canvas,
      size: size,
      color: const Color(0xFFBAE6FD).withAlpha(145),
      strokeColor: Colors.white.withAlpha(160),
      baseYFactor: 0.48,
      amplitude: size.height * 0.08,
      thickness: size.height * 0.19,
      phase: -t + 1.4,
      frequency: 1.6,
    );

    _drawSilkRibbon(
      canvas: canvas,
      size: size,
      color: const Color(0xFFCFFAFE).withAlpha(165),
      strokeColor: Colors.white.withAlpha(130),
      baseYFactor: 0.68,
      amplitude: size.height * 0.06,
      thickness: size.height * 0.17,
      phase: t * 1.0 + 2.8,
      frequency: 1.15,
    );

    _drawSilkRibbon(
      canvas: canvas,
      size: size,
      color: const Color(0xFFD1FAE5).withAlpha(135),
      strokeColor: const Color(0xFFA7F3D0).withAlpha(110),
      baseYFactor: 0.84,
      amplitude: size.height * 0.055,
      thickness: size.height * 0.16,
      phase: -t + 4.1,
      frequency: 1.4,
    );
  }

  void _drawSilkRibbon({
    required Canvas canvas,
    required Size size,
    required Color color,
    required Color strokeColor,
    required double baseYFactor,
    required double amplitude,
    required double thickness,
    required double phase,
    required double frequency,
  }) {
    final width = size.width;
    final baseY = size.height * baseYFactor;
    const steps = 18;

    final topPoints = <Offset>[];
    final bottomPoints = <Offset>[];

    for (var i = 0; i <= steps; i++) {
      final nx = i / steps;
      final x = nx * width;
      final wave1 = math.sin(nx * math.pi * 2 * frequency + phase) * amplitude;
      final wave2 =
          math.cos(nx * math.pi * 1.4 * frequency - phase * 0.5) *
              (amplitude * 0.4);
      final topY = baseY + wave1 + wave2;
      final ribbonSpread = thickness *
          (0.72 + 0.28 * math.sin(nx * math.pi * 1.8 - phase));
      topPoints.add(Offset(x, topY));
      bottomPoints.add(Offset(x, topY + ribbonSpread));
    }

    final path = Path()..moveTo(topPoints.first.dx, topPoints.first.dy);
    final crestPath = Path()..moveTo(topPoints.first.dx, topPoints.first.dy);

    for (var i = 0; i < topPoints.length - 1; i++) {
      final p0 = topPoints[i];
      final p1 = topPoints[i + 1];
      final mid = Offset((p0.dx + p1.dx) / 2, (p0.dy + p1.dy) / 2);
      path.quadraticBezierTo(p0.dx, p0.dy, mid.dx, mid.dy);
      crestPath.quadraticBezierTo(p0.dx, p0.dy, mid.dx, mid.dy);
    }
    path.lineTo(topPoints.last.dx, topPoints.last.dy);
    crestPath.lineTo(topPoints.last.dx, topPoints.last.dy);

    path.lineTo(bottomPoints.last.dx, bottomPoints.last.dy);
    for (var i = bottomPoints.length - 1; i > 0; i--) {
      final p0 = bottomPoints[i];
      final p1 = bottomPoints[i - 1];
      final mid = Offset((p0.dx + p1.dx) / 2, (p0.dy + p1.dy) / 2);
      path.quadraticBezierTo(p0.dx, p0.dy, mid.dx, mid.dy);
    }
    path.lineTo(bottomPoints.first.dx, bottomPoints.first.dy);
    path.close();

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    final strokePaint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawPath(crestPath, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _WaterWindRibbonPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
