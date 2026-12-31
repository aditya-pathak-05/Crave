import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../widgets/bottom_navigation.dart';
import '../widgets/desktop_nav_bar.dart';
import 'cart/cart_screen.dart';
import 'orders/orders_screen.dart';
import 'profile/profile_screen.dart';
import 'shop/shop_screen.dart';

class ShellScreen extends StatefulWidget {
  const ShellScreen({
    super.key,
    this.initialTab = shopTab,
    this.initialOutletId,
    this.initialCategory,
  });

  static const int shopTab = 0;
  static const int ordersTab = 1;
  static const int accountTab = 2;

  final int initialTab;
  final String? initialOutletId;
  final String? initialCategory;

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  late int _tab = widget.initialTab;

  void _selectTab(int tab) => setState(() => _tab = tab);

  Future<void> _openCart() async {
    final placed = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute<bool>(builder: (_) => const CartScreen()));
    if (placed == true && mounted) _selectTab(ShellScreen.ordersTab);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final isDesktop = MediaQuery.sizeOf(context).width >= 1024;

    return Scaffold(
      bottomNavigationBar: isDesktop
          ? null
          : CraveBottomNavigation(
              selectedIndex: _tab,
              onSelect: _selectTab,
              showOrdersDot: state.hasActiveOrder,
            ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            if (isDesktop)
              DesktopNavBar(
                selectedIndex: _tab,
                cartCount: state.cart.itemCount,
                onSelect: _selectTab,
                onLogoTap: () => Navigator.of(context).maybePop(),
                onCartTap: _openCart,
              ),
            Expanded(
              child: IndexedStack(
                index: _tab,
                children: <Widget>[
                  ShopScreen(
                    initialOutletId: widget.initialOutletId,
                    initialCategory: widget.initialCategory,
                    onViewCart: _openCart,
                    onOpenAccount: () => _selectTab(ShellScreen.accountTab),
                  ),
                  OrdersScreen(
                    onBrowseMenu: () => _selectTab(ShellScreen.shopTab),
                    onOpenCart: _openCart,
                  ),
                  ProfileScreen(
                    onBrowseMenu: () => _selectTab(ShellScreen.shopTab),
                    onOpenOrders: () => _selectTab(ShellScreen.ordersTab),
                    onOpenCart: _openCart,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
