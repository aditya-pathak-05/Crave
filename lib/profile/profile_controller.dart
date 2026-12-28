import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Supported campus payment preferences stored locally in the Profile module.
enum PaymentPreference {
  upi(
    'UPI (GPay / PhonePe)',
    'Fastest 1-tap checkout at Campus Safal',
  ),
  campusWallet(
    'Campus Wallet',
    'Sample balance: ₹240 (Demo)',
  ),
  payAtDelivery(
    'Cash / QR on Pickup or Drop',
    'Pay Ramesh Bhaiya or at the counter',
  );

  const PaymentPreference(this.title, this.subtitle);
  final String title;
  final String subtitle;
}

/// Clearly labeled sample order entry shown in Profile when no live orders exist yet.
class SampleOrderRecord {
  const SampleOrderRecord({
    required this.code,
    required this.summary,
    required this.dropLabel,
    required this.totalInRupees,
    required this.dateLabel,
  });

  final String code;
  final String summary;
  final String dropLabel;
  final int totalInRupees;
  final String dateLabel;
}

/// Local state controller for Profile-only preferences (hostel/room note,
/// saved favorite item IDs, payment preference, and notification toggles).
class ProfileController extends ChangeNotifier {
  static const String _prefsKey = 'campus_safal_profile_prefs_v1';

  /// Sample favorites used when no custom saved items have been persisted yet.
  static const List<String> sampleSavedItemIds = <String>[
    'pkg_amul_kool',
    'prep_cold_coffee',
    'prep_veg_sandwich',
  ];

  /// Sample order history shown when backend is not connected and session history is empty.
  static const List<SampleOrderRecord> sampleOrderHistory = <SampleOrderRecord>[
    SampleOrderRecord(
      code: 'SF-39',
      summary: 'Cold Coffee, Veg Grilled Sandwich',
      dropLabel: 'Drop at APJ',
      totalInRupees: 105,
      dateLabel: 'Sample • Yesterday',
    ),
    SampleOrderRecord(
      code: 'SF-34',
      summary: 'Amul Kool Kesar ×2, Maggi Noodles',
      dropLabel: 'Self-Pickup',
      totalInRupees: 64,
      dateLabel: 'Sample • 2 days ago',
    ),
  ];

  String _hostelAddress = 'BH-2 • Room 214 (Sample)';
  Set<String> _savedItemIds = Set<String>.from(sampleSavedItemIds);
  PaymentPreference _paymentPreference = PaymentPreference.upi;
  bool _orderAlertsEnabled = true;
  bool _offerAlertsEnabled = false;
  bool _loaded = false;

  String get hostelAddress => _hostelAddress;
  Set<String> get savedItemIds => Set<String>.unmodifiable(_savedItemIds);
  PaymentPreference get paymentPreference => _paymentPreference;
  bool get orderAlertsEnabled => _orderAlertsEnabled;
  bool get offerAlertsEnabled => _offerAlertsEnabled;
  bool get isLoaded => _loaded;

  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      if (raw == null || raw.isEmpty) return;

      final map = jsonDecode(raw);
      if (map is! Map<String, dynamic>) return;

      final savedHostel = map['hostelAddress'];
      if (savedHostel is String && savedHostel.trim().isNotEmpty) {
        _hostelAddress = savedHostel;
      }

      final savedIds = map['savedItemIds'];
      if (savedIds is List) {
        _savedItemIds = savedIds.whereType<String>().toSet();
      }

      final paymentName = map['paymentPreference'];
      if (paymentName is String) {
        for (final pref in PaymentPreference.values) {
          if (pref.name == paymentName) {
            _paymentPreference = pref;
            break;
          }
        }
      }

      final orderAlerts = map['orderAlertsEnabled'];
      if (orderAlerts is bool) _orderAlertsEnabled = orderAlerts;

      final offerAlerts = map['offerAlertsEnabled'];
      if (offerAlerts is bool) _offerAlertsEnabled = offerAlerts;

      notifyListeners();
    } catch (_) {
      // Ignore storage read errors in constrained/test environments.
    }
  }

  Future<void> setHostelAddress(String address) async {
    final trimmed = address.trim();
    if (trimmed.isEmpty) return;
    _hostelAddress = trimmed;
    notifyListeners();
    await _persist();
  }

  Future<void> toggleSavedItem(String itemId) async {
    if (_savedItemIds.contains(itemId)) {
      _savedItemIds.remove(itemId);
    } else {
      _savedItemIds.add(itemId);
    }
    notifyListeners();
    await _persist();
  }

  Future<void> setPaymentPreference(PaymentPreference preference) async {
    if (_paymentPreference == preference) return;
    _paymentPreference = preference;
    notifyListeners();
    await _persist();
  }

  Future<void> setOrderAlertsEnabled(bool value) async {
    _orderAlertsEnabled = value;
    notifyListeners();
    await _persist();
  }

  Future<void> setOfferAlertsEnabled(bool value) async {
    _offerAlertsEnabled = value;
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _prefsKey,
        jsonEncode(<String, dynamic>{
          'hostelAddress': _hostelAddress,
          'savedItemIds': _savedItemIds.toList(),
          'paymentPreference': _paymentPreference.name,
          'orderAlertsEnabled': _orderAlertsEnabled,
          'offerAlertsEnabled': _offerAlertsEnabled,
        }),
      );
    } catch (_) {}
  }
}
