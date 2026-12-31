import 'package:flutter/material.dart';

import '../../models/store_models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/fulfillment_toggle.dart';
import '../profile_theme.dart';

/// Displays student photo/avatar placeholder, name, email/guest status,
/// and editable hostel/campus drop address.
class ProfileHeaderCard extends StatelessWidget {
  const ProfileHeaderCard({
    super.key,
    required this.user,
    required this.selectedDropSpot,
    required this.hostelAddress,
    required this.onDropSpotChanged,
    required this.onEditHostelAddress,
    required this.onSignInTap,
  });

  final StudentUser? user;
  final CampusDropSpot selectedDropSpot;
  final String hostelAddress;
  final ValueChanged<CampusDropSpot> onDropSpotChanged;
  final ValueChanged<String> onEditHostelAddress;
  final VoidCallback onSignInTap;

  Future<void> _openAddressDialog(BuildContext context) async {
    final controller = TextEditingController(text: hostelAddress);
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.canvas,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          ),
          title: Text(
            'Hostel / Delivery Note',
            style: AppTypography.heading(fontSize: 17),
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (val) => Navigator.of(dialogContext).pop(val),
            decoration: const InputDecoration(
              hintText: 'e.g., BH-2, Room 214 or LH-101',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(controller.text),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
    controller.dispose();
    if (result != null && result.trim().isNotEmpty) {
      onEditHostelAddress(result.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = user;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: ProfileTheme.mutedCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              // User photo placeholder / initials avatar
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: currentUser != null
                      ? AppColors.inkBlack
                      : AppColors.canvas,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: currentUser != null
                        ? AppColors.inkBlack
                        : AppColors.hairline,
                  ),
                ),
                alignment: Alignment.center,
                child: currentUser != null
                    ? Text(
                        currentUser.initials,
                        style: AppTypography.heading(
                          fontSize: 18,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(
                        Icons.person_outline_rounded,
                        size: 26,
                        color: AppColors.textSecondary,
                      ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      currentUser?.name ?? 'Guest Student',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.heading(fontSize: 17),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      currentUser?.email ??
                          'Sign in with NSUT email to sync preferences',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body(fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              if (currentUser == null) ...[
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: onSignInTap,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                  child: const Text('Sign In'),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: ProfileTheme.cardDecoration(),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 18,
                      color: AppColors.safalGreen,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Primary Drop Point',
                            style: AppTypography.body(fontSize: 11.5),
                          ),
                          Text(
                            selectedDropSpot.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.heading(fontSize: 13.5),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => DropPointPickerSheet.show(
                        context,
                        selected: selectedDropSpot,
                        onSelected: onDropSpotChanged,
                      ),
                      child: Text(
                        'Change',
                        style: AppTypography.heading(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.safalGreen,
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 14),
                Row(
                  children: [
                    const Icon(
                      Icons.home_work_outlined,
                      size: 18,
                      color: AppColors.inkBlack,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hostel / Room Address',
                            style: AppTypography.body(fontSize: 11.5),
                          ),
                          Text(
                            hostelAddress,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.heading(fontSize: 13.5),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => _openAddressDialog(context),
                      child: Text(
                        'Edit',
                        style: AppTypography.heading(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.inkBlack,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
