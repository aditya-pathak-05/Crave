import 'package:material_ui/material_ui.dart';

import '../../../models/canteen.dart';
import '../../../models/fulfillment_mode.dart';
import '../../../theme/app_colors.dart';

/// Interactive NSUT campus drop-spot & pickup-outlet picker bottom sheet.
///
/// Features:
/// - Search across all 27 mapped NSUT landmarks (APJ, Moksha, Hostels, Gates...)
/// - Zone filter tabs matching the uploaded NSUT campus plan
/// - Toggleable NSUT campus map preview with live outlet-to-drop pin overlay
/// - Distance-aware sample drop ETA calculated from the active outlet
class DropSpotSheet extends StatefulWidget {
  const DropSpotSheet({
    super.key,
    required this.mode,
    required this.activeOutlet,
    required this.outlets,
    required this.selectedDropSpot,
    required this.onSelectDropSpot,
    required this.onSelectOutlet,
  });

  final FulfillmentMode mode;
  final Canteen activeOutlet;
  final List<Canteen> outlets;
  final DropSpot selectedDropSpot;
  final ValueChanged<DropSpot> onSelectDropSpot;
  final ValueChanged<Canteen> onSelectOutlet;

  static Future<void> show(
    BuildContext context, {
    required FulfillmentMode mode,
    required Canteen activeOutlet,
    required List<Canteen> outlets,
    required DropSpot selectedDropSpot,
    required ValueChanged<DropSpot> onSelectDropSpot,
    required ValueChanged<Canteen> onSelectOutlet,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => DropSpotSheet(
        mode: mode,
        activeOutlet: activeOutlet,
        outlets: outlets,
        selectedDropSpot: selectedDropSpot,
        onSelectDropSpot: onSelectDropSpot,
        onSelectOutlet: onSelectOutlet,
      ),
    );
  }

  @override
  State<DropSpotSheet> createState() => _DropSpotSheetState();
}

class _DropSpotSheetState extends State<DropSpotSheet> {
  final TextEditingController _search = TextEditingController();
  CampusZone? _selectedZone;
  bool _showMap = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  (double, double) get _outletCoords =>
      DropSpot.outletCoords[widget.activeOutlet.id] ?? (0.46, 0.44);

  List<DropSpot> get _filteredSpots {
    final query = _search.text.trim().toLowerCase();
    return DropSpot.campusSpots
        .where((spot) {
          if (_selectedZone != null && spot.zone != _selectedZone) return false;
          if (query.isEmpty) return true;
          return spot.label.toLowerCase().contains(query) ||
              spot.code.toLowerCase().contains(query) ||
              (spot.subtitle?.toLowerCase().contains(query) ?? false) ||
              spot.zone.label.toLowerCase().contains(query);
        })
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final isDrop = widget.mode == FulfillmentMode.drop;
    final textTheme = Theme.of(context).textTheme;
    final spots = _filteredSpots;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.84;

    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 520, maxHeight: maxHeight),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            16 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.hairline,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          isDrop ? 'NSUT Drop Spots' : 'Switch Pickup Outlet',
                          style: textTheme.titleLarge,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isDrop
                              ? 'ETA estimated from ${widget.activeOutlet.name} · sample campus plan'
                              : 'Walk up to the counter directly',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  if (isDrop)
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.burgundy,
                        backgroundColor: AppColors.burgundyTint,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () => setState(() => _showMap = !_showMap),
                      icon: Icon(
                        _showMap ? Icons.list_rounded : Icons.map_outlined,
                        size: 15,
                      ),
                      label: Text(
                        _showMap ? 'Hide map' : 'Map',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),

              if (isDrop) ...<Widget>[
                // Collapsible actual NSUT Campus Map preview with live pins
                AnimatedCrossFade(
                  duration: const Duration(milliseconds: 240),
                  crossFadeState: _showMap
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  firstChild: const SizedBox(width: double.infinity, height: 0),
                  secondChild: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: _NsutMapPreview(
                      outletName: widget.activeOutlet.name,
                      outletCoords: _outletCoords,
                      selectedSpot: widget.selectedDropSpot,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Compact search field
                Container(
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.warmWhite,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: <Widget>[
                      const SizedBox(width: 10),
                      const Icon(
                        Icons.search_rounded,
                        size: 18,
                        color: AppColors.mutedText,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _search,
                          onChanged: (_) => setState(() {}),
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppColors.nearBlack,
                          ),
                          decoration: const InputDecoration(
                            isDense: true,
                            border: InputBorder.none,
                            hintText: 'Search APJ, Moksha, Kaveri, Library...',
                          ),
                        ),
                      ),
                      if (_search.text.isNotEmpty)
                        IconButton(
                          padding: EdgeInsets.zero,
                          iconSize: 16,
                          onPressed: () {
                            _search.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Zone filter strip
                SizedBox(
                  height: 30,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: <Widget>[
                      _ZoneChip(
                        label: 'All (${DropSpot.campusSpots.length})',
                        selected: _selectedZone == null,
                        onTap: () => setState(() => _selectedZone = null),
                      ),
                      const SizedBox(width: 6),
                      ...CampusZone.values.map(
                        (zone) => Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: _ZoneChip(
                            label: zone.label,
                            selected: _selectedZone == zone,
                            onTap: () => setState(() => _selectedZone = zone),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                Flexible(
                  child: spots.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.symmetric(vertical: 28),
                          child: Center(
                            child: Text(
                              'No NSUT spot matches "${_search.text.trim()}"',
                              style: textTheme.bodySmall,
                            ),
                          ),
                        )
                      : ListView.separated(
                          shrinkWrap: true,
                          itemCount: spots.length,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final spot = spots[index];
                            final selected =
                                spot.code == widget.selectedDropSpot.code;
                            final (ox, oy) = _outletCoords;
                            final extraMin = spot.extraMinutesFrom(ox, oy);

                            return ListTile(
                              dense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 2,
                              ),
                              leading: Icon(
                                selected
                                    ? Icons.radio_button_checked_rounded
                                    : Icons.radio_button_off_rounded,
                                size: 20,
                                color: selected
                                    ? AppColors.burgundy
                                    : AppColors.mutedText,
                              ),
                              title: Text(
                                spot.label,
                                style: textTheme.titleSmall?.copyWith(
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                  color: selected
                                      ? AppColors.burgundy
                                      : AppColors.nearBlack,
                                ),
                              ),
                              subtitle: Text(
                                spot.subtitle ?? spot.zone.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  fontSize: 11.5,
                                ),
                              ),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3.5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.warmWhite,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '+$extraMin min',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: AppColors.earthBrown,
                                    fontSize: 10.5,
                                  ),
                                ),
                              ),
                              onTap: () {
                                widget.onSelectDropSpot(spot);
                                Navigator.of(context).pop();
                              },
                            );
                          },
                        ),
                ),
              ] else ...<Widget>[
                const SizedBox(height: 12),
                ...widget.outlets.map((outlet) {
                  final selected = outlet.id == widget.activeOutlet.id;
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                    leading: Icon(
                      selected
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      color: selected
                          ? AppColors.burgundy
                          : AppColors.mutedText,
                      size: 20,
                    ),
                    title: Text(
                      outlet.name,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      '${outlet.locationNote} · ${outlet.statusLabel}',
                      style: textTheme.bodySmall,
                    ),
                    trailing: Text(
                      outlet.waitLabel,
                      style: textTheme.bodySmall,
                    ),
                    onTap: () {
                      widget.onSelectOutlet(outlet);
                      Navigator.of(context).pop();
                    },
                  );
                }),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ZoneChip extends StatelessWidget {
  const _ZoneChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? AppColors.nearBlack : AppColors.warmWhite,
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? AppColors.canvas : AppColors.earthBrown,
          ),
        ),
      ),
    );
  }
}

class _NsutMapPreview extends StatelessWidget {
  const _NsutMapPreview({
    required this.outletName,
    required this.outletCoords,
    required this.selectedSpot,
  });

  final String outletName;
  final (double, double) outletCoords;
  final DropSpot selectedSpot;

  @override
  Widget build(BuildContext context) {
    final (ox, oy) = outletCoords;

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: AspectRatio(
        aspectRatio: 16 / 10,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            Image.asset(
              'assets/images/nsut_map.jpg',
              fit: BoxFit.cover,
              alignment: Alignment.center,
              errorBuilder: (_, _, _) => Container(
                color: AppColors.warmWhite,
                alignment: Alignment.center,
                child: const Text('NSUT campus plan preview'),
              ),
            ),
            CustomPaint(
              painter: _RoutePinPainter(
                outlet: Offset(ox, oy),
                drop: Offset(selectedSpot.mapX, selectedSpot.mapY),
              ),
            ),
            Positioned(
              left: 8,
              bottom: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.nearBlack.withValues(alpha: 0.84),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$outletName  →  ${selectedSpot.label}',
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.canvas,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoutePinPainter extends CustomPainter {
  const _RoutePinPainter({required this.outlet, required this.drop});

  final Offset outlet;
  final Offset drop;

  @override
  void paint(Canvas canvas, Size size) {
    final p1 = Offset(outlet.dx * size.width, outlet.dy * size.height);
    final p2 = Offset(drop.dx * size.width, drop.dy * size.height);

    // Subtle connecting dashed path between outlet and drop spot.
    final linePaint = Paint()
      ..color = AppColors.burgundy
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final totalDist = (p2 - p1).distance;
    if (totalDist > 2) {
      final dir = (p2 - p1) / totalDist;
      double travelled = 0;
      const dash = 5.0;
      const gap = 4.0;
      while (travelled < totalDist) {
        final start = p1 + dir * travelled;
        final end = p1 + dir * (travelled + dash).clamp(0, totalDist);
        canvas.drawLine(start, end, linePaint);
        travelled += dash + gap;
      }
    }

    // Outlet marker (near black)
    canvas.drawCircle(p1, 7, Paint()..color = AppColors.canvas);
    canvas.drawCircle(p1, 5, Paint()..color = AppColors.nearBlack);

    // Drop spot marker (burgundy)
    canvas.drawCircle(p2, 8.5, Paint()..color = AppColors.canvas);
    canvas.drawCircle(p2, 6, Paint()..color = AppColors.burgundy);
  }

  @override
  bool shouldRepaint(covariant _RoutePinPainter oldDelegate) =>
      oldDelegate.outlet != outlet || oldDelegate.drop != drop;
}
