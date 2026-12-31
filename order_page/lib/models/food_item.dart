import 'package:flutter/foundation.dart';

/// Dietary classification shown on a menu item.
///
/// Only show a marker when verified in catalogue data (`unknown` hides it).
enum DietaryType { veg, nonVeg, unknown }

/// Quick filter identifiers matching the Shop page filter chips.
enum QuickFilter {
  all('All'),
  grabAndGo('Grab & Go'),
  freshlyMade('Freshly Made'),
  bestsellers('Bestsellers'),
  underFifty('Under ₹50');

  const QuickFilter(this.label);
  final String label;
}

@immutable
class FoodItem {
  const FoodItem({
    required this.id,
    required this.outletId,
    required this.name,
    required this.description,
    required this.category,
    required this.priceInr,
    required this.portionSize,
    required this.imageAsset,
    required this.fallbackImageUrl,
    this.dietaryType = DietaryType.unknown,
    this.prepTimeMinutes,
    this.isAvailable = true,
    this.isBestseller = false,
    this.isLimitedStock = false,
    this.isGrabAndGo = false,
    this.isFreshlyMade = false,
    this.caloriesLabel,
  });

  final String id;
  final String outletId;
  final String name;
  final String description;
  final String category;
  final int priceInr;
  final String portionSize;
  final String imageAsset;
  final String fallbackImageUrl;
  final DietaryType dietaryType;
  final int? prepTimeMinutes;
  final bool isAvailable;
  final bool isBestseller;
  final bool isLimitedStock;
  final bool isGrabAndGo;
  final bool isFreshlyMade;
  final String? caloriesLabel;

  bool matchesFilter(QuickFilter filter) {
    switch (filter) {
      case QuickFilter.all:
        return true;
      case QuickFilter.grabAndGo:
        return isGrabAndGo;
      case QuickFilter.freshlyMade:
        return isFreshlyMade;
      case QuickFilter.bestsellers:
        return isBestseller;
      case QuickFilter.underFifty:
        return priceInr < 50;
    }
  }

  FoodItem copyWith({
    int? priceInr,
    int? prepTimeMinutes,
    bool? isAvailable,
    bool? isLimitedStock,
  }) {
    return FoodItem(
      id: id,
      outletId: outletId,
      name: name,
      description: description,
      category: category,
      priceInr: priceInr ?? this.priceInr,
      portionSize: portionSize,
      imageAsset: imageAsset,
      fallbackImageUrl: fallbackImageUrl,
      dietaryType: dietaryType,
      prepTimeMinutes: prepTimeMinutes ?? this.prepTimeMinutes,
      isAvailable: isAvailable ?? this.isAvailable,
      isBestseller: isBestseller,
      isLimitedStock: isLimitedStock ?? this.isLimitedStock,
      isGrabAndGo: isGrabAndGo,
      isFreshlyMade: isFreshlyMade,
      caloriesLabel: caloriesLabel,
    );
  }
}
