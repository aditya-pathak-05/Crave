import 'package:material_ui/material_ui.dart';

import 'repositories/catalogue_repository.dart';
import 'repositories/mock_catalogue_repository.dart';
import 'screens/shop/shop_screen.dart';
import 'services/cart_service.dart';
import 'theme/app_theme.dart';

/// Root CRAVE application shell.
///
/// Integration contract:
/// - Pass an external [CartController] when wiring the dedicated Cart page.
/// - Pass [onViewCart], [onOpenOrders], and [onOpenAccount] callbacks (or
///   register named routes `/cart`, `/orders`, `/account`) once sibling screens
///   are merged.
class CraveApp extends StatefulWidget {
  const CraveApp({
    super.key,
    this.catalogueRepository = const MockCatalogueRepository(),
    this.cartController,
    this.onViewCart,
    this.onOpenOrders,
    this.onOpenAccount,
  });

  final CatalogueRepository catalogueRepository;
  final CartController? cartController;
  final VoidCallback? onViewCart;
  final VoidCallback? onOpenOrders;
  final VoidCallback? onOpenAccount;

  @override
  State<CraveApp> createState() => _CraveAppState();
}

class _CraveAppState extends State<CraveApp> {
  final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();
  late final CartController _cartController;
  late final bool _ownsCartController;

  @override
  void initState() {
    super.initState();
    _ownsCartController = widget.cartController == null;
    _cartController = widget.cartController ?? CartService();
  }

  @override
  void dispose() {
    if (_ownsCartController) {
      _cartController.dispose();
    }
    super.dispose();
  }

  void _showIntegrationNotice(String message) {
    _messengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(duration: const Duration(seconds: 3), content: Text(message)),
      );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CRAVE — Good food. Great breaks.',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: _messengerKey,
      theme: AppTheme.light(),
      home: ShopScreen(
        catalogueRepository: widget.catalogueRepository,
        cartController: _cartController,
        onViewCart:
            widget.onViewCart ??
            () {
              // Integration hook: replace with Navigator.pushNamed(context, '/cart')
              // once the Cart page developed by your teammate is registered.
              _showIntegrationNotice(
                'Cart integration ready (${_cartController.itemCount} item${_cartController.itemCount == 1 ? '' : 's'}, ₹${_cartController.subtotalInr}). Connect route /cart here.',
              );
            },
        onOpenOrders:
            widget.onOpenOrders ??
            () => _showIntegrationNotice(
              'Orders screen integration hook — Shop page scope only.',
            ),
        onOpenAccount:
            widget.onOpenAccount ??
            () => _showIntegrationNotice(
              'Account screen integration hook — Shop page scope only.',
            ),
      ),
    );
  }
}
