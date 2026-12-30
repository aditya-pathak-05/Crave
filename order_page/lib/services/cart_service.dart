import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/food_item.dart';

/// Integration contract shared between the Shop page and the Cart page.
///
/// IMPORTANT SCOPE NOTE:
/// Another developer owns the Cart screen. This interface exposes only the
/// state operations required by the Shop page so a shared provider/backend
/// implementation can be plugged in later without changing UI code.
abstract class CartController extends ChangeNotifier {
  UnmodifiableListView<CartItem> get cartItems;

  int get itemCount;

  int get subtotalInr;

  int quantityFor(String productId);

  void addItem(FoodItem item, {int quantity = 1});

  void removeItem(String productId);

  void updateQuantity(String productId, int quantity);

  Set<String> get activeOutletIds;
}

/// Default in-memory [CartController] for the first draft.
///
/// Intentionally preserves items across outlet switches so students never
/// lose selections silently when browsing another campus counter.
class CartService extends CartController {
  final Map<String, CartItem> _itemsById = <String, CartItem>{};

  @override
  UnmodifiableListView<CartItem> get cartItems =>
      UnmodifiableListView<CartItem>(_itemsById.values);

  @override
  int get itemCount =>
      _itemsById.values.fold<int>(0, (sum, entry) => sum + entry.quantity);

  @override
  int get subtotalInr =>
      _itemsById.values.fold<int>(0, (sum, entry) => sum + entry.lineTotalInr);

  @override
  Set<String> get activeOutletIds =>
      _itemsById.values.map((entry) => entry.item.outletId).toSet();

  @override
  int quantityFor(String productId) => _itemsById[productId]?.quantity ?? 0;

  @override
  void addItem(FoodItem item, {int quantity = 1}) {
    if (!item.isAvailable || quantity <= 0) return;

    final existing = _itemsById[item.id];
    if (existing != null) {
      _itemsById[item.id] = existing.copyWith(
        quantity: existing.quantity + quantity,
      );
    } else {
      _itemsById[item.id] = CartItem(item: item, quantity: quantity);
    }
    notifyListeners();
  }

  @override
  void removeItem(String productId) {
    if (_itemsById.remove(productId) != null) {
      notifyListeners();
    }
  }

  @override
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
}
