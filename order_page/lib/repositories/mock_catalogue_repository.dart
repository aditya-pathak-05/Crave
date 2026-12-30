import '../data/mock_canteens.dart';
import '../data/mock_products.dart';
import '../data/mock_promos.dart';
import '../models/canteen.dart';
import '../models/food_item.dart';
import '../models/promo_banner.dart';
import 'catalogue_repository.dart';

/// Local mock implementation of [CatalogueRepository] for the first draft.
class MockCatalogueRepository implements CatalogueRepository {
  const MockCatalogueRepository();

  @override
  List<Canteen> getOutlets() => MockCanteens.all;

  @override
  List<FoodItem> getAllProducts() => MockProducts.all;

  @override
  List<FoodItem> getProductsByOutlet(String outletId) => MockProducts.all
      .where((item) => item.outletId == outletId)
      .toList(growable: false);

  @override
  List<PromoBanner> getPromotions({String? outletId}) {
    if (outletId == null) return MockPromos.all;
    final prioritized = MockPromos.all.toList()
      ..sort((a, b) {
        final aMatch = a.outletId == outletId ? 0 : 1;
        final bMatch = b.outletId == outletId ? 0 : 1;
        return aMatch.compareTo(bMatch);
      });
    return prioritized;
  }

  @override
  Stream<List<Canteen>> watchOutlets() =>
      Stream<List<Canteen>>.value(getOutlets());

  @override
  Stream<List<FoodItem>> watchProducts() =>
      Stream<List<FoodItem>>.value(getAllProducts());
}
