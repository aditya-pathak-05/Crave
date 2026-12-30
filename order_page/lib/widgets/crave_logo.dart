import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';

/// Custom editorial brand mark + wordmark for CRAVE.
class CraveLogo extends StatelessWidget {
  const CraveLogo({super.key, this.compact = false, this.showTagline = false});

  final bool compact;
  final bool showTagline;

  @override
  Widget build(BuildContext context) {
    final markSize = compact ? 28.0 : 32.0;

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
              style: GoogleFonts.playfairDisplay(
                fontSize: compact ? 18 : 21,
                fontWeight: FontWeight.w700,
                height: 1.0,
                letterSpacing: 1.6,
                color: AppColors.nearBlack,
              ),
            ),
            if (showTagline)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  'Good food. Great breaks.',
                  style: GoogleFonts.dmSans(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.2,
                    color: AppColors.earthBrown,
                  ),
                ),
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
      ..color = AppColors.burgundy
      ..style = PaintingStyle.fill;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(w * 0.3),
    );
    canvas.drawRRect(rrect, bgPaint);

    // Stylized editorial 'C' inspired by a warm serving bowl arc.
    final arcPaint = Paint()
      ..color = AppColors.warmWhite
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.095
      ..strokeCap = StrokeCap.round;

    final rect = Rect.fromCenter(
      center: Offset(w * 0.52, h * 0.52),
      width: w * 0.48,
      height: h * 0.48,
    );
    canvas.drawArc(rect, 0.62, 4.95, false, arcPaint);

    // Minimal warm taupe accent dot (like a subtle culinary spark / garnish).
    final dotPaint = Paint()
      ..color = AppColors.mutedTaupe
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.67, h * 0.52), w * 0.075, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
