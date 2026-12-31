import 'package:flutter/material.dart';

import '../../data/mock_canteens.dart';
import '../../models/fulfillment_mode.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/crave_logo.dart';
import '../../widgets/food_card.dart';
import '../auth/auth_screen.dart';
import '../shell_screen.dart';
import '../shop/widgets/drop_spot_sheet.dart';
import 'widgets/how_it_works_section.dart';
import 'widgets/landing_hero_banner.dart';
import 'widgets/promo_banner_carousel.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  void _openShell(
    BuildContext context, {
    int tab = ShellScreen.shopTab,
    String? outletId,
    String? category,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ShellScreen(
          initialTab: tab,
          initialOutletId: outletId,
          initialCategory: category,
        ),
      ),
    );
  }

  Future<void> _openAuth(BuildContext context) async {
    final done = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute<bool>(builder: (_) => const AuthScreen()));
    if (done == true && context.mounted) _openShell(context);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final outlets = state.catalogue.getOutlets();
    final bestsellers = state.catalogue
        .getAllProducts()
        .where((item) => item.isBestseller && item.isAvailable)
        .take(4)
        .toList();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: ListView(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Row(
                    children: <Widget>[
                      const CraveLogo(),
                      const Spacer(),
                      if (state.student == null)
                        TextButton(
                          onPressed: () => _openAuth(context),
                          child: const Text('Sign up'),
                        )
                      else
                        TextButton(
                          onPressed: () =>
                              _openShell(context, tab: ShellScreen.accountTab),
                          child: Text(
                            'Hi, ${state.student!.name.split(' ').first}',
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: LandingHeroBanner(
                    fulfillmentMode: state.mode,
                    selectedDropSpot: state.dropSpot,
                    onOrderNowTap: () => _openShell(context),
                    onDropPointTap: () {
                      state.setMode(FulfillmentMode.drop);
                      DropSpotSheet.show(
                        context,
                        mode: FulfillmentMode.drop,
                        activeOutlet: outlets.first,
                        outlets: outlets,
                        selectedDropSpot: state.dropSpot,
                        onSelectDropSpot: state.setDropSpot,
                        onSelectOutlet: (_) {},
                      );
                    },
                  ),
                ),
                PromoBannerCarousel(
                  onFreeDropTap: () => _openShell(context),
                  onHotFoodTap: () => _openShell(
                    context,
                    outletId: MockCanteens.mainCanteenId,
                    category: 'Hot Food',
                  ),
                  onColdCoffeeTap: () => _openShell(
                    context,
                    outletId: MockCanteens.nescafeId,
                    category: 'Drinks',
                  ),
                ),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              'Popular Items',
                              style: AppTypography.heading(),
                            ),
                          ),
                          TextButton(
                            onPressed: () => _openShell(context),
                            child: const Text('See full menu'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final columns = constraints.maxWidth >= 680 ? 4 : 2;
                          final cardWidth =
                              (constraints.maxWidth - (columns - 1) * 14) /
                              columns;
                          return GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: bestsellers.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: columns,
                                  crossAxisSpacing: 14,
                                  mainAxisSpacing: 18,
                                  mainAxisExtent: cardWidth / 1.18 + 86,
                                ),
                            itemBuilder: (context, index) {
                              final item = bestsellers[index];
                              final quantity = state.cart.quantityFor(item.id);
                              return FoodCard(
                                item: item,
                                quantity: quantity,
                                outletOpen: true,
                                onTap: () => _openShell(
                                  context,
                                  outletId: item.outletId,
                                ),
                                onAdd: () => state.cart.addItem(item),
                                onIncrement: () => state.cart.updateQuantity(
                                  item.id,
                                  quantity + 1,
                                ),
                                onDecrement: () => state.cart.updateQuantity(
                                  item.id,
                                  quantity - 1,
                                ),
                              );
                            },
                          );
                        },
                      ),
                      const SizedBox(height: 28),
                      const HowItWorksSection(),
                      const SizedBox(height: 24),
                      LandingFooter(
                        onNavigateShop: () => _openShell(context),
                        onNavigateOrders: () =>
                            _openShell(context, tab: ShellScreen.ordersTab),
                        onNavigateProfile: () =>
                            _openShell(context, tab: ShellScreen.accountTab),
                      ),
                      const SizedBox(height: 28),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: state.cart.itemCount == 0
          ? null
          : ColoredBox(
              color: AppColors.canvas,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                  child: FilledButton(
                    onPressed: () => _openShell(context),
                    child: Text(
                      'Continue order · ${state.cart.itemCount} in cart · ₹${state.cart.subtotalInr}',
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
