import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../models/canteen.dart';
import '../models/fulfillment_mode.dart';
import '../models/placed_order.dart';
import '../models/student.dart';
import '../repositories/catalogue_repository.dart';
import '../repositories/mock_catalogue_repository.dart';
import '../services/cart_service.dart';

class AppState extends ChangeNotifier {
  AppState({this.catalogue = const MockCatalogueRepository()}) {
    cart.addListener(notifyListeners);
  }

  static const int freeDropThreshold = 150;
  static const int dropFee = 20;

  final CatalogueRepository catalogue;
  final CartService cart = CartService();

  final List<PlacedOrder> _orders = <PlacedOrder>[];
  Student? _student;
  FulfillmentMode _mode = FulfillmentMode.drop;
  DropSpot _dropSpot = DropSpot.campusSpots.first;
  PaymentMethod _payment = PaymentMethod.upi;
  Timer? _orderTimer;
  int _nextOrderNumber = 101;

  Student? get student => _student;
  FulfillmentMode get mode => _mode;
  DropSpot get dropSpot => _dropSpot;
  PaymentMethod get payment => _payment;
  List<PlacedOrder> get orders => List<PlacedOrder>.unmodifiable(_orders);

  bool get hasActiveOrder =>
      _orders.any((order) => order.stage != OrderStage.ready);

  int get remainingForFreeDrop =>
      math.max(0, freeDropThreshold - cart.subtotalInr);

  int get deliveryFee =>
      _mode == FulfillmentMode.pickup ||
          cart.itemCount == 0 ||
          remainingForFreeDrop == 0
      ? 0
      : dropFee;

  int get total => cart.subtotalInr + deliveryFee;

  List<Canteen> get _cartOutlets => catalogue
      .getOutlets()
      .where((outlet) => cart.activeOutletIds.contains(outlet.id))
      .toList();

  String get cartOutletNames =>
      _cartOutlets.map((outlet) => outlet.name).join(' & ');

  int get etaMinutes => _cartOutlets.fold(0, (longest, outlet) {
    final (x, y) = DropSpot.outletCoords[outlet.id] ?? (0.46, 0.44);
    final travel = _mode == FulfillmentMode.drop
        ? _dropSpot.extraMinutesFrom(x, y)
        : 0;
    return math.max(longest, (outlet.estimatedWaitMinutes ?? 0) + travel);
  });

  void signIn(Student student, {DropSpot? dropSpot}) {
    _student = student;
    if (dropSpot != null) _dropSpot = dropSpot;
    notifyListeners();
  }

  void signOut() {
    _student = null;
    _orders.clear();
    _orderTimer?.cancel();
    _orderTimer = null;
    _mode = FulfillmentMode.drop;
    _dropSpot = DropSpot.campusSpots.first;
    _payment = PaymentMethod.upi;
    cart.clear();
  }

  void setMode(FulfillmentMode mode) {
    _mode = mode;
    notifyListeners();
  }

  void setDropSpot(DropSpot spot) {
    _dropSpot = spot;
    notifyListeners();
  }

  void setPayment(PaymentMethod payment) {
    _payment = payment;
    notifyListeners();
  }

  PlacedOrder placeOrder() {
    final order = PlacedOrder(
      code: 'CR-${_nextOrderNumber++}',
      items: cart.cartItems.toList(growable: false),
      outletNames: cartOutletNames,
      mode: _mode,
      destination: _mode == FulfillmentMode.drop
          ? _dropSpot.label
          : cartOutletNames,
      subtotal: cart.subtotalInr,
      deliveryFee: deliveryFee,
      etaMinutes: etaMinutes,
      payment: _payment,
      placedAt: DateTime.now(),
    );
    _orders.insert(0, order);
    cart.clear();
    _orderTimer ??= Timer.periodic(
      const Duration(seconds: 8),
      (_) => _advanceOrders(),
    );
    return order;
  }

  void reorder(PlacedOrder order) {
    for (final line in order.items) {
      cart.addItem(line.item, quantity: line.quantity);
    }
  }

  void _advanceOrders() {
    for (var i = 0; i < _orders.length; i++) {
      final stage = _orders[i].stage;
      if (stage == OrderStage.ready) continue;
      _orders[i] = _orders[i].copyWith(
        stage: OrderStage.values[stage.index + 1],
      );
    }
    if (!hasActiveOrder) {
      _orderTimer?.cancel();
      _orderTimer = null;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _orderTimer?.cancel();
    cart
      ..removeListener(notifyListeners)
      ..dispose();
    super.dispose();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
