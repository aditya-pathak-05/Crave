import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class CraveLogo extends StatelessWidget {
  const CraveLogo({super.key});

  @override
  Widget build(BuildContext context) {
    const markSize = 32.0;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        SizedBox(
          width: markSize,
          height: markSize,
          child: CustomPaint(painter: _CraveMarkPainter()),
        ),
        const SizedBox(width: 9),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'CRAVE',
              style: AppTypography.heading(fontSize: 20, letterSpacing: 1.2),
            ),
          ],
        ),
      ],
    );
  }
}

class _CraveMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bgPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.fill;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(w * 0.3),
    );
    canvas.drawRRect(rrect, bgPaint);

    final arcPaint = Paint()
      ..color = AppColors.surfaceMuted
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.095
      ..strokeCap = StrokeCap.round;

    final rect = Rect.fromCenter(
      center: Offset(w * 0.52, h * 0.52),
      width: w * 0.48,
      height: h * 0.48,
    );
    canvas.drawArc(rect, 0.62, 4.95, false, arcPaint);

    final dotPaint = Paint()
      ..color = AppColors.textFaint
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.67, h * 0.52), w * 0.075, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
