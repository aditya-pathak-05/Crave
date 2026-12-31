import 'package:flutter/material.dart';

import '../../data/mock_canteens.dart';
import '../../models/canteen.dart';
import '../../models/food_item.dart';
import '../../models/promo_banner.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_header.dart';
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

class ShopScreen extends StatefulWidget {
  const ShopScreen({
    super.key,
    required this.onViewCart,
    required this.onOpenAccount,
    this.initialOutletId,
    this.initialCategory,
  });

  final VoidCallback onViewCart;
  final VoidCallback onOpenAccount;
  final String? initialOutletId;
  final String? initialCategory;

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  AppState get _state => AppScope.of(context);
  List<Canteen> get _outlets => _state.catalogue.getOutlets();
  List<FoodItem> get _allProducts => _state.catalogue.getAllProducts();
  List<PromoBanner> get _promos => _state.catalogue.getPromotions();

  late String _selectedOutletId =
      widget.initialOutletId ?? MockCanteens.nescafeId;
  late String _selectedCategory = widget.initialCategory ?? 'All';
  QuickFilter _selectedFilter = QuickFilter.all;
  String _searchQuery = '';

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

  void _openDropSpotPicker() {
    DropSpotSheet.show(
      context,
      mode: _state.mode,
      activeOutlet: _selectedOutlet,
      outlets: _outlets,
      selectedDropSpot: _state.dropSpot,
      onSelectDropSpot: _state.setDropSpot,
      onSelectOutlet: (outlet) => _selectOutlet(outlet),
    );
  }

  void _handleBannerAction(PromoBanner banner) {
    final target = _outletById(banner.outletId);
    _selectOutlet(target, targetCategory: banner.targetCategory);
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
    final state = _state;
    final outlet = _outletById(item.outletId);
    final initialQty = state.cart.quantityFor(item.id);
    ProductDetailsSheet.show(
      context,
      item: item,
      outlet: outlet,
      initialQuantity: initialQty,
      onApplyQuantity: (qty) {
        if (initialQty == 0) {
          state.cart.addItem(item, quantity: qty);
        } else {
          state.cart.updateQuantity(item.id, qty);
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

    return imageHeight + 86;
  }

  @override
  Widget build(BuildContext context) {
    final state = _state;
    final itemCount = state.cart.itemCount;
    final subtotal = state.cart.subtotalInr;
    final cartOutletCount = state.cart.activeOutletIds.length;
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
                    SliverToBoxAdapter(
                      child: _CenteredBand(
                        maxWidth: maxContentWidth,
                        horizontalPadding: horizontalPad,
                        topPadding: isDesktop ? 16 : 10,
                        bottomPadding: 12,
                        child: CraveAppHeader(
                          activeOutlet: selectedOutlet,
                          fulfillmentMode: state.mode,
                          selectedDropSpot: state.dropSpot,
                          initials: state.student?.initials,
                          onLogoTap: () => Navigator.of(context).maybePop(),
                          onFulfillmentChanged: state.setMode,
                          onDropSpotTap: _openDropSpotPicker,

                          onProfileTap: widget.onOpenAccount,
                          isDesktop: isDesktop,
                        ),
                      ),
                    ),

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
                              if (!_selectedOutlet.availableCategories.contains(
                                _selectedCategory,
                              )) {
                                _selectedCategory = 'All';
                              }
                            });
                          },
                        ),
                      ),
                    ),

                    const SliverToBoxAdapter(
                      child: Divider(height: 1, thickness: 1),
                    ),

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
                          isWide: isDesktop || isTablet,
                          highlightSelection: !_isSearchingAllOutlets,
                        ),
                      ),
                    ),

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
                                            color: AppColors.textSecondary,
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
                                      foregroundColor: AppColors.primary,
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
                              ClosedOutletBanner(outlet: selectedOutlet),
                            ],
                          ],
                        ),
                      ),
                    ),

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
                                  physics: const NeverScrollableScrollPhysics(),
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
                                    final qty = state.cart.quantityFor(item.id);
                                    return FoodCard(
                                      item: item,
                                      quantity: qty,
                                      outletOpen: itemOutlet.isOpen,
                                      outletNameBadge: _isSearchingAllOutlets
                                          ? itemOutlet.name
                                          : null,
                                      onTap: () => _openProductDetails(item),
                                      onAdd: () => state.cart.addItem(item),
                                      onIncrement: () => state.cart
                                          .updateQuantity(item.id, qty + 1),
                                      onDecrement: () => state.cart
                                          .updateQuantity(item.id, qty - 1),
                                    );
                                  },
                                ),
                        ),
                      ),
                    ),

                    SliverToBoxAdapter(
                      child: SizedBox(height: itemCount > 0 ? 116 : 36),
                    ),
                  ],
                ),
              ),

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
                    fulfillmentMode: state.mode,
                    freeDropThresholdInr: AppState.freeDropThreshold,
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
