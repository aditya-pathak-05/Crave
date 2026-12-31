import 'cart_item.dart';
import 'fulfillment_mode.dart';

enum OrderStage { confirmed, preparing, ready }

enum PaymentMethod {
  upi('UPI', 'Pay with any UPI app'),
  cash('Cash', 'Pay at the counter or on drop');

  const PaymentMethod(this.label, this.description);
  final String label;
  final String description;
}

class PlacedOrder {
  const PlacedOrder({
    required this.code,
    required this.items,
    required this.outletNames,
    required this.mode,
    required this.destination,
    required this.subtotal,
    required this.deliveryFee,
    required this.etaMinutes,
    required this.payment,
    required this.placedAt,
    this.stage = OrderStage.confirmed,
  });

  final String code;
  final List<CartItem> items;
  final String outletNames;
  final FulfillmentMode mode;
  final String destination;
  final int subtotal;
  final int deliveryFee;
  final int etaMinutes;
  final PaymentMethod payment;
  final DateTime placedAt;
  final OrderStage stage;

  int get total => subtotal + deliveryFee;

  int get itemCount => items.fold(0, (sum, line) => sum + line.quantity);

  String get summary =>
      items.map((line) => '${line.quantity} × ${line.item.name}').join(', ');

  String get destinationLabel => mode == FulfillmentMode.drop
      ? 'Drop at $destination'
      : 'Pickup at $destination';

  String get placedAtLabel {
    final hour = placedAt.hour % 12 == 0 ? 12 : placedAt.hour % 12;
    final minute = placedAt.minute.toString().padLeft(2, '0');
    final period = placedAt.hour < 12 ? 'AM' : 'PM';
    return '${placedAt.day}/${placedAt.month}/${placedAt.year}, $hour:$minute $period';
  }

  String labelFor(OrderStage value) => switch (value) {
    OrderStage.confirmed => 'Order confirmed',
    OrderStage.preparing => 'Being prepared',
    OrderStage.ready =>
      mode == FulfillmentMode.drop ? 'Out for drop' : 'Ready for pickup',
  };

  PlacedOrder copyWith({OrderStage? stage}) => PlacedOrder(
    code: code,
    items: items,
    outletNames: outletNames,
    mode: mode,
    destination: destination,
    subtotal: subtotal,
    deliveryFee: deliveryFee,
    etaMinutes: etaMinutes,
    payment: payment,
    placedAt: placedAt,
    stage: stage ?? this.stage,
  );
}
