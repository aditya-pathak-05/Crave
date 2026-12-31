# CRAVE — College Food Ordering App (First Draft: Shop Page)

> **"Good food. Great breaks."**

This repository contains the first draft of the **Shop / Food Ordering Page** for **CRAVE**, built exclusively with **Flutter** and **Dart** using **Material 3** (`material_ui`) and **Google Fonts** (`Playfair Display` + `DM Sans`).

## Scope

This milestone implements **only** the Shop / Food Ordering experience. In keeping with team ownership:
- **Included:** Editorial header, personalised greeting, instant cross-outlet search, 3-outlet selector (**Nescafé**, **Safal**, **Main Canteen**), outlet-aware promo carousel, dynamic categories, combinable quick filters, responsive product grid, product detail bottom sheet, closed-outlet guard, persistent cart summary bar, and reusable bottom/desktop navigation.
- **Intentionally excluded:** Separate Cart screen, Cart bottom sheet, Checkout screen, Payment screen, Orders screen, and Account screen.

## Brand Palette

| Role | Colour | Hex |
| :--- | :--- | :--- |
| Primary CTA & accents | Burgundy | `#49111C` |
| Main text & cart pill | Near Black | `#0A0908` |
| Main background | Warm White | `#F2F4F3` |
| Borders & muted accents | Muted Taupe | `#A9927D` |
| Secondary text & icons | Deep Earth Brown | `#5E503F` |

## Folder Structure

```text
lib/
  main.dart
  app.dart
  theme/
    app_colors.dart
    app_theme.dart
  models/
    canteen.dart
    food_item.dart
    cart_item.dart
    promo_banner.dart
  repositories/
    catalogue_repository.dart
    mock_catalogue_repository.dart
  data/
    mock_canteens.dart
    mock_products.dart
    mock_promos.dart
  services/
    cart_service.dart
  screens/
    shop/
      shop_screen.dart
      widgets/
        product_details_sheet.dart
        empty_search_state.dart
        closed_outlet_banner.dart
  widgets/
    crave_logo.dart
    crave_image.dart
    entrance_reveal.dart
    app_header.dart
    search_bar.dart
    outlet_selector.dart
    promo_carousel.dart
    category_selector.dart
    quick_filters.dart
    food_card.dart
    cart_indicator.dart
    bottom_navigation.dart
assets/
  images/   # 23 bundled local outlet & food photos
```

## Cart & Navigation Integration Contract

Pass the shared `CartController` and navigation callbacks into `CraveApp`:

```dart
CraveApp(
  cartController: sharedCartService,
  onViewCart: () => Navigator.pushNamed(context, '/cart'),
  onOpenOrders: () => Navigator.pushNamed(context, '/orders'),
  onOpenAccount: () => Navigator.pushNamed(context, '/account'),
)
```

`CartController` exposes:
- `cartItems` (`UnmodifiableListView<CartItem>`)
- `itemCount` (`int`)
- `subtotalInr` (`int`)
- `activeOutletIds` (`Set<String>`)
- `quantityFor(String productId)`
- `addItem(FoodItem item, {int quantity = 1})`
- `removeItem(String productId)`
- `updateQuantity(String productId, int quantity)`

Switching outlets never clears or drops existing cart selections.

## Demo Data & Future Real-Time Connectivity

All outlets, INR prices, stock labels, wait estimates, and open/closed statuses are **local sample data**. UI widgets depend only on the abstract `CatalogueRepository` interface (`getOutlets`, `getAllProducts`, `getProductsByOutlet`, `getPromotions`, `watchOutlets`, `watchProducts`), so live backend streams can replace `MockCatalogueRepository` without refactoring the UI.

Tap the small **Demo status** pill beside *"Where are we craving today?"* to preview the closed-outlet UX state for the currently selected outlet.

## Commands

```bash
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter run -d chrome
```
