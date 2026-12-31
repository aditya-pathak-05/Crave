import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';

class PromoBannerCarousel extends StatefulWidget {
  const PromoBannerCarousel({
    super.key,
    required this.onFreeDropTap,
    required this.onHotFoodTap,
    required this.onColdCoffeeTap,
  });

  final VoidCallback onFreeDropTap;
  final VoidCallback onHotFoodTap;
  final VoidCallback onColdCoffeeTap;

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
    _autoSlideTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted ||
          _isUserDragging ||
          !_pageController.hasClients ||
          !(ModalRoute.of(context)?.isCurrent ?? true) ||
          MediaQuery.disableAnimationsOf(context)) {
        return;
      }
      final nextPage = (_currentIndex + 1) % 3;
      _pageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final slides = <_PromoSlideData>[
      _PromoSlideData(
        title: 'FREE CAMPUS DROP',
        subtitle:
            'Orders above ₹150 dropped free at APJ, SAC, hostels and more',
        ctaLabel: 'Order Now →',
        colors: const [AppColors.promoDarkStart, AppColors.promoDarkEnd],
        badgeIcon: Icons.electric_moped_rounded,
        packshots: const [
          _PackshotSpec(
            assetPath: 'assets/images/food_fresh_juice.jpg',
            rotation: -0.10,
          ),
          _PackshotSpec(
            assetPath: 'assets/images/food_samosa.jpg',
            rotation: 0.04,
          ),
          _PackshotSpec(
            assetPath: 'assets/images/food_maggi.jpg',
            rotation: 0.12,
          ),
        ],
        onAction: widget.onFreeDropTap,
      ),
      _PromoSlideData(
        title: 'WINTER CRAVINGS',
        subtitle: 'Steaming Maggi, momos and rolls from the Main Canteen',
        ctaLabel: 'Order Hot →',
        colors: const [Color(0xFFB43C0A), Color(0xFFEA580C), Color(0xFFF59E0B)],
        badgeIcon: Icons.local_fire_department_rounded,
        packshots: const [
          _PackshotSpec(
            assetPath: 'assets/images/food_veg_momos.jpg',
            rotation: -0.08,
          ),
          _PackshotSpec(
            assetPath: 'assets/images/food_maggi.jpg',
            rotation: 0.09,
          ),
        ],
        onAction: widget.onHotFoodTap,
      ),
      _PromoSlideData(
        title: 'CAMPUS FAVORITES',
        subtitle: 'Cold coffee and café sandwiches from Nescafé',
        ctaLabel: 'See Drinks →',
        colors: const [Color(0xFF3A1E12), Color(0xFF5D311E), Color(0xFF7C442A)],
        badgeIcon: Icons.local_cafe_rounded,
        packshots: const [
          _PackshotSpec(
            assetPath: 'assets/images/food_cold_coffee.jpg',
            rotation: -0.07,
          ),
          _PackshotSpec(
            assetPath: 'assets/images/food_cafe_sandwich.jpg',
            rotation: 0.08,
          ),
        ],
        onAction: widget.onColdCoffeeTap,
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
                      borderRadius: BorderRadius.circular(999),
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
  const _PackshotSpec({required this.assetPath, required this.rotation});

  final String assetPath;
  final double rotation;
}

class _PromoSlideData {
  const _PromoSlideData({
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.colors,
    required this.badgeIcon,
    required this.packshots,
    required this.onAction,
  });

  final String title;
  final String subtitle;
  final String ctaLabel;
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
    final banner = Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: data.colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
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
                        borderRadius: BorderRadius.circular(999),
                        child: InkWell(
                          onTap: data.onAction,
                          borderRadius: BorderRadius.circular(999),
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
                                color: AppColors.ink,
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
      borderRadius: BorderRadius.circular(16),
      child: Material(
        color: Colors.transparent,
        child: InkWell(onTap: data.onAction, child: banner),
      ),
    );
  }
}

class _PackshotCluster extends StatelessWidget {
  const _PackshotCluster({required this.packshots, required this.badgeIcon});

  final List<_PackshotSpec> packshots;
  final IconData badgeIcon;

  @override
  Widget build(BuildContext context) {
    final count = packshots.length;
    final width = count >= 3 ? 130.0 : 106.0;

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
              child: Icon(badgeIcon, size: 16, color: Colors.white),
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
                  child: Image.asset(packshots[i].assetPath, fit: BoxFit.cover),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
