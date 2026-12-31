import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/menu_item.dart';
import '../models/store_models.dart';
import 'mock_catalog.dart';

/// Central lightweight state controller for Campus Safal with persistent local Auth
/// and packaged-aware ETA/tracker calculation.
class StoreController extends ChangeNotifier {
  StoreController() : _catalog = List<MenuItem>.of(buildInitialCatalog());

  static const int freeDeliveryThreshold = 150;
  static const int flatDeliveryFee = 15;
  static const int dropPointPackagedEtaMinutes = 8;
  static const int dropPointTransitMinutes = 8;

  static const String _accountsPrefsKey = 'campus_safal_accounts_v1';
  static const String _activeEmailPrefsKey = 'campus_safal_active_email_v1';

  final List<MenuItem> _catalog;
  final Map<String, CartItem> _cartLines = <String, CartItem>{};
  final List<PlacedOrderSummary> _pastOrders = <PlacedOrderSummary>[];

  String _searchQuery = '';
  ShelfCategory _selectedShelfCategory = ShelfCategory.all;
  ItemFilterCategory _selectedCategory = ItemFilterCategory.all;
  FulfillmentMode _fulfillmentMode = FulfillmentMode.delivery;
  CampusDropSpot _selectedDropSpot = CampusDropSpot.apj;
  String _dropSpotDetails = '';
  StudentUser? _currentUser;
  PlacedOrderSummary? _activeOrder;
  Timer? _orderProgressTimer;
  int _orderSequence = 41;

  List<MenuItem> get catalog => List<MenuItem>.unmodifiable(_catalog);
  String get searchQuery => _searchQuery;
  ShelfCategory get selectedShelfCategory => _selectedShelfCategory;
  ItemFilterCategory get selectedCategory => _selectedCategory;
  FulfillmentMode get fulfillmentMode => _fulfillmentMode;
  CampusDropSpot get selectedDropSpot => _selectedDropSpot;
  String get dropSpotDetails => _dropSpotDetails;
  StudentUser? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  PlacedOrderSummary? get activeOrder => _activeOrder;
  List<PlacedOrderSummary> get pastOrders =>
      List<PlacedOrderSummary>.unmodifiable(_pastOrders);

  /// Restores any previously signed-in student session from [SharedPreferences].
  Future<void> restoreSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final activeEmail = prefs.getString(_activeEmailPrefsKey);
      if (activeEmail == null || activeEmail.isEmpty) return;

      final accounts = _readAccountsMap(prefs);
      final record = accounts[activeEmail.toLowerCase()];
      if (record is Map<String, dynamic>) {
        final name = record['name'] as String?;
        final email = record['email'] as String?;
        if (name != null && email != null) {
          _currentUser = StudentUser(name: name, email: email);
          notifyListeners();
        }
      }
    } catch (_) {
      // Ignore storage errors so storefront always remains usable.
    }
  }

  /// Registers a new student account locally and signs them in.
  Future<String?> registerAccount({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final trimmedName = name.trim();
    final prefs = await SharedPreferences.getInstance();
    final accounts = _readAccountsMap(prefs);

    if (accounts.containsKey(normalizedEmail)) {
      return 'An account with this NSUT email already exists';
    }

    accounts[normalizedEmail] = <String, dynamic>{
      'name': trimmedName,
      'email': normalizedEmail,
      'password': password,
    };

    await prefs.setString(_accountsPrefsKey, jsonEncode(accounts));
    await prefs.setString(_activeEmailPrefsKey, normalizedEmail);

    _currentUser = StudentUser(name: trimmedName, email: normalizedEmail);
    notifyListeners();
    return null;
  }

  /// Authenticates against persisted local accounts and restores the session.
  Future<String?> loginAccount({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final prefs = await SharedPreferences.getInstance();
    final accounts = _readAccountsMap(prefs);
    final record = accounts[normalizedEmail];

    if (record is! Map<String, dynamic> || record['password'] != password) {
      return 'Invalid NSUT email or password';
    }

    final storedName = (record['name'] as String?) ?? 'Student';
    await prefs.setString(_activeEmailPrefsKey, normalizedEmail);
    _currentUser = StudentUser(name: storedName, email: normalizedEmail);
    notifyListeners();
    return null;
  }

  Future<void> signOut() async {
    _currentUser = null;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_activeEmailPrefsKey);
    } catch (_) {}
  }

  Map<String, dynamic> _readAccountsMap(SharedPreferences prefs) {
    final raw = prefs.getString(_accountsPrefsKey);
    if (raw == null || raw.isEmpty) return <String, dynamic>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return Map<String, dynamic>.from(decoded);
      }
    } catch (_) {}
    return <String, dynamic>{};
  }

  /// Items matching search query, visual category strip, and Grab & Go / Freshly Made filter.
  List<MenuItem> get filteredItems {
    final normalizedQuery = _searchQuery.trim().toLowerCase();
    return _catalog.where((item) {
      if (_selectedShelfCategory != ShelfCategory.all &&
          item.shelfCategory != _selectedShelfCategory) {
        return false;
      }

      final matchesKind = switch (_selectedCategory) {
        ItemFilterCategory.all => true,
        ItemFilterCategory.packaged => item.kind == ItemKind.packaged,
        ItemFilterCategory.prepared => item.kind == ItemKind.prepared,
      };
      if (!matchesKind) return false;

      if (normalizedQuery.isEmpty) return true;
      return item.name.toLowerCase().contains(normalizedQuery) ||
          item.subtitle.toLowerCase().contains(normalizedQuery);
    }).toList();
  }

  /// Total quantity in cart across all customization variants for [itemId].
  int quantityFor(String itemId) {
    var sum = 0;
    for (final line in _cartLines.values) {
      if (line.item.id == itemId) {
        sum += line.quantity;
      }
    }
    return sum;
  }

  List<CartItem> get cartItems => List<CartItem>.unmodifiable(_cartLines.values);

  List<CartItem> get packagedCartItems => cartItems
      .where((entry) => entry.item.kind == ItemKind.packaged)
      .toList();

  List<CartItem> get preparedCartItems => cartItems
      .where((entry) => entry.item.kind == ItemKind.prepared)
      .toList();

  bool get hasPreparedItemsInCart =>
      _cartLines.values.any((line) => line.item.kind == ItemKind.prepared);

  int get totalItemCount =>
      _cartLines.values.fold<int>(0, (sum, line) => sum + line.quantity);

  bool get hasItemsInCart => totalItemCount > 0;

  int get itemSubtotal =>
      _cartLines.values.fold<int>(0, (sum, line) => sum + line.lineTotal);

  bool get isFreeDeliveryUnlocked => itemSubtotal >= freeDeliveryThreshold;

  int get amountNeededForFreeDelivery =>
      (freeDeliveryThreshold - itemSubtotal).clamp(0, freeDeliveryThreshold);

  double get freeDeliveryProgress =>
      (itemSubtotal / freeDeliveryThreshold).clamp(0.0, 1.0);

  int get deliveryFee {
    if (!hasItemsInCart) return 0;
    if (_fulfillmentMode == FulfillmentMode.pickup) return 0;
    return isFreeDeliveryUnlocked ? 0 : flatDeliveryFee;
  }

  int get grandTotal => itemSubtotal + deliveryFee;

  /// Preparation time is strictly 0 min when cart only contains Packaged items.
  int get estimatedPrepMinutes {
    if (!hasPreparedItemsInCart) return 0;
    var maxPrep = 0;
    for (final entry in _cartLines.values) {
      if (entry.item.kind == ItemKind.prepared &&
          entry.item.prepMinutes > maxPrep) {
        maxPrep = entry.item.prepMinutes;
      }
    }
    return maxPrep;
  }

  int get estimatedEtaMinutes {
    if (!hasItemsInCart) return 6;
    final prep = estimatedPrepMinutes;
    if (prep == 0) {
      return _fulfillmentMode == FulfillmentMode.pickup
          ? 0
          : dropPointPackagedEtaMinutes;
    }
    return _fulfillmentMode == FulfillmentMode.pickup
        ? prep
        : prep + dropPointTransitMinutes;
  }

  String get etaDisplayLabel {
    if (!hasPreparedItemsInCart) {
      return _fulfillmentMode == FulfillmentMode.pickup
          ? 'Instant Pickup'
          : 'On the way to ${_selectedDropSpot.label} • ~8 min';
    }
    final mins = estimatedEtaMinutes;
    return _fulfillmentMode == FulfillmentMode.pickup
        ? 'Ready in ~$mins min'
        : 'Drop at ${_selectedDropSpot.label} • ~$mins min';
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void setShelfCategory(ShelfCategory category) {
    if (_selectedShelfCategory == category) return;
    _selectedShelfCategory = category;
    notifyListeners();
  }

  void setCategory(ItemFilterCategory category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void setFulfillmentMode(FulfillmentMode mode) {
    if (_fulfillmentMode == mode) return;
    _fulfillmentMode = mode;
    notifyListeners();
  }

  void setDropSpot(CampusDropSpot spot) {
    if (_selectedDropSpot == spot) return;
    _selectedDropSpot = spot;
    notifyListeners();
  }

  void setDropSpotDetails(String details) {
    _dropSpotDetails = details;
  }

  static String buildLineKey(
    String itemId,
    List<CustomizationOption> customizations,
  ) {
    if (customizations.isEmpty) return itemId;
    final ids = customizations.map((c) => c.id).toList()..sort();
    return '$itemId|${ids.join(',')}';
  }

  bool addToCart(
    MenuItem item, {
    List<CustomizationOption> customizations = const [],
    int quantity = 1,
  }) {
    final latestItem = _findById(item.id) ?? item;
    final currentTotalForItem = quantityFor(latestItem.id);
    if (!latestItem.isAvailable ||
        currentTotalForItem + quantity > latestItem.stockCount) {
      return false;
    }

    final sortedOpts = List<CustomizationOption>.of(customizations)
      ..sort((a, b) => a.id.compareTo(b.id));
    final key = buildLineKey(latestItem.id, sortedOpts);
    final existing = _cartLines[key];
    if (existing != null) {
      _cartLines[key] = CartItem(
        lineKey: key,
        item: latestItem,
        quantity: existing.quantity + quantity,
        selectedCustomizations: existing.selectedCustomizations,
      );
    } else {
      _cartLines[key] = CartItem(
        lineKey: key,
        item: latestItem,
        quantity: quantity,
        selectedCustomizations: List<CustomizationOption>.unmodifiable(sortedOpts),
      );
    }
    notifyListeners();
    return true;
  }

  bool incrementItem(MenuItem item) {
    final latestItem = _findById(item.id) ?? item;
    CartItem? targetLine;
    for (final line in _cartLines.values) {
      if (line.item.id == latestItem.id) {
        targetLine = line;
      }
    }
    return addToCart(
      latestItem,
      customizations: targetLine?.selectedCustomizations ?? const [],
    );
  }

  void decrementItem(MenuItem item) {
    CartItem? targetLine;
    for (final line in _cartLines.values) {
      if (line.item.id == item.id) {
        targetLine = line;
      }
    }
    if (targetLine != null) {
      decrementLine(targetLine.lineKey);
    }
  }

  bool incrementLine(String lineKey) {
    final line = _cartLines[lineKey];
    if (line == null) return false;
    return addToCart(
      line.item,
      customizations: line.selectedCustomizations,
    );
  }

  void decrementLine(String lineKey) {
    final line = _cartLines[lineKey];
    if (line == null) return;
    if (line.quantity <= 1) {
      _cartLines.remove(lineKey);
    } else {
      _cartLines[lineKey] = CartItem(
        lineKey: line.lineKey,
        item: line.item,
        quantity: line.quantity - 1,
        selectedCustomizations: line.selectedCustomizations,
      );
    }
    notifyListeners();
  }

  /// Finalizes the order, generates a live token, updates stock, and clears the cart.
  PlacedOrderSummary placeOrder({String? customDropDetails}) {
    final trimmedDetails = (customDropDetails ?? _dropSpotDetails).trim();
    final hasPrepared = hasPreparedItemsInCart;
    final initialStage = !hasPrepared && _fulfillmentMode == FulfillmentMode.pickup
        ? OrderStage.ready
        : (!hasPrepared && _fulfillmentMode == FulfillmentMode.delivery
            ? OrderStage.preparing
            : OrderStage.confirmed);

    _orderSequence += 1;
    final summary = PlacedOrderSummary(
      orderCode: 'SF-$_orderSequence',
      fulfillmentMode: _fulfillmentMode,
      itemCount: totalItemCount,
      itemSubtotal: itemSubtotal,
      deliveryFee: deliveryFee,
      grandTotal: grandTotal,
      etaMinutes: estimatedEtaMinutes,
      hasPreparedItems: hasPrepared,
      stage: initialStage,
      dropSpot: _fulfillmentMode == FulfillmentMode.delivery
          ? _selectedDropSpot
          : null,
      dropDetails: _fulfillmentMode == FulfillmentMode.delivery &&
              trimmedDetails.isNotEmpty
          ? trimmedDetails
          : null,
    );

    for (var i = 0; i < _catalog.length; i++) {
      final item = _catalog[i];
      final orderedQty = quantityFor(item.id);
      if (orderedQty > 0) {
        final nextStock = (item.stockCount - orderedQty).clamp(0, 999);
        _catalog[i] = item.copyWith(stockCount: nextStock);
      }
    }

    if (_activeOrder != null) {
      _pastOrders.insert(0, _activeOrder!);
    }

    _cartLines.clear();
    _activeOrder = summary;
    if (summary.stage != OrderStage.ready) {
      _startSimulatedStaffUpdates();
    } else {
      _orderProgressTimer?.cancel();
    }
    notifyListeners();
    return summary;
  }

  /// Advances the active token stage across the live tracker.
  void advanceOrderStage() {
    final current = _activeOrder;
    if (current == null) return;

    final nextStage = switch (current.stage) {
      OrderStage.confirmed => OrderStage.preparing,
      OrderStage.preparing => OrderStage.ready,
      OrderStage.ready => OrderStage.ready,
    };

    if (nextStage == OrderStage.ready) {
      _orderProgressTimer?.cancel();
    }
    _activeOrder = current.copyWith(stage: nextStage);
    notifyListeners();
  }

  void archiveActiveOrder() {
    if (_activeOrder == null) return;
    _orderProgressTimer?.cancel();
    _pastOrders.insert(0, _activeOrder!);
    _activeOrder = null;
    notifyListeners();
  }

  void _startSimulatedStaffUpdates() {
    _orderProgressTimer?.cancel();
    _orderProgressTimer = Timer.periodic(
      const Duration(seconds: 6),
      (timer) {
        final current = _activeOrder;
        if (current == null || current.stage == OrderStage.ready) {
          timer.cancel();
          return;
        }
        advanceOrderStage();
      },
    );
  }

  MenuItem? _findById(String id) {
    for (final item in _catalog) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  void dispose() {
    _orderProgressTimer?.cancel();
    super.dispose();
  }
}

/// InheritedNotifier scope providing [StoreController] without external packages.
class StoreScope extends InheritedNotifier<StoreController> {
  const StoreScope({
    super.key,
    required StoreController controller,
    required super.child,
  }) : super(notifier: controller);

  static StoreController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<StoreScope>();
    assert(scope != null, 'No StoreScope found in context.');
    return scope!.notifier!;
  }

  /// Reads the controller without subscribing the caller to rebuilds.
  static StoreController read(BuildContext context) {
    final element =
        context.getElementForInheritedWidgetOfExactType<StoreScope>();
    final widget = element?.widget as StoreScope?;
    assert(widget != null, 'No StoreScope found in context.');
    return widget!.notifier!;
  }
}
