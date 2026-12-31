import 'menu_item.dart';

/// Represents a line item in the cart, optionally carrying prepared customizations.
class CartItem {
  const CartItem({
    required this.lineKey,
    required this.item,
    required this.quantity,
    this.selectedCustomizations = const [],
  });

  final String lineKey;
  final MenuItem item;
  final int quantity;
  final List<CustomizationOption> selectedCustomizations;

  int get unitPrice =>
      item.priceInRupees +
      selectedCustomizations.fold<int>(
        0,
        (sum, opt) => sum + opt.extraPriceInRupees,
      );

  int get lineTotal => unitPrice * quantity;

  String get customizationsSummary =>
      selectedCustomizations.map((opt) => opt.displayLabel).join(' • ');
}

/// Order fulfillment method chosen by the student.
enum FulfillmentMode {
  pickup('Pickup', 'Self-Pickup'),
  delivery('Drop', 'Drop Point');

  const FulfillmentMode(this.shortLabel, this.fullLabel);
  final String shortLabel;
  final String fullLabel;
}

/// Exact 13 Campus Drop Points served by Campus Safal runners.
enum CampusDropSpot {
  mainGate('Main Gate'),
  northGate('North Gate'),
  hostelGate('Hostel Gate'),
  libraryGate('Library Gate'),
  sac('SAC'),
  gym('Gym'),
  sportsComplex('Sports Complex (Sitting Area)'),
  tnp('TnP'),
  fountain('Fountain'),
  block4('Block 4'),
  block5('Block 5'),
  block6('Block 6'),
  apj('APJ');

  const CampusDropSpot(this.label);
  final String label;
}

/// Real-time kitchen/counter progression stages for an active order.
enum OrderStage {
  confirmed,
  preparing,
  ready;

  String labelFor(
    FulfillmentMode mode, {
    required bool hasPreparedItems,
    CampusDropSpot? dropSpot,
  }) {
    if (!hasPreparedItems) {
      return switch (this) {
        OrderStage.confirmed => 'Order Confirmed',
        OrderStage.preparing => mode == FulfillmentMode.pickup
            ? 'Instant Pickup'
            : 'On the way to ${dropSpot?.label ?? 'Drop Point'} • ~8 min',
        OrderStage.ready => mode == FulfillmentMode.pickup
            ? 'Instant Pickup'
            : 'Delivered at ${dropSpot?.label ?? 'Drop Point'}',
      };
    }

    return switch (this) {
      OrderStage.confirmed => 'Order Confirmed',
      OrderStage.preparing => 'Preparing',
      OrderStage.ready => mode == FulfillmentMode.pickup
          ? 'Ready for Pickup'
          : 'Out for Delivery',
    };
  }
}

/// Visual password strength classification for Sign Up feedback.
enum PasswordStrength {
  empty,
  weak,
  fair,
  strong,
}

/// Shared validators for NSUT student authentication.
abstract final class AuthValidators {
  /// Matches NSUT college email format: firstname.lastname.xy12@nsut.ac.in
  static final RegExp nsutEmailRegex = RegExp(
    r'^[a-zA-Z]+\.[a-zA-Z]+\.[a-zA-Z]{2}\d{2}@nsut\.ac\.in$',
  );

  static bool isValidFullName(String value) => value.trim().length >= 2;

  static bool isValidNsutEmail(String value) =>
      nsutEmailRegex.hasMatch(value.trim());

  static bool isValidPassword(String value) => value.length >= 6;

  static PasswordStrength evaluatePasswordStrength(String value) {
    if (value.isEmpty) return PasswordStrength.empty;
    if (value.length < 6) return PasswordStrength.weak;
    final hasLetters = RegExp(r'[a-zA-Z]').hasMatch(value);
    final hasDigits = RegExp(r'\d').hasMatch(value);
    final hasSymbolOrUpper =
        RegExp(r'[A-Z!@#\$%^&*(),.?":{}|<>]').hasMatch(value);
    if (value.length >= 8 && hasLetters && hasDigits && hasSymbolOrUpper) {
      return PasswordStrength.strong;
    }
    if (hasLetters && hasDigits) return PasswordStrength.fair;
    return PasswordStrength.weak;
  }

  static String? validateFullName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter your full name';
    }
    if (trimmed.length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  static String? validateNsutEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter your NSUT email ID';
    }
    if (!nsutEmailRegex.hasMatch(trimmed)) {
      return 'Use format: firstname.lastname.xy12@nsut.ac.in';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Enter your password';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }
}

/// Lightweight signed-in student profile (or null when browsing as guest).
class StudentUser {
  const StudentUser({
    required this.name,
    required this.email,
  });

  final String name;
  final String email;

  String get firstName {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'Student';
    return parts.first;
  }

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'CS';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

/// Summary generated when a student places an order, including live token stage.
class PlacedOrderSummary {
  const PlacedOrderSummary({
    required this.orderCode,
    required this.fulfillmentMode,
    required this.itemCount,
    required this.itemSubtotal,
    required this.deliveryFee,
    required this.grandTotal,
    required this.etaMinutes,
    required this.hasPreparedItems,
    this.stage = OrderStage.confirmed,
    this.dropSpot,
    this.dropDetails,
  });

  final String orderCode;
  final FulfillmentMode fulfillmentMode;
  final int itemCount;
  final int itemSubtotal;
  final int deliveryFee;
  final int grandTotal;
  final int etaMinutes;
  final bool hasPreparedItems;
  final OrderStage stage;
  final CampusDropSpot? dropSpot;
  final String? dropDetails;

  String get etaHeadline {
    if (!hasPreparedItems) {
      return fulfillmentMode == FulfillmentMode.pickup
          ? 'Instant Pickup'
          : 'On the way to ${dropSpot?.label ?? 'Drop Point'} • ~8 min';
    }
    return fulfillmentMode == FulfillmentMode.pickup
        ? 'Ready for pickup in ~$etaMinutes min'
        : 'Drop at ${dropSpot?.label ?? 'Campus'} • ~$etaMinutes min';
  }

  List<(OrderStage, String)> get trackerSteps {
    final isDelivery = fulfillmentMode == FulfillmentMode.delivery;
    if (!hasPreparedItems) {
      if (!isDelivery) {
        return const [
          (OrderStage.confirmed, 'Order Confirmed'),
          (OrderStage.ready, 'Instant Pickup'),
        ];
      }
      return [
        const (OrderStage.confirmed, 'Order Confirmed'),
        (OrderStage.preparing, 'On the way to ${dropSpot?.label ?? 'Point'}'),
        (OrderStage.ready, 'Delivered'),
      ];
    }

    return [
      const (OrderStage.confirmed, 'Order Confirmed'),
      const (OrderStage.preparing, 'Preparing'),
      (
        OrderStage.ready,
        isDelivery ? 'Out for Delivery' : 'Ready for Pickup',
      ),
    ];
  }

  PlacedOrderSummary copyWith({OrderStage? stage}) {
    return PlacedOrderSummary(
      orderCode: orderCode,
      fulfillmentMode: fulfillmentMode,
      itemCount: itemCount,
      itemSubtotal: itemSubtotal,
      deliveryFee: deliveryFee,
      grandTotal: grandTotal,
      etaMinutes: etaMinutes,
      hasPreparedItems: hasPreparedItems,
      stage: stage ?? this.stage,
      dropSpot: dropSpot,
      dropDetails: dropDetails,
    );
  }
}
