import 'package:flutter/foundation.dart';

/// Sample availability state for a campus outlet.
///
/// NOTE: First draft uses local mock data. Do not present as live telemetry.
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
    required this.sampleHours,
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
  final String sampleHours;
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

  Canteen copyWith({
    OutletStatus? status,
    int? estimatedWaitMinutes,
    bool clearWaitMinutes = false,
  }) {
    return Canteen(
      id: id,
      name: name,
      shortTag: shortTag,
      tagline: tagline,
      description: description,
      locationNote: locationNote,
      imageAsset: imageAsset,
      fallbackImageUrl: fallbackImageUrl,
      status: status ?? this.status,
      sampleHours: sampleHours,
      availableCategories: availableCategories,
      estimatedWaitMinutes: clearWaitMinutes
          ? null
          : (estimatedWaitMinutes ?? this.estimatedWaitMinutes),
      signatureHighlight: signatureHighlight,
    );
  }
}
