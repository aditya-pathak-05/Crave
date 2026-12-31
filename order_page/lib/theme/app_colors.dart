import 'package:flutter/painting.dart';

/// Brand colour palette for CRAVE — grounded, natural, and restrained.
///
/// Core palette:
/// - Burgundy: #49111C (primary CTA, active underline, selected accent)
/// - Near Black: #0A0908 (primary text, promo & cart dark surfaces)
/// - Warm White: #F2F4F3 (search well, subtle tinted canvas & chips)
/// - Muted Taupe: #A9927D (warm accent, secondary promo tone)
/// - Deep Earth Brown: #5E503F (secondary copy, quiet icons & meta)
abstract final class AppColors {
  static const Color burgundy = Color(0xFF49111C);
  static const Color burgundyLight = Color(0xFF631928);
  static const Color burgundyTint = Color(0xFFF4ECED);

  static const Color nearBlack = Color(0xFF0A0908);
  static const Color darkSurface = Color(0xFF141112);

  /// Clean light surface so product photos sit effortlessly without heavy boxes.
  static const Color canvas = Color(0xFFFFFFFF);
  static const Color warmWhite = Color(0xFFF2F4F3);
  static const Color imageWell = Color(0xFFF5F4F2);
  static const Color chipSurface = Color(0xFFF2F4F3);

  static const Color mutedTaupe = Color(0xFFA9927D);
  static const Color hairline = Color(0xFFE7E2DC);
  static const Color taupeSoft = Color(0xFFEBE4DC);

  static const Color earthBrown = Color(0xFF5E503F);
  static const Color mutedText = Color(0xFF7B6F62);

  // Semantic indicators kept muted and authentic.
  static const Color vegGreen = Color(0xFF1F7A3E);
  static const Color nonVegRed = Color(0xFFA12622);
  static const Color openGreen = Color(0xFF237A4B);
  static const Color closedMuted = Color(0xFF7D2E35);
  static const Color closedMutedBg = Color(0xFFF6ECEC);
  static const Color warmTagBg = Color(0xFFFBF1DA);
  static const Color warmTagText = Color(0xFF6D4A0F);

  static const Color promoDarkStart = Color(0xFF161012);
  static const Color promoDarkEnd = Color(0xFF49111C);
  static const Color promoWarm = Color(0xFF9E7B5A);
}
