import 'package:flutter/foundation.dart';

enum OutletStatus { open, closingSoon, closed }

@immutable
class Canteen {
  const Canteen({
    required this.id,
    required this.name,
    required this.shortTag,
    required this.tagline,
    required this.description,
    required this.locationNote,
    required this.imageAsset,
    required this.fallbackImageUrl,
    required this.status,
    required this.hours,
    required this.availableCategories,
    this.estimatedWaitMinutes,
    this.signatureHighlight,
  });

  final String id;
  final String name;
  final String shortTag;
  final String tagline;
  final String description;
  final String locationNote;
  final String imageAsset;
  final String fallbackImageUrl;
  final OutletStatus status;
  final String hours;
  final List<String> availableCategories;
  final int? estimatedWaitMinutes;
  final String? signatureHighlight;

  bool get isOpen => status != OutletStatus.closed;

  String get waitLabel {
    if (!isOpen) return 'Closed';
    if (estimatedWaitMinutes == null) return 'Check counter';
    return '~$estimatedWaitMinutes min';
  }

  String get statusLabel {
    switch (status) {
      case OutletStatus.open:
        return 'Open';
      case OutletStatus.closingSoon:
        return 'Closing soon';
      case OutletStatus.closed:
        return 'Closed';
    }
  }
}
