import '../models/promo_banner.dart';
import 'mock_canteens.dart';

/// Sample promo banners tailored to real NSUT landmarks.
abstract final class MockPromos {
  static const List<PromoBanner> all = <PromoBanner>[
    PromoBanner(
      id: 'promo_nescafe',
      outletId: MockCanteens.nescafeId,
      eyebrow: 'APJ, Moksha, Nesci Lawns & Hostels · sample',
      title: 'Cold brew break',
      subtitle: 'Iced coffee & café bites by Nesci Lawns.',
      ctaLabel: 'Order Now',
      imageAsset: 'assets/images/food_cold_coffee.jpg',
      fallbackImageUrl: 'https://images.unsplash.com/photo-1520209268518-aec60b8bb5ca?auto=format&fit=crop&w=1000&q=80',
      targetCategory: 'Drinks',
      useDarkSurface: true,
    ),
    PromoBanner(
      id: 'promo_safal',
      outletId: MockCanteens.safalId,
      eyebrow: 'Next to Mother Dairy & APJ · sample',
      title: 'Fresh picks daily',
      subtitle: 'Quick fruit bowls & juices across campus.',
      ctaLabel: 'Browse Safal',
      imageAsset: 'assets/images/food_fresh_juice.jpg',
      fallbackImageUrl: 'https://images.unsplash.com/photo-1555766720-1e727844cc8f?auto=format&fit=crop&w=1000&q=80',
      targetCategory: 'Healthy',
      useDarkSurface: false,
    ),
    PromoBanner(
      id: 'promo_canteen',
      outletId: MockCanteens.mainCanteenId,
      eyebrow: 'Student Centre · Free drop ₹150+ (sample)',
      title: 'Hot from the tawa',
      subtitle: 'Maggi, dosas, momos & thalis served warm.',
      ctaLabel: 'See Menu',
      imageAsset: 'assets/images/food_veg_momos.jpg',
      fallbackImageUrl: 'https://images.unsplash.com/photo-1534422298391-e4f8c172dddb?auto=format&fit=crop&w=1000&q=80',
      targetCategory: 'Hot Food',
      useDarkSurface: true,
    ),
  ];
}
