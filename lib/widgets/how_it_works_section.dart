import 'package:flutter/material.dart';

import '../models/store_models.dart';
import '../theme/app_theme.dart';

/// Shows the 3-step Campus Safal flow: Order, Pick Up / Pack, Campus Drop.
class HowItWorksSection extends StatelessWidget {
  const HowItWorksSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'How Campus Delivery Works',
          style: AppTypography.heading(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          'Fresh counter food and packaged snacks delivered to your campus spot.',
          style: AppTypography.body(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final isWide = constraints.maxWidth >= 680;
            const steps = <_StepData>[
              _StepData(
                stepNumber: '01',
                title: 'Order Live Stock',
                subtitle:
                    'Browse real-time Amul & Safal stock, customize hot snacks, and pick Drop or Pickup.',
                icon: Icons.touch_app_rounded,
                accent: AppColors.safalGreen,
                tint: AppColors.primaryGreenTint,
              ),
              _StepData(
                stepNumber: '02',
                title: 'Pick Up or Pack',
                subtitle:
                    'Packaged items have 0 min prep time. Fresh food is toasted or brewed hot to order.',
                icon: Icons.inventory_2_outlined,
                accent: AppColors.amber,
                tint: AppColors.warningAmberTint,
              ),
              _StepData(
                stepNumber: '03',
                title: 'Campus Drop',
                subtitle:
                    'Collect at the counter or meet Safal staff at APJ, SAC, Library & 10+ campus spots.',
                icon: Icons.delivery_dining_rounded,
                accent: AppColors.amulRed,
                tint: AppColors.accentRedTint,
              ),
            ];

            if (isWide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  for (var i = 0; i < steps.length; i++) ...<Widget>[
                    Expanded(child: _StepCard(data: steps[i])),
                    if (i < steps.length - 1) const SizedBox(width: 12),
                  ],
                ],
              );
            }

            return Column(
              children: <Widget>[
                for (var i = 0; i < steps.length; i++) ...<Widget>[
                  _StepCard(data: steps[i]),
                  if (i < steps.length - 1) const SizedBox(height: 10),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

class _StepData {
  const _StepData({
    required this.stepNumber,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.tint,
  });

  final String stepNumber;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final Color tint;
}

class _StepCard extends StatelessWidget {
  const _StepCard({required this.data});

  final _StepData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.coolGrey,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: data.tint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(data.icon, size: 22, color: data.accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'STEP ${data.stepNumber}',
                  style: AppTypography.heading(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: data.accent,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  data.title,
                  style: AppTypography.heading(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  data.subtitle,
                  style: AppTypography.body(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Clean landing page footer with store timings, drop spots, and quick navigation.
class LandingFooter extends StatelessWidget {
  const LandingFooter({
    super.key,
    required this.onNavigateShop,
    required this.onNavigateOrders,
    required this.onNavigateProfile,
  });

  final VoidCallback onNavigateShop;
  final VoidCallback onNavigateOrders;
  final VoidCallback onNavigateProfile;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.coolGrey,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.hairline),
      ),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final isWide = constraints.maxWidth >= 620;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (isWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(flex: 2, child: _brandColumn()),
                    const SizedBox(width: 24),
                    Expanded(child: _timingsColumn()),
                    const SizedBox(width: 24),
                    Expanded(child: _linksColumn()),
                  ],
                )
              else ...<Widget>[
                _brandColumn(),
                const SizedBox(height: 16),
                _timingsColumn(),
                const SizedBox(height: 16),
                _linksColumn(),
              ],
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Divider(height: 1, color: AppColors.hairline),
              ),
              Wrap(
                spacing: 12,
                runSpacing: 6,
                alignment: WrapAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    '© Campus Safal • NSUT Campus Amul & Safal Outlet',
                    style: AppTypography.body(
                      fontSize: 11.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                  Text(
                    '${CampusDropSpot.values.length} Drop Points • Free above ₹150',
                    style: AppTypography.body(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.safalGreen,
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _brandColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.amulRed,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Amul',
                style: AppTypography.heading(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Campus Safal',
              style: AppTypography.heading(fontSize: 16, fontWeight: FontWeight.w800),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Real-time counter inventory, packaged snacks, and hot beverages delivered across campus without queues.',
          style: AppTypography.body(
            fontSize: 12.5,
            color: AppColors.textSecondary,
            height: 1.45,
          ),
        ),
      ],
    );
  }

  Widget _timingsColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Outlet Hours',
          style: AppTypography.heading(fontSize: 13.5, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          '8:30 AM – 8:30 PM Daily',
          style: AppTypography.body(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: AppColors.inkBlack,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Near Student Activity Centre (SAC), NSUT',
          style: AppTypography.body(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _linksColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Quick Links',
          style: AppTypography.heading(fontSize: 13.5, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        _FooterLink(label: 'Shop Menu', onTap: onNavigateShop),
        _FooterLink(label: 'Live Orders', onTap: onNavigateOrders),
        _FooterLink(label: 'Student Profile', onTap: onNavigateProfile),
      ],
    );
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(
          label,
          style: AppTypography.body(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: AppColors.safalGreen,
          ),
        ),
      ),
    );
  }
}
