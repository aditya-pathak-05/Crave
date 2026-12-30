import '../models/canteen.dart';
import '../models/food_item.dart';
import '../models/promo_banner.dart';

/// Abstraction separating the Shop UI from data loading and inventory logic.
///
/// Replace [MockCatalogueRepository] with a live API/stream implementation
/// later without refactoring presentation widgets.
abstract class CatalogueRepository {
  /// Returns campus outlets with their current (or sample) availability.
  List<Canteen> getOutlets();

  /// Returns all menu items across all outlets (used for cross-outlet search).
  List<FoodItem> getAllProducts();

  /// Returns menu items scoped to a single [outletId].
  List<FoodItem> getProductsByOutlet(String outletId);

  /// Returns promotional editorial banners (optionally scoped to an outlet).
  List<PromoBanner> getPromotions({String? outletId});

  /// Future-ready stream hooks for real-time updates (stock, prices, status).
  /// First draft returns a one-shot local stream from mock data.
  Stream<List<Canteen>> watchOutlets();
  Stream<List<FoodItem>> watchProducts();
}
