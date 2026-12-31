import 'package:campus_safal/main.dart';
import 'package:campus_safal/widgets/active_order_banner.dart';
import 'package:campus_safal/widgets/delivery_partner_card.dart';
import 'package:campus_safal/widgets/how_it_works_section.dart';
import 'package:campus_safal/widgets/landing_hero_banner.dart';
import 'package:campus_safal/widgets/playful_mascot_eyes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets(
      'Mobile (360x812): Landing sections, 3-offer carousel, 0-min prep, Delivery Bhaiya & Profile page render without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 812);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CampusSafalApp());
    await tester.pump();

    expect(find.text('Amul'), findsAtLeastNWidgets(1));
    expect(find.text('Drop at APJ'), findsOneWidget);
    expect(find.byType(LandingHeroBanner), findsOneWidget);
    expect(find.text('Order Now'), findsOneWidget);
    expect(find.text('FREE CAMPUS DROP'), findsOneWidget);
    expect(find.text('GRAB & GO SNACKS'), findsNothing);
    expect(find.text('Popular Items'), findsOneWidget);

    // Scroll down to verify How It Works + Footer on 360px mobile
    final mainScrollable = find.byWidgetPredicate(
      (widget) =>
          widget is Scrollable && widget.axisDirection == AxisDirection.down,
    ).first;
    await tester.scrollUntilVisible(
      find.byType(HowItWorksSection),
      220,
      scrollable: mainScrollable,
    );
    expect(find.text('How Campus Delivery Works'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byType(LandingFooter),
      220,
      scrollable: mainScrollable,
    );
    expect(find.text('Outlet Hours'), findsOneWidget);

    // Scroll back up to the top of Popular Items so Amul Kool Kesar is first
    await tester.scrollUntilVisible(
      find.text('Popular Items'),
      -260,
      scrollable: mainScrollable,
    );
    await tester.ensureVisible(find.text('Amul Kool Kesar'));
    await tester.pump();

    // Add packaged item (Amul Kool Kesar, ₹25)
    await tester.tap(find.text('+ ADD').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('1 item • ₹40'), findsOneWidget);
    expect(find.text('Add ₹125 more for FREE drop'), findsOneWidget);

    // Pick SAC from 13 Drop Points
    await tester.tap(find.text('Drop at APJ'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('SAC'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Drop at SAC'), findsOneWidget);

    // Open Cart and place packaged-only order
    await tester.tap(find.text('View Cart →'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    final sheetScrollable = find
        .descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('0 min (Instant)'),
      160,
      scrollable: sheetScrollable,
    );
    expect(find.text('0 min (Instant)'), findsOneWidget);
    expect(find.text('On the way to SAC • ~8 min'), findsAtLeastNWidgets(1));

    await tester.tap(find.text('Place Order • ₹40'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.text('#SF-42'), findsOneWidget);

    // Navigate to Orders tab and check Delivery Bhaiya card
    await tester.tap(find.text('Track Order'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('Your Orders'), findsOneWidget);
    expect(find.byType(DeliveryPartnerCard), findsOneWidget);
    expect(find.text('Ramesh Bhaiya'), findsOneWidget);

    // Test Quick-Chat auto-reply
    await tester.tap(find.byIcon(Icons.chat_bubble_outline_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('Message Ramesh Bhaiya • #SF-42'), findsOneWidget);
    await tester.tap(find.text('Standing at the Drop Point'));
    await tester.pump();
    expect(find.text('Ramesh Bhaiya is typing...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1300));
    expect(
      find.text('Ji, bas 2 min mein pahunch raha hoon 👍'),
      findsOneWidget,
    );

    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    // Test Interactive Call sheet & simulated live call timer
    await tester.tap(find.byIcon(Icons.call_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('Copy Number'), findsOneWidget);
    await tester.tap(find.text('Call Now'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('Calling Ramesh Bhaiya...'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1200));
    expect(find.text('00:01'), findsOneWidget);

    await tester.tap(find.text('End Call'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Navigate to Profile tab on mobile bottom nav
    await tester.tap(find.text('Profile'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('Guest Student'), findsOneWidget);
    expect(find.text('Saved Items'), findsOneWidget);
    expect(find.text('Order History'), findsOneWidget);

    final profileScrollable = find.descendant(
      of: find.byType(ListView),
      matching: find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      ),
    );
    await tester.scrollUntilVisible(
      find.text('Payment Preferences'),
      200,
      scrollable: profileScrollable.first,
    );
    expect(find.text('Payment Preferences'), findsOneWidget);

    // Switch to Shop tab and verify pinned ActiveOrderBanner
    await tester.tap(find.text('Shop'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byType(ActiveOrderBanner), findsOneWidget);
  });

  testWidgets(
      'Laptop (1280x800): Sticky left sidebar, right scrolling landing sections, and isolated Profile Page',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(
          size: Size(1280, 800),
          disableAnimations: true,
        ),
        child: CampusSafalApp(),
      ),
    );
    await tester.pump();

    // Fixed left column items & no mobile BottomNavigationBar-style bar items duplicate
    expect(find.text('NAVIGATION'), findsOneWidget);
    expect(find.text('CATEGORIES'), findsOneWidget);
    expect(find.byType(LandingHeroBanner), findsOneWidget);
    expect(find.text('Order Now'), findsOneWidget);

    // Tapping 'Order Now' brings items into view; then '+ ADD' updates sticky sidebar cart
    await tester.tap(find.text('Order Now'));
    await tester.pump();
    final addBtn = find.text('+ ADD').first;
    await tester.ensureVisible(addBtn);
    await tester.pump();
    await tester.tap(addBtn);
    await tester.pump();
    expect(find.text('1 items'), findsOneWidget);
    expect(find.text('View Cart →'), findsOneWidget);

    // Switch to Profile via left sidebar nav
    await tester.tap(find.text('Profile').first);
    await tester.pump();

    expect(find.text('Guest Student'), findsOneWidget);
    expect(find.text('Saved Items'), findsOneWidget);
    expect(find.text('Payment Preferences'), findsOneWidget);

    // Select Cash / QR payment preference
    final payOption = find.text('Cash / QR on Pickup or Drop');
    await tester.scrollUntilVisible(
      payOption,
      180,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
            ),
          )
          .last,
    );
    await tester.ensureVisible(payOption);
    await tester.pump();
    await tester.tap(payOption);
    await tester.pump();
    expect(find.text('Cash / QR on Pickup or Drop'), findsOneWidget);
  });

  testWidgets(
      'Mascot Auth screen adapts split-screen, switches emotions, and persists Sign Up/Login',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CampusSafalApp());
    await tester.pump();

    await tester.tap(find.byIcon(Icons.person_outline_rounded).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byType(PlayfulMascotEyes), findsOneWidget);
    expect(find.text('Move cursor or type to say hi'), findsOneWidget);

    // Switch to Sign Up tab
    await tester.tap(find.text('Sign Up'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    await tester.enterText(
      find.widgetWithText(TextFormField, 'e.g., Aarav Sharma'),
      'Priyanshu Tiwari',
    );
    await tester.enterText(
      find.widgetWithText(
        TextFormField,
        'firstname.lastname.xy12@nsut.ac.in',
      ),
      'priyanshu.tiwari.ug23@nsut.ac.in',
    );
    await tester.pump();

    // Valid NSUT email triggers Happy emotion
    expect(find.text('Looking great!'), findsOneWidget);

    // Focus password field -> Shy mode
    await tester.tap(
      find.widgetWithText(TextFormField, 'Minimum 6 characters'),
    );
    await tester.pump();
    expect(find.text('Not looking at your password'), findsOneWidget);

    // Enter strong password & toggle show password -> Peeking mode
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Minimum 6 characters'),
      'Campus@123',
    );
    await tester.pump();
    expect(find.text('Strong password'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();
    expect(find.text('Peeking just a little!'), findsOneWidget);

    final createAccountBtn = find.text('Create Account');
    await tester.ensureVisible(createAccountBtn);
    await tester.pump();
    await tester.tap(createAccountBtn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 260));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('PT'), findsAtLeastNWidgets(1));
  });
}
