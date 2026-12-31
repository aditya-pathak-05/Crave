import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/food_item.dart';

class CartService extends ChangeNotifier {
  final Map<String, CartItem> _itemsById = <String, CartItem>{};

  UnmodifiableListView<CartItem> get cartItems =>
      UnmodifiableListView<CartItem>(_itemsById.values);

  int get itemCount =>
      _itemsById.values.fold<int>(0, (sum, entry) => sum + entry.quantity);

  int get subtotalInr =>
      _itemsById.values.fold<int>(0, (sum, entry) => sum + entry.lineTotalInr);

  Set<String> get activeOutletIds =>
      _itemsById.values.map((entry) => entry.item.outletId).toSet();

  int quantityFor(String productId) => _itemsById[productId]?.quantity ?? 0;

  void addItem(FoodItem item, {int quantity = 1}) {
    if (!item.isAvailable || quantity <= 0) return;
    _itemsById[item.id] = CartItem(
      item: item,
      quantity: quantityFor(item.id) + quantity,
    );
    notifyListeners();
  }

  void updateQuantity(String productId, int quantity) {
    final existing = _itemsById[productId];
    if (existing == null) return;

    if (quantity <= 0) {
      _itemsById.remove(productId);
    } else {
      _itemsById[productId] = existing.copyWith(quantity: quantity);
    }
    notifyListeners();
  }

  void clear() {
    _itemsById.clear();
    notifyListeners();
  }
}
