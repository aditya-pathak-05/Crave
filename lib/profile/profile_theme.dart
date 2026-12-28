import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Profile-scoped styling helpers built directly on top of shared [AppColors]
/// and [AppTypography] so the Profile page matches the rest of Campus Safal.
abstract final class ProfileTheme {
  static BoxDecoration cardDecoration({bool highlighted = false}) {
    return BoxDecoration(
      color: AppColors.canvas,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      border: Border.all(
        color: highlighted ? AppColors.safalGreen : AppColors.hairline,
        width: highlighted ? 1.4 : 1.0,
      ),
    );
  }

  static BoxDecoration mutedCardDecoration() {
    return BoxDecoration(
      color: AppColors.coolGrey,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
    );
  }

  static TextStyle sectionTitle() => AppTypography.heading(fontSize: 15.5);

  static TextStyle sectionSubtitle() => AppTypography.body(fontSize: 12);
}
