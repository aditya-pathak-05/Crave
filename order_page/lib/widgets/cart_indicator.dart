import 'package:material_ui/material_ui.dart';

import '../models/fulfillment_mode.dart';
import '../theme/app_colors.dart';

/// Persistent floating dark cart bar with smart campus-drop progress meter.
///
/// NOTE: Only exposes item count, subtotal, and the `View Cart` integration
/// callback. The dedicated Cart page itself belongs to another developer.
class PersistentCartIndicator extends StatelessWidget {
  const PersistentCartIndicator({
    super.key,
    required this.itemCount,
    required this.subtotalInr,
    required this.outletCount,
    required this.fulfillmentMode,
    required this.pickupOutletName,
    required this.pickupEtaMinutes,
    required this.onViewCart,
    this.freeDropThresholdInr = 150,
  });

  final int itemCount;
  final int subtotalInr;
  final int outletCount;
  final FulfillmentMode fulfillmentMode;
  final String pickupOutletName;
  final int? pickupEtaMinutes;
  final VoidCallback onViewCart;
  final int freeDropThresholdInr;

  @override
  Widget build(BuildContext context) {
    final visible = itemCount > 0;
    final isDrop = fulfillmentMode == FulfillmentMode.drop;
    final remaining = (freeDropThresholdInr - subtotalInr).clamp(
      0,
      freeDropThresholdInr,
    );
    final progress = (subtotalInr / freeDropThresholdInr).clamp(0.0, 1.0);
    final textTheme = Theme.of(context).textTheme;

    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedSlide(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        offset: visible ? Offset.zero : const Offset(0, 1.3),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: visible ? 1.0 : 0.0,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Material(
                color: AppColors.darkSurface,
                elevation: 10,
                shadowColor: AppColors.nearBlack.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  onTap: onViewCart,
                  borderRadius: BorderRadius.circular(18),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 11, 12, 11),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        // Smart top bar: free-drop progress OR pickup ETA note
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                isDrop
                                    ? (remaining > 0
                                          ? 'Add ₹$remaining more for FREE drop (sample)'
                                          : 'Free campus drop unlocked')
                                    : (pickupEtaMinutes != null
                                          ? 'Pickup at $pickupOutletName · ~$pickupEtaMinutes min'
                                          : 'Pickup at $pickupOutletName'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppColors.canvas.withValues(
                                    alpha: 0.88,
                                  ),
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            if (outletCount > 1)
                              Text(
                                '$outletCount outlets',
                                style: textTheme.labelSmall?.copyWith(
                                  color: AppColors.mutedTaupe,
                                  fontSize: 10.5,
                                ),
                              ),
                          ],
                        ),
                        if (isDrop) ...<Widget>[
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 4,
                              backgroundColor: AppColors.canvas.withValues(
                                alpha: 0.16,
                              ),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.mutedTaupe,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 9),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 180),
                                child: Align(
                                  key: ValueKey<String>(
                                    '${itemCount}_$subtotalInr',
                                  ),
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    '${itemCount == 1 ? '1 item' : '$itemCount items'}  ·  ₹$subtotalInr',
                                    style: textTheme.titleMedium?.copyWith(
                                      color: AppColors.canvas,
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 7.5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.burgundy,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Text(
                                    'View Cart',
                                    style: TextStyle(
                                      color: AppColors.canvas,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  SizedBox(width: 4),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 14,
                                    color: AppColors.canvas,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
