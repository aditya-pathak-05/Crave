import 'package:crave_app/app.dart';
import 'package:crave_app/services/cart_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'CRAVE Shop switches outlets, toggles Drop/Pickup, and preserves cart',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final cart = CartService();
      bool cartCallbackInvoked = false;

      await tester.pumpWidget(
        CraveApp(
          cartController: cart,
          onViewCart: () => cartCallbackInvoked = true,
        ),
      );
      await tester.pumpAndSettle(const Duration(seconds: 1));

      // Verify natural template header & 3 campus outlets.
      expect(find.text('Drop at APJ'), findsOneWidget);
      expect(find.text('Nescafé'), findsOneWidget);
      expect(find.text('Safal'), findsOneWidget);
      expect(find.text('Main Canteen'), findsOneWidget);

      // Add first item (Cold Coffee ₹55) directly from above-the-fold grid.
      await tester.tap(find.text('+ ADD').first);
      await tester.pumpAndSettle();
      expect(cart.itemCount, 1);
      expect(find.textContaining('for FREE drop'), findsOneWidget);

      // Switch to Pickup mode — cart bar reflects pickup ETA.
      await tester.tap(find.text('Pickup'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Pickup at Nescafé'), findsOneWidget);

      // Switch outlet to Main Canteen — cart item MUST persist.
      await tester.tap(find.text('Main Canteen'));
      await tester.pumpAndSettle();
      expect(cart.itemCount, 1);
      expect(find.text('Maggi Noodles'), findsOneWidget);

      // Trigger View Cart integration callback.
      await tester.tap(find.text('View Cart'));
      await tester.pumpAndSettle();
      expect(cartCallbackInvoked, isTrue);
    },
  );

  testWidgets(
    'Cross-outlet search spans entire menu even with prior category/filter',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const CraveApp());
      await tester.pumpAndSettle(const Duration(seconds: 1));

      // Apply outlet-specific category + quick filter on Nescafé first.
      await tester.tap(find.text('Drinks'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Grab & Go'));
      await tester.pumpAndSettle();

      // Searching "paneer" must still find Paneer Roll (Hot Food, Main Canteen).
      await tester.enterText(find.byType(TextField), 'paneer');
      await tester.pumpAndSettle();

      expect(find.text('All 3 outlets'), findsOneWidget);
      expect(find.text('Showing 1 result across all 3 outlets'), findsOneWidget);
      expect(find.text('Paneer Roll'), findsOneWidget);
      expect(find.text('Main Canteen'), findsWidgets);
    },
  );

  testWidgets('NSUT Drop Spot picker lists map landmarks and updates header', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const CraveApp());
    await tester.pumpAndSettle(const Duration(seconds: 1));

    await tester.tap(find.text('Drop at APJ'));
    await tester.pumpAndSettle();

    expect(find.text('NSUT Drop Spots'), findsOneWidget);
    expect(find.text('Map'), findsOneWidget);

    await tester.tap(find.text('Map'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Search APJ, Moksha, Kaveri, Library...'),
      'Kaveri',
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kaveri Hostel'));
    await tester.pumpAndSettle();

    expect(find.text('Drop at Kaveri'), findsOneWidget);
  });

  for (final size in const <Size>[
    Size(360, 800),
    Size(390, 844),
    Size(768, 1024),
    Size(1024, 900),
    Size(1440, 960),
  ]) {
    testWidgets('No layout overflow at ${size.width.toInt()}px width', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const CraveApp());
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
    });
  }
}
