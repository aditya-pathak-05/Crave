import '../models/canteen.dart';

/// Sample campus outlets mapped directly to the NSUT campus plan.
///
/// Replace with live API data via `CatalogueRepository` in future milestones.
abstract final class MockCanteens {
  static const String nescafeId = 'nescafe';
  static const String safalId = 'safal';
  static const String mainCanteenId = 'main_canteen';

  static const List<Canteen> all = <Canteen>[
    Canteen(
      id: nescafeId,
      name: 'Nescafé',
      shortTag: 'Café & Cold Brews',
      tagline: 'Coffee, iced brews & café bites.',
      description: 'Quick espresso pulls, frothy cold coffee, and toasted café snacks near Nesci Lawns.',
      locationNote: 'Nesci Lawns · Near Main Gate',
      imageAsset: 'assets/images/outlet_nescafe.jpg',
      fallbackImageUrl: 'https://images.unsplash.com/photo-1556742400-b5b7c5121f99?auto=format&fit=crop&w=1000&q=80',
      status: OutletStatus.open,
      sampleHours: '8:00 AM – 8:00 PM (sample)',
      estimatedWaitMinutes: 6,
      signatureHighlight: 'Nesci Lawns Bar',
      availableCategories: <String>['All', 'Drinks', 'Snacks', 'Desserts'],
    ),
    Canteen(
      id: safalId,
      name: 'Safal',
      shortTag: 'Fresh & Refreshing',
      tagline: 'Pressed juices, fruit bowls & light grabs.',
      description: 'Chilled juices, seasonal cut fruit, wholesome bowls, and crisp snacks beside Mother Dairy.',
      locationNote: 'Safal · Next to Mother Dairy & APJ',
      imageAsset: 'assets/images/outlet_safal.jpg',
      fallbackImageUrl: 'https://images.unsplash.com/photo-1493770348161-369560ae357d?auto=format&fit=crop&w=1000&q=80',
      status: OutletStatus.open,
      sampleHours: '8:30 AM – 6:30 PM (sample)',
      estimatedWaitMinutes: 4,
      signatureHighlight: 'APJ Fresh Counter',
      availableCategories: <String>['All', 'Healthy', 'Drinks', 'Snacks'],
    ),
    Canteen(
      id: mainCanteenId,
      name: 'Main Canteen',
      shortTag: 'Meals & Hot Food',
      tagline: 'Classic NSUT comfort, served hot.',
      description: 'Freshly cooked noodles, rolls, crisp dosas, momos, thalis, and chai snacks at Student Centre.',
      locationNote: 'Student Centre · Beside Smart Block',
      imageAsset: 'assets/images/outlet_canteen.jpg',
      fallbackImageUrl: 'https://images.unsplash.com/photo-1547928576-b6fcd4b522f4?auto=format&fit=crop&w=1000&q=80',
      status: OutletStatus.open,
      sampleHours: '8:00 AM – 9:30 PM (sample)',
      estimatedWaitMinutes: 12,
      signatureHighlight: 'Student Centre Kitchen',
      availableCategories: <String>[
        'All',
        'Hot Food',
        'Meals',
        'Snacks',
        'Drinks',
      ],
    ),
  ];
}
