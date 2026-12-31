import 'package:flutter/foundation.dart';

import 'food_item.dart';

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
