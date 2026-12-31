import 'package:material_ui/material_ui.dart';

import '../models/promo_banner.dart';
import '../theme/app_colors.dart';
import 'crave_image.dart';

/// Compact horizontal promo banner with a peeking next card on the right,
/// mirroring the tactile feel of modern mobile ordering templates.
class PromoCarousel extends StatefulWidget {
  const PromoCarousel({
    super.key,
    required this.banners,
    required this.activeOutletId,
    required this.onBannerAction,
    this.isWide = false,
  });

  final List<PromoBanner> banners;
  final String activeOutletId;
  final ValueChanged<PromoBanner> onBannerAction;
  final bool isWide;

  @override
  State<PromoCarousel> createState() => _PromoCarouselState();
}

class _PromoCarouselState extends State<PromoCarousel> {
  late PageController _pageController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    final initial = widget.banners.indexWhere(
      (b) => b.outletId == widget.activeOutletId,
    );
    _currentIndex = initial >= 0 ? initial : 0;
    _pageController = PageController(
      initialPage: _currentIndex,
      viewportFraction: widget.isWide ? 0.62 : 0.90,
    );
  }

  @override
  void didUpdateWidget(covariant PromoCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isWide != widget.isWide) {
      _pageController.dispose();
      _pageController = PageController(
        initialPage: _currentIndex,
        viewportFraction: widget.isWide ? 0.62 : 0.90,
      );
      return;
    }

    if (oldWidget.activeOutletId != widget.activeOutletId) {
      final targetIndex = widget.banners.indexWhere(
        (b) => b.outletId == widget.activeOutletId,
      );
      if (targetIndex >= 0 && targetIndex != _currentIndex) {
        _currentIndex = targetIndex;
        if (_pageController.hasClients) {
          _pageController.animateToPage(
            targetIndex,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final height = widget.isWide ? 148.0 : 138.0;

    return SizedBox(
      height: height,
      child: PageView.builder(
        padEnds: false,
        controller: _pageController,
        itemCount: widget.banners.length,
        onPageChanged: (index) => setState(() => _currentIndex = index),
        itemBuilder: (context, index) {
          final banner = widget.banners[index];
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: _BannerTile(
              banner: banner,
              bannerCount: widget.banners.length,
              activeDot: _currentIndex,
              showDots: index == _currentIndex,
              isWide: widget.isWide,
              onTap: () => widget.onBannerAction(banner),
            ),
          );
        },
      ),
    );
  }
}

class _BannerTile extends StatelessWidget {
  const _BannerTile({
    required this.banner,
    required this.bannerCount,
    required this.activeDot,
    required this.showDots,
    required this.isWide,
    required this.onTap,
  });

  final PromoBanner banner;
  final int bannerCount;
  final int activeDot;
  final bool showDots;
  final bool isWide;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final dark = banner.useDarkSurface;

    final gradient = dark
        ? const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[AppColors.promoDarkStart, AppColors.promoDarkEnd],
          )
        : const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[AppColors.promoWarm, Color(0xFF7D5C3E)],
          );

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: gradient),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Stack(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      flex: 6,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          isWide ? 22 : 16,
                          14,
                          8,
                          14,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Text(
                              banner.title.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.titleMedium?.copyWith(
                                color: AppColors.canvas,
                                fontSize: isWide ? 16.5 : 14.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.2,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              banner.eyebrow,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.canvas.withValues(alpha: 0.80),
                                fontSize: isWide ? 12 : 11,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6.5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.canvas,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                banner.ctaLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.labelMedium?.copyWith(
                                  color: AppColors.nearBlack,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 4,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(0, 12, 12, 12),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: SizedBox.expand(
                            child: CraveImage(
                              assetPath: banner.imageAsset,
                              fallbackUrl: banner.fallbackImageUrl,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                // Pagination dots anchored gently at bottom-center
                if (showDots)
                  Positioned(
                    bottom: 8,
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List<Widget>.generate(bannerCount, (i) {
                        final active = i == activeDot;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 2.5),
                          width: active ? 6.5 : 5,
                          height: active ? 6.5 : 5,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: active
                                ? AppColors.canvas
                                : AppColors.canvas.withValues(alpha: 0.4),
                          ),
                        );
                      }),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
