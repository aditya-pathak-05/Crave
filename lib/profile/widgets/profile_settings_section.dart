import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../profile_theme.dart';

/// Settings switches, outlet info, and Sign In / Log Out actions.
class ProfileSettingsSection extends StatelessWidget {
  const ProfileSettingsSection({
    super.key,
    required this.isLoggedIn,
    required this.orderAlertsEnabled,
    required this.offerAlertsEnabled,
    required this.onOrderAlertsChanged,
    required this.onOfferAlertsChanged,
    required this.onSignIn,
    required this.onSignUp,
    required this.onLogout,
  });

  final bool isLoggedIn;
  final bool orderAlertsEnabled;
  final bool offerAlertsEnabled;
  final ValueChanged<bool> onOrderAlertsChanged;
  final ValueChanged<bool> onOfferAlertsChanged;
  final VoidCallback onSignIn;
  final VoidCallback onSignUp;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Settings',
          style: ProfileTheme.sectionTitle(),
        ),
        const SizedBox(height: 8),
        Material(
          color: AppColors.canvas,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            side: const BorderSide(color: AppColors.hairline),
          ),
          child: Column(
            children: [
              SwitchListTile.adaptive(
                value: orderAlertsEnabled,
                onChanged: onOrderAlertsChanged,
                activeTrackColor: AppColors.safalGreen,
                title: Text(
                  'Live Order Alerts',
                  style: AppTypography.heading(fontSize: 13.5),
                ),
                subtitle: Text(
                  'Token ready & drop-point arrival updates',
                  style: AppTypography.body(fontSize: 11.5),
                ),
              ),
              const Divider(height: 1, indent: 14),
              SwitchListTile.adaptive(
                value: offerAlertsEnabled,
                onChanged: onOfferAlertsChanged,
                activeTrackColor: AppColors.safalGreen,
                title: Text(
                  'Campus Combos & Deals',
                  style: AppTypography.heading(fontSize: 13.5),
                ),
                subtitle: Text(
                  'Chai, Maggi & seasonal Safal specials',
                  style: AppTypography.body(fontSize: 11.5),
                ),
              ),
              const Divider(height: 1, indent: 14),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Campus Safal Hours: 8:30 AM – 8:30 PM Daily',
                        style: AppTypography.body(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (isLoggedIn)
          OutlinedButton.icon(
            onPressed: onLogout,
            icon: const Icon(
              Icons.logout_rounded,
              size: 18,
              color: AppColors.amulRed,
            ),
            label: Text(
              'Log Out',
              style: AppTypography.heading(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.amulRed,
              ),
            ),
          )
        else
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: onSignIn,
                  child: const Text('Sign In'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: onSignUp,
                  child: const Text('Sign Up'),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
