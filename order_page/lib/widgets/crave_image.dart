import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Centralized editorial image renderer supporting bundled local assets first
/// with graceful network fallback and a warm styled placeholder when offline.
class CraveImage extends StatelessWidget {
  const CraveImage({
    super.key,
    required this.assetPath,
    required this.fallbackUrl,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
  });

  final String assetPath;
  final String fallbackUrl;
  final BoxFit fit;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      fit: fit,
      alignment: alignment,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded) return child;
        return AnimatedOpacity(
          opacity: frame == null ? 0.0 : 1.0,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          child: child,
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return Image.network(
          fallbackUrl,
          fit: fit,
          alignment: alignment,
          errorBuilder: (context, _, _) => const _EditorialPlaceholder(),
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return const _EditorialPlaceholder(showPulse: true);
          },
        );
      },
    );
  }
}

class _EditorialPlaceholder extends StatelessWidget {
  const _EditorialPlaceholder({this.showPulse = false});

  final bool showPulse;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[AppColors.taupeSoft, AppColors.warmWhite],
        ),
      ),
      child: Center(
        child: showPulse
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 1.8,
                  color: AppColors.mutedTaupe,
                ),
              )
            : Icon(
                Icons.restaurant_menu_rounded,
                size: 28,
                color: AppColors.earthBrown.withValues(alpha: 0.45),
              ),
      ),
    );
  }
}
