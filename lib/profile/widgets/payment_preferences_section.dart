import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../profile_controller.dart';
import '../profile_theme.dart';

/// Payment preferences selector (local demo preference).
class PaymentPreferencesSection extends StatelessWidget {
  const PaymentPreferencesSection({
    super.key,
    required this.selectedPreference,
    required this.onChanged,
  });

  final PaymentPreference selectedPreference;
  final ValueChanged<PaymentPreference> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Payment Preferences',
          style: ProfileTheme.sectionTitle(),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: ProfileTheme.cardDecoration(),
          child: Column(
            children: [
              for (var i = 0; i < PaymentPreference.values.length; i++) ...[
                _PaymentOptionTile(
                  preference: PaymentPreference.values[i],
                  isSelected:
                      PaymentPreference.values[i] == selectedPreference,
                  onTap: () => onChanged(PaymentPreference.values[i]),
                ),
                if (i < PaymentPreference.values.length - 1)
                  const Divider(height: 1, indent: 14),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _PaymentOptionTile extends StatelessWidget {
  const _PaymentOptionTile({
    required this.preference,
    required this.isSelected,
    required this.onTap,
  });

  final PaymentPreference preference;
  final bool isSelected;
  final VoidCallback onTap;

  IconData _iconFor(PaymentPreference pref) {
    return switch (pref) {
      PaymentPreference.upi => Icons.qr_code_2_rounded,
      PaymentPreference.campusWallet => Icons.account_balance_wallet_outlined,
      PaymentPreference.payAtDelivery => Icons.payments_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Icon(
              _iconFor(preference),
              size: 20,
              color: isSelected ? AppColors.safalGreen : AppColors.inkBlack,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    preference.title,
                    style: AppTypography.heading(fontSize: 13.5),
                  ),
                  Text(
                    preference.subtitle,
                    style: AppTypography.body(fontSize: 11.5),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              size: 20,
              color: isSelected ? AppColors.safalGreen : AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
