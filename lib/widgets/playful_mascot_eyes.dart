import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

/// Live emotional states for the two playful Campus Safal eyeballs.
enum MascotEmotion {
  curious,
  focused,
  happy,
  shy,
  peeking,
  worried,
}

/// Two big playful cartoonish blue eyeballs with floating dark-navy eyebrows,
/// 2.8x tanh high-sensitivity cursor/touch physics, and 6 live emotions.
class PlayfulMascotEyes extends StatefulWidget {
  const PlayfulMascotEyes({
    super.key,
    required this.emotion,
    required this.pointerNormalized,
    this.typingShiftX = 0.0,
    this.shakeTrigger = 0,
    this.width = 280,
  });

  final MascotEmotion emotion;
  final Offset pointerNormalized;
  final double typingShiftX;
  final int shakeTrigger;
  final double width;

  @override
  State<PlayfulMascotEyes> createState() => _PlayfulMascotEyesState();
}

class _PlayfulMascotEyesState extends State<PlayfulMascotEyes>
    with TickerProviderStateMixin {
  late final AnimationController _springController;
  late final AnimationController _blinkController;
  late final AnimationController _shakeController;
  Timer? _blinkTimer;

  Offset _currentGaze = Offset.zero;
  double _leftClose = 0.0;
  double _rightClose = 0.0;
  double _happyAmount = 0.0;
  double _focusAmount = 0.0;
  double _worryAmount = 0.0;

  @override
  void initState() {
    super.initState();
    _springController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )
      ..addListener(_stepPhysics)
      ..repeat();

    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 190),
    );

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );

    _scheduleBlink();
  }

  @override
  void didUpdateWidget(covariant PlayfulMascotEyes oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shakeTrigger != oldWidget.shakeTrigger &&
        widget.shakeTrigger > 0) {
      _shakeController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    _springController.dispose();
    _blinkController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  void _scheduleBlink() {
    _blinkTimer?.cancel();
    _blinkTimer = Timer.periodic(
      const Duration(milliseconds: 3900),
      (_) {
        if (!mounted) return;
        if (widget.emotion == MascotEmotion.curious ||
            widget.emotion == MascotEmotion.focused ||
            widget.emotion == MascotEmotion.happy) {
          _blinkController.forward(from: 0).then((_) {
            if (mounted) _blinkController.reverse();
          });
        }
      },
    );
  }

  static double _tanh(double x) {
    final clamped = x.clamp(-6.0, 6.0);
    final e2x = math.exp(2.0 * clamped);
    return (e2x - 1.0) / (e2x + 1.0);
  }

  Offset _computeTargetGaze() {
    if (widget.emotion == MascotEmotion.shy) {
      return const Offset(0, 0.25);
    }
    if (widget.emotion == MascotEmotion.peeking) {
      return const Offset(0.76, 0.34);
    }
    // 2.8x amplified sensitivity multiplier with smooth non-linear tanh clamping
    const sensitivity = 2.8;
    final rawX =
        (widget.pointerNormalized.dx * sensitivity) + widget.typingShiftX;
    final rawY = widget.pointerNormalized.dy * sensitivity;
    return Offset(_tanh(rawX), _tanh(rawY));
  }

  void _stepPhysics() {
    if (!mounted) return;
    final targetGaze = _computeTargetGaze();

    final targetLeftClose = switch (widget.emotion) {
      MascotEmotion.shy => 1.0,
      MascotEmotion.peeking => 1.0,
      _ => 0.0,
    };
    final targetRightClose = switch (widget.emotion) {
      MascotEmotion.shy => 1.0,
      MascotEmotion.peeking => 0.0,
      _ => 0.0,
    };
    final targetHappy = widget.emotion == MascotEmotion.happy ? 1.0 : 0.0;
    final targetFocus = widget.emotion == MascotEmotion.focused ? 1.0 : 0.0;
    final targetWorry = widget.emotion == MascotEmotion.worried ? 1.0 : 0.0;

    setState(() {
      _currentGaze = Offset(
        lerpDouble(_currentGaze.dx, targetGaze.dx, 0.22)!,
        lerpDouble(_currentGaze.dy, targetGaze.dy, 0.22)!,
      );
      _leftClose = lerpDouble(_leftClose, targetLeftClose, 0.25)!;
      _rightClose = lerpDouble(_rightClose, targetRightClose, 0.25)!;
      _happyAmount = lerpDouble(_happyAmount, targetHappy, 0.18)!;
      _focusAmount = lerpDouble(_focusAmount, targetFocus, 0.18)!;
      _worryAmount = lerpDouble(_worryAmount, targetWorry, 0.20)!;
    });
  }

  @override
  Widget build(BuildContext context) {
    final totalHeight = widget.width * 0.56;
    final blinkVal = Curves.easeInOut.transform(_blinkController.value);
    final shakeWave = _shakeController.isAnimating
        ? math.sin(_shakeController.value * math.pi * 6) *
            (1.0 - _shakeController.value) *
            12.0
        : 0.0;

    return Transform.translate(
      offset: Offset(shakeWave, 0),
      child: SizedBox(
        width: widget.width,
        height: totalHeight,
        child: CustomPaint(
          painter: _CartoonEyeballsPainter(
            gaze: _currentGaze,
            leftClose: math.max(_leftClose, blinkVal),
            rightClose: math.max(_rightClose, blinkVal),
            happyAmount: _happyAmount,
            focusAmount: _focusAmount,
            worryAmount: _worryAmount,
            isPeeking: widget.emotion == MascotEmotion.peeking,
          ),
        ),
      ),
    );
  }
}

class _CartoonEyeballsPainter extends CustomPainter {
  const _CartoonEyeballsPainter({
    required this.gaze,
    required this.leftClose,
    required this.rightClose,
    required this.happyAmount,
    required this.focusAmount,
    required this.worryAmount,
    required this.isPeeking,
  });

  final Offset gaze;
  final double leftClose;
  final double rightClose;
  final double happyAmount;
  final double focusAmount;
  final double worryAmount;
  final bool isPeeking;

  @override
  void paint(Canvas canvas, Size size) {
    final eyeDiameter = size.width * 0.43;
    final eyeRadius = eyeDiameter * 0.5;
    final gap = size.width * 0.075;
    final centerY = size.height * 0.57;

    final leftEyeCenter = Offset(
      size.width * 0.5 - gap * 0.5 - eyeRadius,
      centerY,
    );
    final rightEyeCenter = Offset(
      size.width * 0.5 + gap * 0.5 + eyeRadius,
      centerY,
    );

    // Subtle eyeball parallax shift (4-6px range scaled by eye size)
    final parallaxShift = Offset(
      gaze.dx * (eyeRadius * 0.11),
      gaze.dy * (eyeRadius * 0.09),
    );

    _drawSingleEyeball(
      canvas: canvas,
      center: leftEyeCenter + parallaxShift,
      radius: eyeRadius,
      closeAmount: leftClose,
      isLeft: true,
    );

    _drawSingleEyeball(
      canvas: canvas,
      center: rightEyeCenter + parallaxShift,
      radius: eyeRadius,
      closeAmount: rightClose,
      isLeft: false,
    );

    _drawEyebrow(
      canvas: canvas,
      eyeCenter: leftEyeCenter + parallaxShift,
      eyeRadius: eyeRadius,
      isLeft: true,
      closeAmount: leftClose,
    );

    _drawEyebrow(
      canvas: canvas,
      eyeCenter: rightEyeCenter + parallaxShift,
      eyeRadius: eyeRadius,
      isLeft: false,
      closeAmount: rightClose,
    );
  }

  void _drawSingleEyeball({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required double closeAmount,
    required bool isLeft,
  }) {
    // Soft ambient shadow under eyeball
    final shadowPaint = Paint()
      ..color = const Color(0x1F0F172A)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawCircle(center.translate(0, radius * 0.14), radius * 0.96, shadowPaint);

    // Sclera white sphere with soft inner depth shading
    final scleraRect = Rect.fromCircle(center: center, radius: radius);
    final scleraPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.25, -0.3),
        radius: 1.05,
        colors: [
          Color(0xFFFFFFFF),
          Color(0xFFF8FAFC),
          Color(0xFFE2E8F0),
        ],
        stops: [0.0, 0.72, 1.0],
      ).createShader(scleraRect);
    canvas.drawCircle(center, radius, scleraPaint);

    // Clip interior of sclera for iris, pupil, happy cheeks & eyelids
    canvas.save();
    canvas.clipPath(Path()..addOval(scleraRect));

    if (closeAmount < 0.92) {
      final maxTravel = radius * 0.42;
      final irisCenter = center + Offset(gaze.dx * maxTravel, gaze.dy * maxTravel);
      final irisRadius = radius * 0.47;

      // Bright electric-blue cartoonish iris
      final irisRect = Rect.fromCircle(center: irisCenter, radius: irisRadius);
      final irisPaint = Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.2, -0.25),
          colors: [
            Color(0xFF60A5FA),
            Color(0xFF2563EB),
            Color(0xFF1D4ED8),
          ],
          stops: [0.0, 0.6, 1.0],
        ).createShader(irisRect);
      canvas.drawCircle(irisCenter, irisRadius, irisPaint);

      // Playful darker blue inner ring
      final irisRimPaint = Paint()
        ..color = const Color(0xFF1E40AF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * 0.04;
      canvas.drawCircle(irisCenter, irisRadius * 0.95, irisRimPaint);

      // Large dark navy pupil
      final pupilRadius = irisRadius * 0.56;
      final pupilPaint = Paint()..color = const Color(0xFF0F172A);
      canvas.drawCircle(irisCenter, pupilRadius, pupilPaint);

      // Glossy white catchlights
      final highlightPaint = Paint()..color = Colors.white;
      canvas.drawCircle(
        irisCenter + Offset(-irisRadius * 0.28, -irisRadius * 0.28),
        irisRadius * 0.20,
        highlightPaint,
      );
      canvas.drawCircle(
        irisCenter + Offset(irisRadius * 0.22, irisRadius * 0.24),
        irisRadius * 0.085,
        highlightPaint,
      );
    }

    // Happy / Impressed smiling lower eyelid crescent
    if (happyAmount > 0.05 && closeAmount < 0.5) {
      final lift = happyAmount * radius * 0.34;
      final cheekPath = Path()
        ..moveTo(center.dx - radius * 1.1, center.dy + radius)
        ..lineTo(center.dx - radius * 1.1, center.dy + radius * 0.55 - lift)
        ..quadraticBezierTo(
          center.dx,
          center.dy + radius * 0.15 - lift,
          center.dx + radius * 1.1,
          center.dy + radius * 0.55 - lift,
        )
        ..lineTo(center.dx + radius * 1.1, center.dy + radius)
        ..close();

      canvas.drawPath(
        cheekPath,
        Paint()..color = const Color(0xFFF1F5F9),
      );
      final smileStroke = Paint()
        ..color = const Color(0xFF0F172A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * 0.07
        ..strokeCap = StrokeCap.round;
      final smileArc = Path()
        ..moveTo(center.dx - radius * 0.72, center.dy + radius * 0.52 - lift)
        ..quadraticBezierTo(
          center.dx,
          center.dy + radius * 0.16 - lift,
          center.dx + radius * 0.72,
          center.dy + radius * 0.52 - lift,
        );
      canvas.drawPath(smileArc, smileStroke);
    }

    // Smooth upper eyelid closure (Blink, Shy, or Peeking left eye)
    if (closeAmount > 0.01) {
      final lidBottomY = lerpDouble(
        center.dy - radius * 1.05,
        center.dy + radius * 1.02,
        closeAmount,
      )!;
      final lidPaint = Paint()..color = const Color(0xFFE0F2FE);
      canvas.drawRect(
        Rect.fromLTRB(
          center.dx - radius - 2,
          center.dy - radius - 2,
          center.dx + radius + 2,
          lidBottomY,
        ),
        lidPaint,
      );

      // Cute curved closed-eyelash seam when nearly/fully shut
      if (closeAmount > 0.65) {
        final seamOpacity = ((closeAmount - 0.65) / 0.35).clamp(0.0, 1.0);
        final seamPaint = Paint()
          ..color = const Color(0xFF0F172A).withAlpha((seamOpacity * 255).round())
          ..style = PaintingStyle.stroke
          ..strokeWidth = radius * 0.085
          ..strokeCap = StrokeCap.round;
        final closedCurve = Path()
          ..moveTo(center.dx - radius * 0.58, center.dy + radius * 0.04)
          ..quadraticBezierTo(
            center.dx,
            center.dy + radius * 0.30,
            center.dx + radius * 0.58,
            center.dy + radius * 0.04,
          );
        canvas.drawPath(closedCurve, seamPaint);
      }
    }

    canvas.restore();

    // Clean cartoon outer border on sclera
    final borderPaint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.5, radius * 0.035);
    canvas.drawCircle(center, radius, borderPaint);
  }

  void _drawEyebrow({
    required Canvas canvas,
    required Offset eyeCenter,
    required double eyeRadius,
    required bool isLeft,
    required double closeAmount,
  }) {
    final browLift = (happyAmount * eyeRadius * 0.16) -
        (closeAmount * eyeRadius * 0.12) +
        (isPeeking && !isLeft ? eyeRadius * 0.18 : 0.0) -
        (gaze.dy * eyeRadius * 0.08);

    final browCenter = Offset(
      eyeCenter.dx + gaze.dx * (eyeRadius * 0.08),
      eyeCenter.dy - eyeRadius * 1.24 - browLift,
    );

    final halfW = eyeRadius * 0.56;
    // Inner-outer tilt offsets based on emotion
    final focusTilt = focusAmount * eyeRadius * 0.13; // inward down \ /
    final worryTilt = worryAmount * eyeRadius * 0.22; // inward up / \

    final innerDy = -worryTilt + focusTilt;
    final outerDy = worryTilt - focusTilt;

    final leftPt = isLeft
        ? Offset(browCenter.dx - halfW, browCenter.dy + outerDy)
        : Offset(browCenter.dx - halfW, browCenter.dy + innerDy);
    final rightPt = isLeft
        ? Offset(browCenter.dx + halfW, browCenter.dy + innerDy)
        : Offset(browCenter.dx + halfW, browCenter.dy + outerDy);

    final archHeight = eyeRadius * (0.18 + happyAmount * 0.12) -
        (closeAmount * eyeRadius * 0.10);
    final ctrlPt = Offset(
      browCenter.dx,
      (leftPt.dy + rightPt.dy) * 0.5 - archHeight,
    );

    final browPath = Path()
      ..moveTo(leftPt.dx, leftPt.dy)
      ..quadraticBezierTo(ctrlPt.dx, ctrlPt.dy, rightPt.dx, rightPt.dy);

    final browPaint = Paint()
      ..color = const Color(0xFF0F172A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(4.5, eyeRadius * 0.145)
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(browPath, browPaint);
  }

  @override
  bool shouldRepaint(covariant _CartoonEyeballsPainter oldDelegate) {
    return oldDelegate.gaze != gaze ||
        oldDelegate.leftClose != leftClose ||
        oldDelegate.rightClose != rightClose ||
        oldDelegate.happyAmount != happyAmount ||
        oldDelegate.focusAmount != focusAmount ||
        oldDelegate.worryAmount != worryAmount ||
        oldDelegate.isPeeking != isPeeking;
  }
}
