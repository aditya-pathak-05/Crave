import 'package:flutter/foundation.dart';

/// Outlet-aware editorial promotional banner displayed in the Shop carousel.
///
/// Intentionally avoids unverified discounts or guaranteed offers.
@immutable
class PromoBanner {
  const PromoBanner({
    required this.id,
    required this.outletId,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.imageAsset,
    required this.fallbackImageUrl,
    this.targetCategory,
    this.useDarkSurface = false,
  });

  final String id;
  final String outletId;
  final String eyebrow;
  final String title;
  final String subtitle;
  final String ctaLabel;
  final String imageAsset;
  final String fallbackImageUrl;
  final String? targetCategory;
  final bool useDarkSurface;
}
