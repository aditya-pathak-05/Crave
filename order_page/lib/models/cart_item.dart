import 'package:flutter/foundation.dart';

import 'food_item.dart';

/// Shared line-item representation for the campus cart contract.
///
/// Consumed by the Shop page and ready to integrate directly with the
/// dedicated Cart page built by the other developer.
@immutable
class CartItem {
  const CartItem({required this.item, required this.quantity})
    : assert(quantity > 0, 'CartItem quantity must be greater than zero');

  final FoodItem item;
  final int quantity;

  int get lineTotalInr => item.priceInr * quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(item: item, quantity: quantity ?? this.quantity);
  }
}
