import '../models/canteen.dart';
import '../models/food_item.dart';
import '../models/promo_banner.dart';

abstract class CatalogueRepository {
  List<Canteen> getOutlets();

  List<FoodItem> getAllProducts();

  List<FoodItem> getProductsByOutlet(String outletId);

  List<PromoBanner> getPromotions({String? outletId});
}
