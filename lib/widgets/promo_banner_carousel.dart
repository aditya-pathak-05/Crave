import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Zepto-style auto-sliding promo carousel (`viewportFraction: 0.90`)
/// matching the high-craft Campus Safal marketing banner reference kit.
class PromoBannerCarousel extends StatefulWidget {
  const PromoBannerCarousel({
    super.key,
    required this.onFreeDropTap,
    required this.onWinterComboTap,
    required this.onTrendingTap,
  });

  final VoidCallback onFreeDropTap;
  final VoidCallback onWinterComboTap;
  final VoidCallback onTrendingTap;

  @override
  State<PromoBannerCarousel> createState() => _PromoBannerCarouselState();
}

class _PromoBannerCarouselState extends State<PromoBannerCarousel> {
  late final PageController _pageController;
  Timer? _autoSlideTimer;
  int _currentIndex = 0;
  bool _isUserDragging = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.90);
    _startAutoSlide();
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _startAutoSlide() {
    _autoSlideTimer?.cancel();
    _autoSlideTimer = Timer.periodic(
      const Duration(milliseconds: 2500),
      (_) {
        if (!mounted ||
            _isUserDragging ||
            !_pageController.hasClients ||
            MediaQuery.disableAnimationsOf(context)) {
          return;
        }
        final nextPage = (_currentIndex + 1) % 3;
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeInOutCubic,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final slides = <_PromoSlideData>[
      _PromoSlideData(
        title: 'FREE CAMPUS DROP',
        subtitle: 'Orders above ₹150 delivered free to APJ, SAC & 10+ spots',
        ctaLabel: 'Order Now →',
        assetBannerPath: 'assets/images/banner_free_drop.png',
        colors: const [Color(0xFF0B3D22), Color(0xFF166534), Color(0xFF15803D)],
        badgeIcon: Icons.electric_moped_rounded,
        packshots: const [
          _PackshotSpec(
            assetPath: 'assets/images/amul_kool.png',
            imageUrl:
                'https://images.unsplash.com/photo-1619898804188-e7bad4bd2127?auto=format&fit=crop&w=300&q=80',
            fallbackIcon: Icons.local_drink_rounded,
            rotation: -0.10,
          ),
          _PackshotSpec(
            assetPath: 'assets/images/coca_cola.png',
            imageUrl:
                'https://images.unsplash.com/photo-1520568444554-4698653b539c?auto=format&fit=crop&w=300&q=80',
            fallbackIcon: Icons.sports_bar_rounded,
            rotation: 0.04,
          ),
          _PackshotSpec(
            assetPath: 'assets/images/maggi_noodles.png',
            imageUrl:
                'https://images.unsplash.com/photo-1774717530768-c6bec8a894eb?auto=format&fit=crop&w=300&q=80',
            fallbackIcon: Icons.ramen_dining_rounded,
            rotation: 0.12,
          ),
        ],
        onAction: widget.onFreeDropTap,
      ),
      _PromoSlideData(
        title: 'WINTER CAMPUS CRAVINGS',
        subtitle: 'Hot Masala Chai + Steaming Maggi Combo • Ready in 6 mins',
        ctaLabel: 'Order Hot →',
        assetBannerPath: 'assets/images/banner_winter_cravings.png',
        colors: const [Color(0xFFB43C0A), Color(0xFFEA580C), Color(0xFFF59E0B)],
        badgeIcon: Icons.local_fire_department_rounded,
        packshots: const [
          _PackshotSpec(
            assetPath: null,
            imageUrl:
                'https://images.unsplash.com/photo-1792143663827-c77f1c1f2d71?auto=format&fit=crop&w=300&q=80',
            fallbackIcon: Icons.emoji_food_beverage_rounded,
            rotation: -0.08,
          ),
          _PackshotSpec(
            assetPath: 'assets/images/maggi_noodles.png',
            imageUrl:
                'https://images.unsplash.com/photo-1774717530768-c6bec8a894eb?auto=format&fit=crop&w=300&q=80',
            fallbackIcon: Icons.ramen_dining_rounded,
            rotation: 0.09,
          ),
        ],
        onAction: widget.onWinterComboTap,
      ),
      _PromoSlideData(
        title: 'CAMPUS FAVORITES',
        subtitle: 'Iced Cold Coffee & Grilled Cheese Sandwich • Combo at ₹75',
        ctaLabel: 'Get Combo →',
        assetBannerPath: 'assets/images/banner_trending.png',
        colors: const [Color(0xFF3A1E12), Color(0xFF5D311E), Color(0xFF7C442A)],
        badgeIcon: Icons.local_cafe_rounded,
        packshots: const [
          _PackshotSpec(
            assetPath: 'assets/images/cold_coffee.png',
            imageUrl:
                'https://images.unsplash.com/photo-1786783506850-eb8d9d583ee2?auto=format&fit=crop&w=300&q=80',
            fallbackIcon: Icons.coffee_rounded,
            rotation: -0.07,
          ),
          _PackshotSpec(
            assetPath: 'assets/images/veg_sandwich.png',
            imageUrl:
                'https://images.unsplash.com/photo-1750029485051-ba27b1cf667f?auto=format&fit=crop&w=300&q=80',
            fallbackIcon: Icons.lunch_dining_rounded,
            rotation: 0.08,
          ),
        ],
        onAction: widget.onTrendingTap,
      ),
    ];

    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return SizedBox(
      height: 146,
      child: Stack(
        children: [
          NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification is ScrollStartNotification &&
                  notification.dragDetails != null) {
                _isUserDragging = true;
              } else if (notification is ScrollEndNotification) {
                _isUserDragging = false;
              }
              return false;
            },
            child: PageView.builder(
              controller: _pageController,
              padEnds: false,
              itemCount: slides.length,
              onPageChanged: (index) {
                setState(() => _currentIndex = index);
              },
              itemBuilder: (context, index) {
                return Padding(
                  padding: EdgeInsets.only(
                    left: index == 0 ? 16 : 0,
                    right: index == slides.length - 1 ? 16 : 10,
                  ),
                  child: _PromoSlideCard(data: slides[index]),
                );
              },
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 8,
            child: IgnorePointer(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List<Widget>.generate(slides.length, (index) {
                  final isActive = index == _currentIndex;
                  return AnimatedContainer(
                    duration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 220),
                    margin: const EdgeInsets.symmetric(horizontal: 2.5),
                    width: isActive ? 16 : 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: isActive
                          ? Colors.white
                          : Colors.white.withAlpha(115),
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusPill,
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PackshotSpec {
  const _PackshotSpec({
    required this.assetPath,
    required this.imageUrl,
    required this.fallbackIcon,
    required this.rotation,
  });

  final String? assetPath;
  final String imageUrl;
  final IconData fallbackIcon;
  final double rotation;
}

class _PromoSlideData {
  const _PromoSlideData({
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.assetBannerPath,
    required this.colors,
    required this.badgeIcon,
    required this.packshots,
    required this.onAction,
  });

  final String title;
  final String subtitle;
  final String ctaLabel;
  final String assetBannerPath;
  final List<Color> colors;
  final IconData badgeIcon;
  final List<_PackshotSpec> packshots;
  final VoidCallback onAction;
}

class _PromoSlideCard extends StatelessWidget {
  const _PromoSlideCard({required this.data});

  final _PromoSlideData data;

  @override
  Widget build(BuildContext context) {
    final fallbackBanner = Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: data.colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          // Soft ambient highlight arc matching the reference banners
          Positioned(
            right: -28,
            top: -26,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Colors.white.withAlpha(38),
                    Colors.white.withAlpha(0),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        data.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.heading(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        data.subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body(
                          fontSize: 11.5,
                          height: 1.2,
                          color: Colors.white.withAlpha(225),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Material(
                        color: Colors.white,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusPill),
                        child: InkWell(
                          onTap: data.onAction,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusPill),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 13,
                              vertical: 6,
                            ),
                            child: Text(
                              data.ctaLabel,
                              style: AppTypography.heading(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.inkBlack,
                                letterSpacing: -0.1,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _PackshotCluster(
                  packshots: data.packshots,
                  badgeIcon: data.badgeIcon,
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: data.onAction,
          child: Image.asset(
            data.assetBannerPath,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (context, error, stackTrace) => fallbackBanner,
          ),
        ),
      ),
    );
  }
}

class _PackshotCluster extends StatelessWidget {
  const _PackshotCluster({
    required this.packshots,
    required this.badgeIcon,
  });

  final List<_PackshotSpec> packshots;
  final IconData badgeIcon;

  @override
  Widget build(BuildContext context) {
    final count = packshots.length;
    final width = count >= 3 ? 114.0 : 94.0;

    return SizedBox(
      width: width,
      height: 92,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            bottom: 4,
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(36),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withAlpha(70)),
              ),
              child: Icon(
                badgeIcon,
                size: 16,
                color: Colors.white,
              ),
            ),
          ),
          for (var i = 0; i < count; i++)
            Positioned(
              right: (count - 1 - i) * 24.0,
              bottom: i == 1 ? 10 : 4,
              child: Transform.rotate(
                angle: packshots[i].rotation * math.pi * 0.4,
                child: Container(
                  width: 48,
                  height: 62,
                  decoration: BoxDecoration(
                    color: AppColors.canvas,
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x33000000),
                        blurRadius: 8,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _buildPackshotImage(packshots[i]),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPackshotImage(_PackshotSpec spec) {
    Widget networkWidget() {
      return Image.network(
        spec.imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: AppColors.coolGrey,
            child: Icon(
              spec.fallbackIcon,
              size: 22,
              color: AppColors.inkBlack,
            ),
          );
        },
      );
    }

    if (spec.assetPath != null) {
      return Image.asset(
        spec.assetPath!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => networkWidget(),
      );
    }
    return networkWidget();
  }
}
