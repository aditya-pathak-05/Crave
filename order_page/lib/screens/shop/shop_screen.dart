import 'package:material_ui/material_ui.dart';

import '../../models/canteen.dart';
import '../../models/food_item.dart';
import '../../models/fulfillment_mode.dart';
import '../../models/promo_banner.dart';
import '../../repositories/catalogue_repository.dart';
import '../../services/cart_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_header.dart';
import '../../widgets/bottom_navigation.dart';
import '../../widgets/cart_indicator.dart';
import '../../widgets/category_selector.dart';
import '../../widgets/food_card.dart';
import '../../widgets/outlet_selector.dart';
import '../../widgets/promo_carousel.dart';
import '../../widgets/quick_filters.dart';
import '../../widgets/search_bar.dart';
import 'widgets/closed_outlet_banner.dart';
import 'widgets/drop_spot_sheet.dart';
import 'widgets/empty_search_state.dart';
import 'widgets/product_details_sheet.dart';

/// Main CRAVE Shop / Food Ordering screen.
///
/// Designed for natural, fast campus ordering — food stays above the fold,
/// surfaces stay quiet and borderless, and switching between Nescafé, Safal,
/// and Main Canteen never clears cart selections.
class ShopScreen extends StatefulWidget {
  const ShopScreen({
    super.key,
    required this.catalogueRepository,
    required this.cartController,
    required this.onViewCart,
    required this.onOpenOrders,
    required this.onOpenAccount,
  });

  final CatalogueRepository catalogueRepository;
  final CartController cartController;
  final VoidCallback onViewCart;
  final VoidCallback onOpenOrders;
  final VoidCallback onOpenAccount;

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  late List<Canteen> _outlets;
  late List<FoodItem> _allProducts;
  late List<PromoBanner> _promos;

  late String _selectedOutletId;
  FulfillmentMode _fulfillmentMode = FulfillmentMode.drop;
  DropSpot _selectedDropSpot = DropSpot.campusSpots.first;
  String _selectedCategory = 'All';
  QuickFilter _selectedFilter = QuickFilter.all;
  String _searchQuery = '';
  int _selectedNavIndex = 0;

  @override
  void initState() {
    super.initState();
    _outlets = widget.catalogueRepository.getOutlets().toList();
    _allProducts = widget.catalogueRepository.getAllProducts();
    _promos = widget.catalogueRepository.getPromotions();
    _selectedOutletId = _outlets.first.id;
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Canteen get _selectedOutlet => _outlets.firstWhere(
    (c) => c.id == _selectedOutletId,
    orElse: () => _outlets.first,
  );

  bool get _isSearchingAllOutlets => _searchQuery.trim().isNotEmpty;

  List<String> get _activeCategories {
    if (_isSearchingAllOutlets) {
      final union = <String>{'All'};
      for (final outlet in _outlets) {
        union.addAll(outlet.availableCategories);
      }
      return union.toList(growable: false);
    }
    return _selectedOutlet.availableCategories;
  }

  List<FoodItem> get _filteredProducts {
    final query = _searchQuery.trim().toLowerCase();
    final source = query.isNotEmpty
        ? _allProducts
        : _allProducts.where((item) => item.outletId == _selectedOutletId);

    return source
        .where((item) {
          if (_selectedCategory != 'All' &&
              item.category != _selectedCategory) {
            return false;
          }
          if (!item.matchesFilter(_selectedFilter)) {
            return false;
          }
          if (query.isEmpty) return true;

          final outletName = _outletById(item.outletId).name.toLowerCase();
          return item.name.toLowerCase().contains(query) ||
              item.category.toLowerCase().contains(query) ||
              item.description.toLowerCase().contains(query) ||
              outletName.contains(query);
        })
        .toList(growable: false);
  }

  Canteen _outletById(String outletId) => _outlets.firstWhere(
    (c) => c.id == outletId,
    orElse: () => _outlets.first,
  );

  void _onSearchChanged(String value) {
    final wasSearching = _searchQuery.trim().isNotEmpty;
    final isSearching = value.trim().isNotEmpty;
    setState(() {
      _searchQuery = value;
      // When starting a fresh search, clear prior outlet-scoped category/filter
      // so the student genuinely searches the entire menu across all 3 outlets.
      if (!wasSearching && isSearching) {
        _selectedCategory = 'All';
        _selectedFilter = QuickFilter.all;
      }
    });
  }

  void _selectOutlet(Canteen outlet, {String? targetCategory}) {
    final wasSearching = _isSearchingAllOutlets;
    if (!wasSearching &&
        _selectedOutletId == outlet.id &&
        targetCategory == null) {
      return;
    }
    if (wasSearching) {
      _searchController.clear();
    }
    setState(() {
      _searchQuery = '';
      _selectedOutletId = outlet.id;
      if (targetCategory != null &&
          outlet.availableCategories.contains(targetCategory)) {
        _selectedCategory = targetCategory;
      } else if (!outlet.availableCategories.contains(_selectedCategory)) {
        _selectedCategory = 'All';
      }
    });
  }

  void _toggleSampleStatus(Canteen outlet) {
    final index = _outlets.indexWhere((c) => c.id == outlet.id);
    if (index < 0) return;

    final nextStatus = outlet.isOpen ? OutletStatus.closed : OutletStatus.open;
    setState(() {
      _outlets[index] = outlet.copyWith(status: nextStatus);
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text(
            nextStatus == OutletStatus.closed
                ? '${outlet.name} set to Closed (sample preview).'
                : '${outlet.name} reopened (sample preview).',
          ),
        ),
      );
  }

  void _openDropSpotPicker() {
    DropSpotSheet.show(
      context,
      mode: _fulfillmentMode,
      activeOutlet: _selectedOutlet,
      outlets: _outlets,
      selectedDropSpot: _selectedDropSpot,
      onSelectDropSpot: (spot) => setState(() => _selectedDropSpot = spot),
      onSelectOutlet: (outlet) => _selectOutlet(outlet),
    );
  }

  void _handleBannerAction(PromoBanner banner) {
    final target = _outletById(banner.outletId);
    _selectOutlet(target, targetCategory: banner.targetCategory);
  }

  void _handleNavTap(int index) {
    if (index == 0) {
      setState(() => _selectedNavIndex = 0);
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        );
      }
      return;
    }
    if (index == 1) {
      widget.onOpenOrders();
    } else if (index == 2) {
      widget.onOpenAccount();
    }
  }

  void _resetSearchAndFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _selectedCategory = 'All';
      _selectedFilter = QuickFilter.all;
    });
  }

  void _openProductDetails(FoodItem item) {
    final outlet = _outletById(item.outletId);
    final initialQty = widget.cartController.quantityFor(item.id);
    ProductDetailsSheet.show(
      context,
      item: item,
      outlet: outlet,
      initialQuantity: initialQty,
      onApplyQuantity: (qty) {
        if (initialQty == 0) {
          widget.cartController.addItem(item, quantity: qty);
        } else {
          widget.cartController.updateQuantity(item.id, qty);
        }
      },
    );
  }

  int _gridColumnsForWidth(double width) {
    if (width >= 1040) return 4;
    if (width >= 680) return 3;
    return 2;
  }

  double _gridMainAxisExtentForWidth(
    double width,
    int columns,
    double spacing,
  ) {
    final cardWidth = (width - ((columns - 1) * spacing)) / columns;
    final imageHeight = cardWidth / 1.18;
    // Open typography + single price/ADD row below image frame.
    return imageHeight + 86;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.cartController,
      builder: (context, _) {
        final itemCount = widget.cartController.itemCount;
        final subtotal = widget.cartController.subtotalInr;
        final cartOutletCount = widget.cartController.activeOutletIds.length;
        final products = _filteredProducts;
        final selectedOutlet = _selectedOutlet;

        return LayoutBuilder(
          builder: (context, constraints) {
            final viewportWidth = constraints.maxWidth;
            final isDesktop = viewportWidth >= 1024;
            final isTablet = viewportWidth >= 680 && !isDesktop;
            final horizontalPad = isDesktop ? 32.0 : (isTablet ? 24.0 : 16.0);
            const maxContentWidth = 1120.0;
            final innerWidth = (viewportWidth - (horizontalPad * 2)).clamp(
              240.0,
              maxContentWidth,
            );
            final columns = _gridColumnsForWidth(innerWidth);
            final gridSpacing = isDesktop ? 20.0 : (isTablet ? 16.0 : 14.0);
            final mainAxisExtent = _gridMainAxisExtentForWidth(
              innerWidth,
              columns,
              gridSpacing,
            );

            return Scaffold(
              backgroundColor: AppColors.canvas,
              bottomNavigationBar: isDesktop
                  ? null
                  : CraveBottomNavigation(
                      selectedIndex: _selectedNavIndex,
                      onSelect: _handleNavTap,
                    ),
              body: Stack(
                children: <Widget>[
                  SafeArea(
                    bottom: false,
                    child: CustomScrollView(
                      controller: _scrollController,
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      slivers: <Widget>[
                        // 1. Clean Top Header (Drop at APJ | Drop/Pickup | DT)
                        SliverToBoxAdapter(
                          child: _CenteredBand(
                            maxWidth: maxContentWidth,
                            horizontalPadding: horizontalPad,
                            topPadding: isDesktop ? 16 : 10,
                            bottomPadding: 12,
                            child: CraveAppHeader(
                              activeOutlet: selectedOutlet,
                              fulfillmentMode: _fulfillmentMode,
                              selectedDropSpot: _selectedDropSpot,
                              selectedNavIndex: _selectedNavIndex,
                              onFulfillmentChanged: (mode) {
                                setState(() => _fulfillmentMode = mode);
                              },
                              onDropSpotTap: _openDropSpotPicker,
                              onToggleSampleStatus: () =>
                                  _toggleSampleStatus(selectedOutlet),
                              onNavTap: _handleNavTap,
                              onProfileTap: widget.onOpenAccount,
                              isDesktop: isDesktop,
                            ),
                          ),
                        ),

                        // 2. Flat Search Bar
                        SliverToBoxAdapter(
                          child: _CenteredBand(
                            maxWidth: maxContentWidth,
                            horizontalPadding: horizontalPad,
                            bottomPadding: 12,
                            child: CraveSearchBar(
                              controller: _searchController,
                              isSearchingAllOutlets: _isSearchingAllOutlets,
                              onChanged: _onSearchChanged,
                              onClear: () {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                  if (!_selectedOutlet.availableCategories
                                      .contains(_selectedCategory)) {
                                    _selectedCategory = 'All';
                                  }
                                });
                              },
                            ),
                          ),
                        ),

                        // Hairline divider separating header zone from feed
                        const SliverToBoxAdapter(
                          child: Divider(height: 1, thickness: 1),
                        ),

                        // 3. Compact 3-Outlet Switcher Strip
                        SliverToBoxAdapter(
                          child: _CenteredBand(
                            maxWidth: maxContentWidth,
                            horizontalPadding: horizontalPad,
                            topPadding: 12,
                            bottomPadding: 12,
                            child: OutletSelector(
                              outlets: _outlets,
                              selectedOutletId: _selectedOutletId,
                              onSelect: _selectOutlet,
                              onToggleSampleStatus: _toggleSampleStatus,
                              isWide: isDesktop || isTablet,
                              highlightSelection: !_isSearchingAllOutlets,
                            ),
                          ),
                        ),

                        // 4. Compact Promo Carousel with peeking next card
                        if (!_isSearchingAllOutlets)
                          SliverToBoxAdapter(
                            child: _CenteredBand(
                              maxWidth: maxContentWidth,
                              horizontalPadding: horizontalPad,
                              bottomPadding: 6,
                              child: PromoCarousel(
                                banners: _promos,
                                activeOutletId: _selectedOutletId,
                                onBannerAction: _handleBannerAction,
                                isWide: isDesktop || isTablet,
                              ),
                            ),
                          ),

                        // 5. Icon-over-label Underline Category Tabs
                        SliverToBoxAdapter(
                          child: _CenteredBand(
                            maxWidth: maxContentWidth,
                            horizontalPadding: horizontalPad,
                            bottomPadding: 12,
                            child: CategorySelector(
                              categories: _activeCategories,
                              selectedCategory: _selectedCategory,
                              onSelect: (category) {
                                setState(() => _selectedCategory = category);
                              },
                            ),
                          ),
                        ),

                        // 6. Quiet Quick Filter Chips + compact status note
                        SliverToBoxAdapter(
                          child: _CenteredBand(
                            maxWidth: maxContentWidth,
                            horizontalPadding: horizontalPad,
                            bottomPadding: 14,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                QuickFiltersBar(
                                  selectedFilter: _selectedFilter,
                                  onSelect: (filter) {
                                    setState(() => _selectedFilter = filter);
                                  },
                                ),
                                if (_isSearchingAllOutlets) ...<Widget>[
                                  const SizedBox(height: 12),
                                  Row(
                                    children: <Widget>[
                                      Expanded(
                                        child: Text(
                                          products.isEmpty
                                              ? 'No results across Nescafé, Safal & Main Canteen'
                                              : 'Showing ${products.length} result${products.length == 1 ? '' : 's'} across all 3 outlets',
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelMedium
                                              ?.copyWith(
                                                color: AppColors.earthBrown,
                                              ),
                                        ),
                                      ),
                                      TextButton(
                                        style: TextButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                          ),
                                          minimumSize: Size.zero,
                                          tapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                          foregroundColor: AppColors.burgundy,
                                        ),
                                        onPressed: _resetSearchAndFilters,
                                        child: const Text(
                                          'Clear',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                                if (!_isSearchingAllOutlets &&
                                    !selectedOutlet.isOpen) ...<Widget>[
                                  const SizedBox(height: 12),
                                  ClosedOutletBanner(
                                    outlet: selectedOutlet,
                                    onReopenDemo: () =>
                                        _toggleSampleStatus(selectedOutlet),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),

                        // 7. Borderless Responsive Product Grid
                        SliverToBoxAdapter(
                          child: _CenteredBand(
                            maxWidth: maxContentWidth,
                            horizontalPadding: horizontalPad,
                            bottomPadding: 18,
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 220),
                              switchInCurve: Curves.easeOutCubic,
                              child: products.isEmpty
                                  ? EmptySearchState(
                                      key: const ValueKey<String>('empty'),
                                      query: _searchQuery.trim(),
                                      onReset: _resetSearchAndFilters,
                                    )
                                  : GridView.builder(
                                      key: ValueKey<String>(
                                        'grid_${_isSearchingAllOutlets ? 'all' : _selectedOutletId}_${_selectedCategory}_${_selectedFilter.name}_${_searchQuery.trim()}',
                                      ),
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemCount: products.length,
                                      gridDelegate:
                                          SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount: columns,
                                            crossAxisSpacing: gridSpacing,
                                            mainAxisSpacing: gridSpacing + 6,
                                            mainAxisExtent: mainAxisExtent,
                                          ),
                                      itemBuilder: (context, index) {
                                        final item = products[index];
                                        final itemOutlet = _outletById(
                                          item.outletId,
                                        );
                                        final qty = widget.cartController
                                            .quantityFor(item.id);
                                        return FoodCard(
                                          item: item,
                                          quantity: qty,
                                          outletOpen: itemOutlet.isOpen,
                                          outletNameBadge:
                                              _isSearchingAllOutlets
                                              ? itemOutlet.name
                                              : null,
                                          onTap: () =>
                                              _openProductDetails(item),
                                          onAdd: () => widget.cartController
                                              .addItem(item),
                                          onIncrement: () => widget
                                              .cartController
                                              .updateQuantity(item.id, qty + 1),
                                          onDecrement: () => widget
                                              .cartController
                                              .updateQuantity(item.id, qty - 1),
                                        );
                                      },
                                    ),
                            ),
                          ),
                        ),

                        // Quiet transparent sample-data note
                        SliverToBoxAdapter(
                          child: _CenteredBand(
                            maxWidth: maxContentWidth,
                            horizontalPadding: horizontalPad,
                            topPadding: 8,
                            bottomPadding: itemCount > 0 ? 116 : 36,
                            child: Text(
                              'CRAVE · First draft using sample menu, prices (INR) & outlet status.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    fontSize: 11,
                                    color: AppColors.mutedText,
                                  ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 8. Persistent Floating Cart Bar with Free-Drop Progress
                  Positioned(
                    left: horizontalPad,
                    right: horizontalPad,
                    bottom: 12,
                    child: SafeArea(
                      top: false,
                      child: PersistentCartIndicator(
                        itemCount: itemCount,
                        subtotalInr: subtotal,
                        outletCount: cartOutletCount,
                        fulfillmentMode: _fulfillmentMode,
                        pickupOutletName: selectedOutlet.name,
                        pickupEtaMinutes: selectedOutlet.estimatedWaitMinutes,
                        onViewCart: widget.onViewCart,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _CenteredBand extends StatelessWidget {
  const _CenteredBand({
    required this.maxWidth,
    required this.horizontalPadding,
    required this.child,
    this.topPadding = 0,
    this.bottomPadding = 0,
  });

  final double maxWidth;
  final double horizontalPadding;
  final double topPadding;
  final double bottomPadding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth + (horizontalPadding * 2),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            topPadding,
            horizontalPadding,
            bottomPadding,
          ),
          child: child,
        ),
      ),
    );
  }
}
