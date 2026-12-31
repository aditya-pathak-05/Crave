import 'package:flutter/material.dart';

import '../data/store_controller.dart';
import '../models/menu_item.dart';
import '../theme/app_theme.dart';
import 'profile_controller.dart';
import 'widgets/payment_preferences_section.dart';
import 'widgets/profile_header_card.dart';
import 'widgets/profile_orders_section.dart';
import 'widgets/profile_settings_section.dart';
import 'widgets/saved_items_section.dart';

/// Isolated, responsive Profile Page (`lib/profile/`) displaying student info,
/// hostel/drop address, order history, saved items, payment preferences,
/// settings, and logout.
class ProfilePage extends StatefulWidget {
  const ProfilePage({
    super.key,
    required this.onSignIn,
    required this.onSignUp,
    required this.onViewOrdersTab,
  });

  final VoidCallback onSignIn;
  final VoidCallback onSignUp;
  final VoidCallback onViewOrdersTab;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final ProfileController _profileController;

  @override
  void initState() {
    super.initState();
    _profileController = ProfileController()..load();
  }

  @override
  void dispose() {
    _profileController.dispose();
    super.dispose();
  }

  List<MenuItem> _resolveSavedItems(StoreController store) {
    final ids = _profileController.savedItemIds;
    return store.catalog.where((item) => ids.contains(item.id)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return ListenableBuilder(
      listenable: _profileController,
      builder: (context, _) {
        final savedItems = _resolveSavedItems(store);

        final content = Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
              children: [
                Text(
                  'Profile',
                  style: AppTypography.heading(fontSize: 22),
                ),
                const SizedBox(height: 2),
                Text(
                  'Manage campus address, orders, saved items & payment',
                  style: AppTypography.body(fontSize: 12.5),
                ),
                const SizedBox(height: 16),
                ProfileHeaderCard(
                  user: store.currentUser,
                  selectedDropSpot: store.selectedDropSpot,
                  hostelAddress: _profileController.hostelAddress,
                  onDropSpotChanged: store.setDropSpot,
                  onEditHostelAddress: _profileController.setHostelAddress,
                  onSignInTap: widget.onSignIn,
                ),
                const SizedBox(height: 20),
                ProfileOrdersSection(
                  activeOrder: store.activeOrder,
                  pastOrders: store.pastOrders,
                  onViewOrdersTab: widget.onViewOrdersTab,
                ),
                const SizedBox(height: 16),
                SavedItemsSection(
                  savedItems: savedItems,
                  quantityFor: store.quantityFor,
                  onAdd: (item) {
                    final added = store.incrementItem(item);
                    if (!added && context.mounted) {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(
                              'Only ${item.stockCount} available right now',
                            ),
                          ),
                        );
                    }
                  },
                  onRemoveSaved: _profileController.toggleSavedItem,
                ),
                const SizedBox(height: 20),
                PaymentPreferencesSection(
                  selectedPreference: _profileController.paymentPreference,
                  onChanged: _profileController.setPaymentPreference,
                ),
                const SizedBox(height: 20),
                ProfileSettingsSection(
                  isLoggedIn: store.isLoggedIn,
                  orderAlertsEnabled: _profileController.orderAlertsEnabled,
                  offerAlertsEnabled: _profileController.offerAlertsEnabled,
                  onOrderAlertsChanged: _profileController.setOrderAlertsEnabled,
                  onOfferAlertsChanged: _profileController.setOfferAlertsEnabled,
                  onSignIn: widget.onSignIn,
                  onSignUp: widget.onSignUp,
                  onLogout: () async {
                    await store.signOut();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          const SnackBar(content: Text('Logged out')),
                        );
                    }
                  },
                ),
              ],
            ),
          ),
        );

        if (disableAnimations) return content;

        return TweenAnimationBuilder<double>(
          duration: const Duration(milliseconds: 240),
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
          child: content,
        );
      },
    );
  }
}
