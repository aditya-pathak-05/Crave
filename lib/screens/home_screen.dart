import 'package:flutter/material.dart';

import '../data/store_controller.dart';
import '../models/menu_item.dart';
import '../models/store_models.dart';
import '../profile/profile_page.dart';
import '../theme/app_theme.dart';
import '../widgets/active_order_banner.dart';
import '../widgets/category_filter_bar.dart';
import '../widgets/checkout_bottom_sheet.dart';
import '../widgets/customize_item_bottom_sheet.dart';
import '../widgets/delivery_partner_card.dart';
import '../widgets/floating_cart_bar.dart';
import '../widgets/fulfillment_toggle.dart';
import '../widgets/how_it_works_section.dart';
import '../widgets/landing_hero_banner.dart';
import '../widgets/menu_item_card.dart';
import '../widgets/order_confirmation_dialog.dart';
import '../widgets/promo_banner_carousel.dart';
import '../widgets/store_header.dart';
import 'login_screen.dart';

/// Responsive Campus Safal storefront with sticky desktop sidebar, mobile
/// bottom navigation (`Shop`, `Orders`, `Profile`), landing hero & offers,
/// borderless product grid, delivery explainer, and footer.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const double _desktopBreakpoint = 900;

  late final TextEditingController _searchController;
  late final ScrollController _shopScrollController;
  final GlobalKey _menuSectionKey = GlobalKey();
  int _selectedNavIndex = 0;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _shopScrollController = ScrollController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _shopScrollController.dispose();
    super.dispose();
  }

  void _openLoginScreen({bool isSignUp = false}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LoginScreen(initialIsSignUp: isSignUp),
      ),
    );
  }

  void _handleIncrement(StoreController controller, MenuItem item) {
    final added = controller.incrementItem(item);
    if (!added) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Only ${item.stockCount} available right now'),
          ),
        );
    }
  }

  Future<void> _openCustomizeSheet(MenuItem item) async {
    await CustomizeItemBottomSheet.show(context, item);
  }

  Future<void> _openCheckoutSheet() async {
    final summary = await CheckoutBottomSheet.show(context);
    if (summary != null && mounted) {
      final goToOrders = await OrderConfirmationDialog.show(context, summary);
      if (goToOrders == true && mounted) {
        setState(() => _selectedNavIndex = 1);
      }
    }
  }

  void _applyQuickSearch(StoreController controller, String query) {
    _searchController.text = query;
    controller.setShelfCategory(ShelfCategory.all);
    controller.setCategory(ItemFilterCategory.all);
    controller.setSearchQuery(query);
    _scrollToMenu();
  }

  void _scrollToMenu() {
    if (_selectedNavIndex != 0) {
      setState(() => _selectedNavIndex = 0);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final menuContext = _menuSectionKey.currentContext;
      if (menuContext == null) {
        return;
      }
      final reduceMotion = MediaQuery.disableAnimationsOf(context);
      Scrollable.ensureVisible(
        menuContext,
        duration:
            reduceMotion ? Duration.zero : const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    });
  }

  void _scrollToTop() {
    if (_selectedNavIndex != 0) {
      setState(() => _selectedNavIndex = 0);
    }
    if (!_shopScrollController.hasClients) {
      return;
    }
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      _shopScrollController.jumpTo(0);
    } else {
      _shopScrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = StoreScope.of(context);
    final hasCart = controller.hasItemsInCart;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return LayoutBuilder(
      builder: (context, viewportConstraints) {
        final isDesktop = viewportConstraints.maxWidth >= _desktopBreakpoint;
        final showFloatingDock = !isDesktop && hasCart && _selectedNavIndex == 0;

        final mainStack = Stack(
          children: [
            IndexedStack(
              index: _selectedNavIndex,
              children: [
                _buildShopTab(controller, isDesktop: isDesktop),
                _OrdersTab(
                  controller: controller,
                  onBrowseMenu: () => setState(() => _selectedNavIndex = 0),
                ),
                ProfilePage(
                  onSignIn: () => _openLoginScreen(),
                  onSignUp: () => _openLoginScreen(isSignUp: true),
                  onViewOrdersTab: () => setState(() => _selectedNavIndex = 1),
                ),
              ],
            ),
            if (!isDesktop)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: IgnorePointer(
                  ignoring: !showFloatingDock,
                  child: AnimatedSlide(
                    duration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 210),
                    curve: Curves.easeOutCubic,
                    offset:
                        showFloatingDock ? Offset.zero : const Offset(0, 1.2),
                    child: AnimatedOpacity(
                      duration: reduceMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 170),
                      opacity: showFloatingDock ? 1.0 : 0.0,
                      child: FloatingCartBar(
                        itemCount: controller.totalItemCount,
                        itemSubtotal: controller.itemSubtotal,
                        grandTotal: controller.grandTotal,
                        amountNeededForFreeDelivery:
                            controller.amountNeededForFreeDelivery,
                        freeDeliveryProgress: controller.freeDeliveryProgress,
                        isFreeDeliveryUnlocked:
                            controller.isFreeDeliveryUnlocked,
                        fulfillmentMode: controller.fulfillmentMode,
                        onTap: _openCheckoutSheet,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );

        return Scaffold(
          backgroundColor: AppColors.canvas,
          body: SafeArea(
            bottom: false,
            child: isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _DesktopSidebar(
                        controller: controller,
                        selectedNavIndex: _selectedNavIndex,
                        onSelectNav: (index) =>
                            setState(() => _selectedNavIndex = index),
                        onSelectCategory: (category) {
                          controller.setShelfCategory(category);
                          _scrollToMenu();
                        },
                        onViewCart: _openCheckoutSheet,
                        onSignIn: () => _openLoginScreen(),
                      ),
                      Expanded(child: mainStack),
                    ],
                  )
                : mainStack,
          ),
          bottomNavigationBar: isDesktop
              ? null
              : _BottomNavBar(
                  selectedIndex: _selectedNavIndex,
                  hasActiveOrder: controller.activeOrder != null,
                  onTap: (index) => setState(() => _selectedNavIndex = index),
                ),
        );
      },
    );
  }

  Widget _buildShopTab(StoreController controller, {required bool isDesktop}) {
    final items = controller.filteredItems;
    final hasCart = controller.hasItemsInCart;
    final activeOrder = controller.activeOrder;
    final isDelivery = controller.fulfillmentMode == FulfillmentMode.delivery;
    final bottomListPadding = isDesktop
        ? 32.0
        : hasCart
            ? (isDelivery ? 132.0 : 96.0)
            : 28.0;

    return Column(
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                isDesktop ? 14 : 10,
                16,
                10,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!isDesktop) ...[
                    StoreHeader(
                      currentUser: controller.currentUser,
                      selectedMode: controller.fulfillmentMode,
                      selectedDropSpot: controller.selectedDropSpot,
                      onModeChanged: controller.setFulfillmentMode,
                      onDropSpotSelected: controller.setDropSpot,
                      onAvatarTap: () {
                        if (controller.isLoggedIn) {
                          setState(() => _selectedNavIndex = 2);
                        } else {
                          _openLoginScreen();
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                  ],
                  _BorderlessSearchField(
                    controller: _searchController,
                    query: controller.searchQuery,
                    onChanged: controller.setSearchQuery,
                    onClear: () {
                      _searchController.clear();
                      controller.setSearchQuery('');
                    },
                  ),
                ],
              ),
            ),
          ),
        ),

        if (activeOrder != null)
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: ActiveOrderBanner(
                  order: activeOrder,
                  onTap: () => OrderTrackerSheet.show(context),
                ),
              ),
            ),
          ),

        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final crossAxisCount = width >= 900
                      ? 4
                      : width >= 600
                          ? 3
                          : 2;
                  final textScale = MediaQuery.textScalerOf(context)
                      .scale(1.0)
                      .clamp(1.0, 1.35);

                  return CustomScrollView(
                    controller: _shopScrollController,
                    slivers: [
                      SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 2, 16, 14),
                              child: _FadeInSection(
                                child: LandingHeroBanner(
                                  fulfillmentMode: controller.fulfillmentMode,
                                  selectedDropSpot: controller.selectedDropSpot,
                                  onOrderNowTap: _scrollToMenu,
                                  onDropPointTap: () {
                                    controller.setFulfillmentMode(
                                      FulfillmentMode.delivery,
                                    );
                                    DropPointPickerSheet.show(
                                      context,
                                      selected: controller.selectedDropSpot,
                                      onSelected: controller.setDropSpot,
                                    );
                                  },
                                ),
                              ),
                            ),
                            PromoBannerCarousel(
                              onFreeDropTap: () {
                                controller.setFulfillmentMode(
                                  FulfillmentMode.delivery,
                                );
                                DropPointPickerSheet.show(
                                  context,
                                  selected: controller.selectedDropSpot,
                                  onSelected: controller.setDropSpot,
                                );
                              },
                              onWinterComboTap: () =>
                                  _applyQuickSearch(controller, 'Masala Chai'),
                              onTrendingTap: () {
                                _searchController.clear();
                                controller.setSearchQuery('');
                                controller.setShelfCategory(ShelfCategory.all);
                                controller
                                    .setCategory(ItemFilterCategory.prepared);
                                _scrollToMenu();
                              },
                            ),
                            const SizedBox(height: 16),
                            Padding(
                              key: _menuSectionKey,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Popular Items',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.heading(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${items.length} avail.',
                                    style: AppTypography.body(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            CategoryFilterBar(
                              selectedShelfCategory:
                                  controller.selectedShelfCategory,
                              selectedKindFilter: controller.selectedCategory,
                              onShelfCategorySelected:
                                  controller.setShelfCategory,
                              onKindFilterSelected: controller.setCategory,
                            ),
                            const SizedBox(height: 12),
                          ],
                        ),
                      ),
                      if (items.isEmpty)
                        SliverToBoxAdapter(
                          child: _EmptySearchState(
                            onReset: () {
                              _searchController.clear();
                              controller.setSearchQuery('');
                              controller.setShelfCategory(ShelfCategory.all);
                              controller.setCategory(ItemFilterCategory.all);
                            },
                          ),
                        )
                      else
                        SliverPadding(
                          key: ValueKey<String>(
                            '${controller.selectedShelfCategory.name}_${controller.selectedCategory.name}',
                          ),
                          padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                          sliver: SliverGrid(
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              crossAxisSpacing: 14,
                              mainAxisSpacing: 18,
                              mainAxisExtent: 208 * textScale,
                            ),
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final item = items[index];
                                return MenuItemCard(
                                  key: ValueKey<String>(
                                    '${controller.selectedShelfCategory.name}_${controller.selectedCategory.name}_${item.id}',
                                  ),
                                  item: item,
                                  quantity: controller.quantityFor(item.id),
                                  animationIndex: index,
                                  onTapCard: item.isCustomizable
                                      ? () => _openCustomizeSheet(item)
                                      : null,
                                  onIncrement: () =>
                                      _handleIncrement(controller, item),
                                  onDecrement: () =>
                                      controller.decrementItem(item),
                                );
                              },
                              childCount: items.length,
                            ),
                          ),
                        ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            16,
                            12,
                            16,
                            bottomListPadding,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const _FadeInSection(child: HowItWorksSection()),
                              const SizedBox(height: 24),
                              _FadeInSection(
                                child: LandingFooter(
                                  onNavigateShop: _scrollToTop,
                                  onNavigateOrders: () =>
                                      setState(() => _selectedNavIndex = 1),
                                  onNavigateProfile: () =>
                                      setState(() => _selectedNavIndex = 2),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BorderlessSearchField extends StatelessWidget {
  const _BorderlessSearchField({
    required this.controller,
    required this.query,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final String query;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: AppTypography.body(
        fontSize: 13.5,
        fontWeight: FontWeight.w500,
        color: AppColors.inkBlack,
      ),
      decoration: InputDecoration(
        isDense: true,
        hintText: 'Search cold coffee, maggi, chips...',
        prefixIcon: const Icon(
          Icons.search_rounded,
          size: 20,
          color: AppColors.textSecondary,
        ),
        suffixIcon: query.isNotEmpty
            ? IconButton(
                onPressed: onClear,
                tooltip: 'Clear search',
                icon: const Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: AppColors.textSecondary,
                ),
              )
            : null,
      ),
    );
  }
}

class _BottomNavBar extends StatelessWidget {
  const _BottomNavBar({
    required this.selectedIndex,
    required this.hasActiveOrder,
    required this.onTap,
  });

  final int selectedIndex;
  final bool hasActiveOrder;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.canvas,
        border: Border(top: BorderSide(color: AppColors.hairline)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 58,
          child: Row(
            children: [
              _NavItem(
                label: 'Shop',
                icon: Icons.shopping_bag_outlined,
                activeIcon: Icons.shopping_bag_rounded,
                isSelected: selectedIndex == 0,
                onTap: () => onTap(0),
              ),
              _NavItem(
                label: 'Orders',
                icon: Icons.receipt_long_outlined,
                activeIcon: Icons.receipt_long_rounded,
                isSelected: selectedIndex == 1,
                showBadge: hasActiveOrder,
                onTap: () => onTap(1),
              ),
              _NavItem(
                label: 'Profile',
                icon: Icons.person_outline_rounded,
                activeIcon: Icons.person_rounded,
                isSelected: selectedIndex == 2,
                onTap: () => onTap(2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.isSelected,
    required this.onTap,
    this.showBadge = false,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool isSelected;
  final VoidCallback onTap;
  final bool showBadge;

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppColors.inkBlack : AppColors.textSecondary;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  isSelected ? activeIcon : icon,
                  size: 22,
                  color: color,
                ),
                if (showBadge)
                  const Positioned(
                    top: -2,
                    right: -4,
                    child: Icon(
                      Icons.circle,
                      size: 8,
                      color: AppColors.safalGreen,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: AppTypography.body(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrdersTab extends StatelessWidget {
  const _OrdersTab({
    required this.controller,
    required this.onBrowseMenu,
  });

  final StoreController controller;
  final VoidCallback onBrowseMenu;

  @override
  Widget build(BuildContext context) {
    final active = controller.activeOrder;
    final history = controller.pastOrders;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            Text(
              'Your Orders',
              style: AppTypography.heading(fontSize: 21),
            ),
            const SizedBox(height: 4),
            Text(
              'Live counter tokens and past Campus Safal orders',
              style: AppTypography.body(fontSize: 13),
            ),
            const SizedBox(height: 18),
            if (active == null && history.isEmpty)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 40,
                ),
                decoration: BoxDecoration(
                  color: AppColors.coolGrey,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.receipt_long_outlined,
                      size: 40,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No orders placed yet',
                      style: AppTypography.heading(fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Add items from Campus Safal to get a live pickup or drop-point token.',
                      textAlign: TextAlign.center,
                      style: AppTypography.body(fontSize: 13),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: onBrowseMenu,
                      child: const Text('Browse Menu'),
                    ),
                  ],
                ),
              )
            else ...[
              if (active != null) ...[
                _ActiveOrderCard(
                  order: active,
                  onAdvance: controller.advanceOrderStage,
                  onComplete: controller.archiveActiveOrder,
                ),
                const SizedBox(height: 20),
              ],
              if (history.isNotEmpty) ...[
                Text(
                  'Past Orders',
                  style: AppTypography.heading(fontSize: 15),
                ),
                const SizedBox(height: 10),
                for (final order in history) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: AppColors.coolGrey,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.inkBlack,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '#${order.orderCode}',
                            style: AppTypography.price(
                              fontSize: 12,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                order.dropSpot != null
                                    ? 'Drop at ${order.dropSpot!.label}'
                                    : 'Self-Pickup',
                                style: AppTypography.heading(fontSize: 13.5),
                              ),
                              Text(
                                '${order.itemCount} item${order.itemCount == 1 ? '' : 's'} • Completed',
                                style: AppTypography.body(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '₹${order.grandTotal}',
                          style: AppTypography.price(fontSize: 14.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _ActiveOrderCard extends StatelessWidget {
  const _ActiveOrderCard({
    required this.order,
    required this.onAdvance,
    required this.onComplete,
  });

  final PlacedOrderSummary order;
  final VoidCallback onAdvance;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final stages = order.trackerSteps;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.inkBlack,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '#${order.orderCode}',
                  style: AppTypography.price(
                    fontSize: 14,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.dropSpot != null
                          ? 'Drop at ${order.dropSpot!.label}'
                          : 'Self-Pickup • Counter',
                      style: AppTypography.heading(fontSize: 14.5),
                    ),
                    Text(
                      order.etaHeadline,
                      style: AppTypography.body(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.safalGreen,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '₹${order.grandTotal}',
                style: AppTypography.price(fontSize: 15.5),
              ),
            ],
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < stages.length; i++) ...[
            Row(
              children: [
                Icon(
                  order.stage.index >= stages[i].$1.index
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 18,
                  color: order.stage.index >= stages[i].$1.index
                      ? AppColors.safalGreen
                      : AppColors.textMuted,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    stages[i].$2,
                    style: AppTypography.body(
                      fontSize: 13,
                      fontWeight: order.stage == stages[i].$1
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: order.stage.index >= stages[i].$1.index
                          ? AppColors.inkBlack
                          : AppColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
            if (i < stages.length - 1) const SizedBox(height: 10),
          ],
          const SizedBox(height: 14),
          DeliveryPartnerCard(order: order),
          const SizedBox(height: 16),
          Row(
            children: [
              if (order.stage != OrderStage.ready) ...[
                Expanded(
                  child: OutlinedButton(
                    onPressed: onAdvance,
                    child: const Text('Simulate Staff Update'),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: FilledButton(
                  onPressed:
                      order.stage == OrderStage.ready ? onComplete : null,
                  child: const Text('Mark Received'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DesktopSidebar extends StatelessWidget {
  const _DesktopSidebar({
    required this.controller,
    required this.selectedNavIndex,
    required this.onSelectNav,
    required this.onSelectCategory,
    required this.onViewCart,
    required this.onSignIn,
  });

  final StoreController controller;
  final int selectedNavIndex;
  final ValueChanged<int> onSelectNav;
  final ValueChanged<ShelfCategory> onSelectCategory;
  final VoidCallback onViewCart;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final user = controller.currentUser;
    final isDelivery = controller.fulfillmentMode == FulfillmentMode.delivery;

    return Container(
      width: 280,
      decoration: const BoxDecoration(
        color: AppColors.canvas,
        border: Border(right: BorderSide(color: AppColors.hairline)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Brand + live status header
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: AppColors.amulRed,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Image.asset(
                    'assets/images/amul_logo.png',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Center(
                      child: Text(
                        'Amul',
                        style: AppTypography.heading(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Campus Safal',
                        style: AppTypography.heading(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Row(
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: AppColors.safalGreen,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              'Open • 6m wait',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.body(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.safalGreen,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: () => user == null ? onSignIn() : onSelectNav(2),
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: user == null
                          ? AppColors.coolGrey
                          : AppColors.inkBlack,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.hairline),
                    ),
                    alignment: Alignment.center,
                    child: user == null
                        ? const Icon(
                            Icons.person_outline_rounded,
                            size: 18,
                            color: AppColors.inkBlack,
                          )
                        : Text(
                            user.initials,
                            style: AppTypography.heading(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Fulfillment mode & drop spot selector
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.coolGrey,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: FulfillmentMode.values.map((mode) {
                      final active = mode == controller.fulfillmentMode;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => controller.setFulfillmentMode(mode),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            decoration: BoxDecoration(
                              color: active
                                  ? AppColors.canvas
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              mode.fullLabel,
                              style: AppTypography.body(
                                fontSize: 12,
                                fontWeight: active
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: active
                                    ? AppColors.inkBlack
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(growable: false),
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: () => DropPointPickerSheet.show(
                      context,
                      selected: controller.selectedDropSpot,
                      onSelected: controller.setDropSpot,
                    ),
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 4,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.place_outlined,
                            size: 16,
                            color: AppColors.safalGreen,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              isDelivery
                                  ? 'Drop at ${controller.selectedDropSpot.label}'
                                  : 'Counter Self-Pickup',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.body(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.inkBlack,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 18,
                            color: AppColors.textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Scrollable navigation + categories so short viewports never overflow
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  Text(
                    'NAVIGATION',
                    style: AppTypography.body(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _SidebarNavTile(
                    icon: Icons.shopping_bag_outlined,
                    activeIcon: Icons.shopping_bag_rounded,
                    label: 'Shop',
                    isSelected: selectedNavIndex == 0,
                    onTap: () => onSelectNav(0),
                  ),
                  _SidebarNavTile(
                    icon: Icons.receipt_long_outlined,
                    activeIcon: Icons.receipt_long_rounded,
                    label: 'Orders',
                    isSelected: selectedNavIndex == 1,
                    showBadge: controller.activeOrder != null,
                    onTap: () => onSelectNav(1),
                  ),
                  _SidebarNavTile(
                    icon: Icons.person_outline_rounded,
                    activeIcon: Icons.person_rounded,
                    label: 'Profile',
                    isSelected: selectedNavIndex == 2,
                    onTap: () => onSelectNav(2),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'CATEGORIES',
                    style: AppTypography.body(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  for (final category in ShelfCategory.values)
                    _SidebarNavTile(
                      icon: category.icon,
                      activeIcon: category.activeIcon,
                      label: category.label,
                      isSelected: selectedNavIndex == 0 &&
                          controller.selectedShelfCategory == category,
                      onTap: () => onSelectCategory(category),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Sticky cart card in sidebar
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: controller.hasItemsInCart
                    ? AppColors.inkBlack
                    : AppColors.coolGrey,
                borderRadius: BorderRadius.circular(16),
              ),
              child: controller.hasItemsInCart
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (isDelivery) ...[
                          Text(
                            controller.isFreeDeliveryUnlocked
                                ? 'FREE Campus Drop unlocked!'
                                : 'Add ₹${controller.amountNeededForFreeDelivery} more for FREE drop',
                            style: AppTypography.body(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: controller.isFreeDeliveryUnlocked
                                  ? const Color(0xFF4ADE80)
                                  : Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: controller.freeDeliveryProgress,
                              minHeight: 4,
                              backgroundColor: Colors.white24,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.safalGreen,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${controller.totalItemCount} items',
                              style: AppTypography.body(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.white70,
                              ),
                            ),
                            Text(
                              '₹${controller.grandTotal}',
                              style: AppTypography.price(
                                fontSize: 16,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        FilledButton(
                          onPressed: onViewCart,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(40),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                          child: const Text('View Cart →'),
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        const Icon(
                          Icons.shopping_basket_outlined,
                          size: 20,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Your basket is empty. Add snacks or coffee to start.',
                            style: AppTypography.body(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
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

class _SidebarNavTile extends StatelessWidget {
  const _SidebarNavTile({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.showBadge = false,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final bool showBadge;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.coolGrey : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Icon(
                isSelected ? activeIcon : icon,
                size: 19,
                color: isSelected
                    ? AppColors.inkBlack
                    : AppColors.textSecondary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.body(
                    fontSize: 13.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? AppColors.inkBlack
                        : AppColors.textSecondary,
                  ),
                ),
              ),
              if (showBadge)
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.safalGreen,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FadeInSection extends StatelessWidget {
  const _FadeInSection({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return child;
    }
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      tween: Tween<double>(begin: 0, end: 1),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 8),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

class _EmptySearchState extends StatelessWidget {
  const _EmptySearchState({required this.onReset});

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: const BoxDecoration(
              color: AppColors.coolGrey,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.search_off_rounded,
              size: 24,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'No matching items found',
            style: AppTypography.heading(fontSize: 16),
          ),
          const SizedBox(height: 4),
          Text(
            'Try searching for Amul Kool, Maggi, Chai, or Sandwich.',
            textAlign: TextAlign.center,
            style: AppTypography.body(fontSize: 13),
          ),
          const SizedBox(height: 14),
          OutlinedButton(
            onPressed: onReset,
            child: const Text('Reset Filters'),
          ),
        ],
      ),
    );
  }
}
