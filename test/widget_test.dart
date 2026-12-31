import 'package:crave_app/models/fulfillment_mode.dart';
import 'package:crave_app/models/placed_order.dart';
import 'package:crave_app/models/student.dart';
import 'package:crave_app/state/app_state.dart';
import 'package:crave_app/app.dart';
import 'package:crave_app/screens/cart/cart_screen.dart';
import 'package:crave_app/screens/landing/landing_screen.dart';
import 'package:crave_app/screens/shell_screen.dart';
import 'package:crave_app/widgets/outlet_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> startApp(
  WidgetTester tester, {
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const CraveApp());
  await settle(tester);
}

Future<void> tapOn(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await settle(tester);
  await tester.tap(finder);
  await settle(tester);
}

Future<void> openShop(WidgetTester tester) =>
    tapOn(tester, find.text('Order Now'));

void main() {
  test('signing out clears the previous session', () {
    final state = AppState();
    final item = state.catalogue.getAllProducts().firstWhere(
      (product) => product.isAvailable,
    );
    state.signIn(
      Student.fromEmail('test.student@nsut.ac.in'),
      dropSpot: DropSpot.campusSpots.last,
    );
    state.cart.addItem(item);
    state.placeOrder();
    state.cart.addItem(item);
    state.setMode(FulfillmentMode.pickup);
    state.setPayment(PaymentMethod.cash);

    state.signOut();

    expect(state.student, isNull);
    expect(state.orders, isEmpty);
    expect(state.cart.itemCount, 0);
    expect(state.mode, FulfillmentMode.drop);
    expect(state.dropSpot, DropSpot.campusSpots.first);
    expect(state.payment, PaymentMethod.upi);
    state.dispose();
  });

  testWidgets('shop keeps the cart when switching outlets', (tester) async {
    await startApp(tester);
    await openShop(tester);
    expect(find.text('Drop at APJ'), findsOneWidget);

    await tapOn(tester, find.text('+ ADD').first);
    expect(find.text('1 item  ·  ₹55'), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, 900));
    await settle(tester);
    await tester.dragUntilVisible(
      find.text('Main Canteen'),
      find.byType(OutletSelector),
      const Offset(-80, 0),
    );
    await tapOn(tester, find.text('Main Canteen'));
    expect(find.text('Maggi Noodles'), findsOneWidget);
    expect(find.text('1 item  ·  ₹55'), findsOneWidget);
  });

  testWidgets('search covers every outlet', (tester) async {
    await startApp(tester);
    await openShop(tester);
    await tester.enterText(find.byType(TextField), 'paneer');
    await settle(tester);
    expect(find.text('Paneer Roll'), findsOneWidget);
    expect(find.text('Showing 1 result across all 3 outlets'), findsOneWidget);
  });

  testWidgets('drop spot is shared between shop, cart and account', (
    tester,
  ) async {
    await startApp(tester);
    await openShop(tester);
    await tapOn(tester, find.text('Drop at APJ'));
    await tester.enterText(find.byType(TextField).last, 'Kaveri');
    await settle(tester);
    await tapOn(tester, find.text('Kaveri Hostel'));
    expect(find.text('Drop at Kaveri'), findsOneWidget);

    await tapOn(tester, find.text('+ ADD').first);
    await tapOn(tester, find.text('View Cart'));
    expect(find.text('Kaveri Hostel'), findsOneWidget);

    await tester.pageBack();
    await settle(tester);
    await tapOn(tester, find.text('Account'));
    expect(find.text('Kaveri Hostel'), findsOneWidget);
  });

  testWidgets('sign up, order and reorder', (tester) async {
    await startApp(tester);
    await openShop(tester);
    await tapOn(tester, find.text('+ ADD').first);
    await tapOn(tester, find.text('View Cart'));
    expect(find.text('₹20'), findsOneWidget);
    expect(find.text('₹75'), findsOneWidget);

    await tapOn(tester, find.textContaining('Place Order'));
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Asha Rao');
    await tester.enterText(fields.at(1), 'asha.rao.ug25@nsut.ac.in');
    await tester.enterText(fields.at(2), '9876543210');
    await tester.enterText(fields.at(3), 'secret1');
    await tester.enterText(fields.at(4), 'secret1');
    await tapOn(tester, find.text('Create Account'));
    await tester.pump(const Duration(seconds: 1));
    await settle(tester);

    expect(find.byType(CartScreen), findsNothing);
    expect(find.text('Your Orders'), findsOneWidget);
    expect(find.text('Order confirmed'), findsWidgets);

    await tester.pump(const Duration(seconds: 17));
    await settle(tester);
    expect(find.text('Past Orders'), findsOneWidget);

    await tapOn(tester, find.text('Account'));
    expect(find.text('Asha Rao'), findsOneWidget);

    await tapOn(tester, find.text('Orders').last);
    await tapOn(tester, find.text('Reorder').last);
    expect(find.byType(CartScreen), findsOneWidget);
    expect(find.text('Cold Coffee'), findsOneWidget);
  });

  testWidgets('sign up validates before continuing', (tester) async {
    await startApp(tester);
    await tapOn(tester, find.text('Sign up'));
    await tapOn(tester, find.text('Create Account'));
    expect(find.text('Enter your NSUT email'), findsOneWidget);
    await tapOn(tester, find.text('Continue as Guest'));
    expect(find.byType(ShellScreen), findsOneWidget);
  });

  testWidgets('pickup removes the drop fee and an emptied cart recovers', (
    tester,
  ) async {
    await startApp(tester);
    await openShop(tester);
    await tapOn(tester, find.text('+ ADD').first);
    await tapOn(tester, find.text('View Cart'));
    await tapOn(tester, find.text('Pickup').last);
    expect(find.text('FREE'), findsOneWidget);
    await tapOn(tester, find.byTooltip('Remove one Cold Coffee'));
    expect(find.text('Your cart is empty!'), findsOneWidget);
    await tapOn(tester, find.text('Explore Menu'));
    expect(find.byType(ShellScreen), findsOneWidget);
  });

  for (final size in const <Size>[
    Size(360, 740),
    Size(390, 844),
    Size(768, 1024),
    Size(1024, 900),
    Size(1440, 960),
  ]) {
    testWidgets('all pages fit at ${size.width.toInt()}px', (tester) async {
      await startApp(tester, size: size);
      expect(find.byType(LandingScreen), findsOneWidget);
      await tapOn(tester, find.text('Sign up'));
      expect(find.text('Create Crave Account'), findsOneWidget);
      await tester.pageBack();
      await settle(tester);
      await openShop(tester);
      await tapOn(tester, find.text('+ ADD').first);
      await tapOn(tester, find.text('Orders').first);
      await tapOn(tester, find.text('Account').first);
      await tapOn(tester, find.text('Shop').first);
      await tapOn(tester, find.text('View Cart'));
      expect(find.text('Bill Details'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
