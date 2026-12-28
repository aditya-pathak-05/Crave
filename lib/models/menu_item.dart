import 'package:flutter/material.dart';

/// Visual category strip items (All, Drinks, Snacks, Hot Food, Fruits).
enum ShelfCategory {
  all('All', Icons.shopping_bag_outlined, Icons.shopping_bag_rounded),
  drinks('Drinks', Icons.local_drink_outlined, Icons.local_drink_rounded),
  snacks('Snacks', Icons.cookie_outlined, Icons.cookie_rounded),
  hotFood('Hot Food', Icons.ramen_dining_outlined, Icons.ramen_dining_rounded),
  fruits('Fruits', Icons.eco_outlined, Icons.eco_rounded);

  const ShelfCategory(this.label, this.icon, this.activeIcon);
  final String label;
  final IconData icon;
  final IconData activeIcon;
}

/// Secondary fulfillment-kind filter (All vs Grab & Go vs Freshly Made).
enum ItemFilterCategory {
  all('All'),
  packaged('Grab & Go'),
  prepared('Freshly Made');

  const ItemFilterCategory(this.label);
  final String label;
}

/// Underlying fulfillment type of a catalog item.
enum ItemKind {
  packaged('Grab & Go (Packaged)'),
  prepared('Freshly Made (Prepared)');

  const ItemKind(this.groupTitle);
  final String groupTitle;
}

/// Real-time inventory status derived from item stock count.
enum StockStatus {
  inStock,
  lowStock,
  outOfStock,
}

/// Optional quick customization chip available on freshly made items.
class CustomizationOption {
  const CustomizationOption({
    required this.id,
    required this.label,
    this.extraPriceInRupees = 0,
  });

  final String id;
  final String label;
  final int extraPriceInRupees;

  String get displayLabel => extraPriceInRupees > 0
      ? '$label +₹$extraPriceInRupees'
      : label;
}

/// Represents an Amul or Safal menu/store item with real-time stock, prep, and imagery.
class MenuItem {
  const MenuItem({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.priceInRupees,
    required this.kind,
    required this.shelfCategory,
    required this.stockCount,
    required this.prepMinutes,
    required this.imageUrl,
    required this.icon,
    required this.accentColor,
    this.assetPath,
    this.isBestseller = false,
    this.customizations = const [],
    this.lowStockThreshold = 4,
  });

  final String id;
  final String name;
  final String subtitle;
  final int priceInRupees;
  final ItemKind kind;
  final ShelfCategory shelfCategory;
  final int stockCount;
  final int prepMinutes;
  final String imageUrl;
  final String? assetPath;
  final IconData icon;
  final Color accentColor;
  final bool isBestseller;
  final List<CustomizationOption> customizations;
  final int lowStockThreshold;

  bool get isAvailable => stockCount > 0;
  bool get isCustomizable => customizations.isNotEmpty;

  StockStatus get stockStatus {
    if (stockCount <= 0) return StockStatus.outOfStock;
    if (stockCount <= lowStockThreshold) return StockStatus.lowStock;
    return StockStatus.inStock;
  }

  String get stockLabel {
    switch (stockStatus) {
      case StockStatus.inStock:
        return 'In Stock';
      case StockStatus.lowStock:
        return 'Only $stockCount left';
      case StockStatus.outOfStock:
        return 'Out of Stock';
    }
  }

  String get prepBadgeLabel => '$prepMinutes min';

  MenuItem copyWith({int? stockCount}) {
    return MenuItem(
      id: id,
      name: name,
      subtitle: subtitle,
      priceInRupees: priceInRupees,
      kind: kind,
      shelfCategory: shelfCategory,
      stockCount: stockCount ?? this.stockCount,
      prepMinutes: prepMinutes,
      imageUrl: imageUrl,
      assetPath: assetPath,
      icon: icon,
      accentColor: accentColor,
      isBestseller: isBestseller,
      customizations: customizations,
      lowStockThreshold: lowStockThreshold,
    );
  }
}
