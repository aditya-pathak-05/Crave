import 'dart:math' as math;

import 'package:flutter/foundation.dart';

/// How the student wants to receive their campus order.
enum FulfillmentMode { drop, pickup }

/// Campus zone grouping matching the NSUT campus map layout.
enum CampusZone {
  academic('Academic & Central'),
  lawns('Lawns & Grounds'),
  hostels('Hostels'),
  gates('Gates & Facilities');

  const CampusZone(this.label);
  final String label;
}

/// Real NSUT campus landmark mapped from the uploaded campus plan.
///
/// Normalized coordinates ([mapX], [mapY] in `0.0..1.0`) let CRAVE estimate
/// realistic walk/drop ETAs relative to whichever outlet is selected and render
/// subtle pins on the campus map preview inside the drop-spot sheet.
@immutable
class DropSpot {
  const DropSpot({
    required this.code,
    required this.label,
    required this.zone,
    required this.mapX,
    required this.mapY,
    this.subtitle,
  });

  final String code;
  final String label;
  final CampusZone zone;
  final double mapX;
  final double mapY;
  final String? subtitle;

  /// Approximate extra delivery minutes from an outlet at ([fromX], [fromY]).
  int extraMinutesFrom(double fromX, double fromY) {
    final dx = mapX - fromX;
    final dy = mapY - fromY;
    final distance = math.sqrt((dx * dx) + (dy * dy));
    // Campus-calibrated sample estimate: 1 min right next door, up to ~7 min end-to-end.
    return (1 + (distance * 8.5)).round().clamp(1, 7);
  }

  /// Outlet positions derived directly from the uploaded NSUT campus plan.
  static const Map<String, (double, double)> outletCoords =
      <String, (double, double)>{
        'nescafe': (0.29, 0.72), // Nesci Lawns I / II
        'safal': (0.31, 0.37), // Safal (west of Mother Dairy & APJ)
        'main_canteen': (0.46, 0.44), // Student Centre
      };

  static const List<DropSpot> campusSpots = <DropSpot>[
    // Academic & Central
    DropSpot(
      code: 'APJ',
      label: 'APJ Complex',
      subtitle: 'Beside Mother Dairy & Stationery',
      zone: CampusZone.academic,
      mapX: 0.46,
      mapY: 0.37,
    ),
    DropSpot(
      code: 'SC',
      label: 'Student Centre',
      subtitle: 'Main Canteen hub',
      zone: CampusZone.academic,
      mapX: 0.46,
      mapY: 0.44,
    ),
    DropSpot(
      code: 'Smart',
      label: 'Smart Block',
      subtitle: 'Near Music Room',
      zone: CampusZone.academic,
      mapX: 0.53,
      mapY: 0.44,
    ),
    DropSpot(
      code: 'Lib',
      label: 'Library',
      subtitle: 'South-east academic lane',
      zone: CampusZone.academic,
      mapX: 0.67,
      mapY: 0.65,
    ),
    DropSpot(
      code: 'SAC',
      label: 'SAC',
      subtitle: 'Student Activity Centre',
      zone: CampusZone.academic,
      mapX: 0.68,
      mapY: 0.71,
    ),
    DropSpot(
      code: 'F-Tech',
      label: 'F-Tech Block',
      subtitle: 'Below Clinic',
      zone: CampusZone.academic,
      mapX: 0.68,
      mapY: 0.57,
    ),
    DropSpot(
      code: 'Admin',
      label: 'Admin Block',
      subtitle: 'Opposite Nesci Lawns I',
      zone: CampusZone.academic,
      mapX: 0.41,
      mapY: 0.71,
    ),
    DropSpot(
      code: 'Blk 4',
      label: 'Block 4',
      subtitle: 'South academic court',
      zone: CampusZone.academic,
      mapX: 0.48,
      mapY: 0.80,
    ),
    DropSpot(
      code: 'Blk 5',
      label: 'Block 5',
      subtitle: 'Near TNP Park',
      zone: CampusZone.academic,
      mapX: 0.59,
      mapY: 0.80,
    ),
    DropSpot(
      code: 'Blk 6',
      label: 'Block 6',
      subtitle: 'Fountain courtyard',
      zone: CampusZone.academic,
      mapX: 0.53,
      mapY: 0.70,
    ),
    DropSpot(
      code: 'Design',
      label: 'Design Block',
      subtitle: 'North-west wing',
      zone: CampusZone.academic,
      mapX: 0.25,
      mapY: 0.11,
    ),

    // Lawns & Grounds
    DropSpot(
      code: 'Nesci I',
      label: 'Nesci Lawns I',
      subtitle: 'Near Admin & Nescafé',
      zone: CampusZone.lawns,
      mapX: 0.30,
      mapY: 0.68,
    ),
    DropSpot(
      code: 'Nesci II',
      label: 'Nesci Lawns II',
      subtitle: 'Near Main Gate',
      zone: CampusZone.lawns,
      mapX: 0.32,
      mapY: 0.81,
    ),
    DropSpot(
      code: 'Amul',
      label: 'Amul Ground',
      subtitle: 'Below Safal & Mother Dairy',
      zone: CampusZone.lawns,
      mapX: 0.37,
      mapY: 0.48,
    ),
    DropSpot(
      code: 'Moksha',
      label: 'Moksha Ground',
      subtitle: 'Central circular lawn',
      zone: CampusZone.lawns,
      mapX: 0.47,
      mapY: 0.58,
    ),
    DropSpot(
      code: 'TNP',
      label: 'TNP Park',
      subtitle: 'Near Block 5 & TNP office',
      zone: CampusZone.lawns,
      mapX: 0.62,
      mapY: 0.87,
    ),
    DropSpot(
      code: 'Sports',
      label: 'Sports Ground',
      subtitle: 'East side fields',
      zone: CampusZone.lawns,
      mapX: 0.81,
      mapY: 0.81,
    ),

    // Hostels
    DropSpot(
      code: 'Boys',
      label: 'Boys Hostels',
      subtitle: 'North hostel cluster',
      zone: CampusZone.hostels,
      mapX: 0.35,
      mapY: 0.23,
    ),
    DropSpot(
      code: 'JC Bose',
      label: 'JC Bose Hostel',
      subtitle: 'North-central road',
      zone: CampusZone.hostels,
      mapX: 0.40,
      mapY: 0.12,
    ),
    DropSpot(
      code: 'Kaveri',
      label: 'Kaveri Hostel',
      subtitle: 'Near Mandir oval',
      zone: CampusZone.hostels,
      mapX: 0.56,
      mapY: 0.12,
    ),
    DropSpot(
      code: 'Alaknanda',
      label: 'Alaknanda Hostel',
      subtitle: 'South-east hostel',
      zone: CampusZone.hostels,
      mapX: 0.66,
      mapY: 0.92,
    ),
    DropSpot(
      code: 'Saraswati',
      label: 'Saraswati Hostel',
      subtitle: 'South-east corner',
      zone: CampusZone.hostels,
      mapX: 0.67,
      mapY: 0.96,
    ),

    // Gates & Facilities
    DropSpot(
      code: 'Main Gate',
      label: 'Main Gate',
      subtitle: 'South-west campus entry',
      zone: CampusZone.gates,
      mapX: 0.24,
      mapY: 0.86,
    ),
    DropSpot(
      code: 'N. Gate',
      label: 'North Gate',
      subtitle: 'Near Design Block',
      zone: CampusZone.gates,
      mapX: 0.16,
      mapY: 0.25,
    ),
    DropSpot(
      code: 'Clinic',
      label: 'Campus Clinic',
      subtitle: 'East of Moksha Ground',
      zone: CampusZone.gates,
      mapX: 0.65,
      mapY: 0.50,
    ),
    DropSpot(
      code: 'Mandir',
      label: 'Mandir',
      subtitle: 'North-east lawn road',
      zone: CampusZone.gates,
      mapX: 0.66,
      mapY: 0.29,
    ),
    DropSpot(
      code: 'Guest',
      label: 'Guest House',
      subtitle: 'Near Hydroponics Facility',
      zone: CampusZone.gates,
      mapX: 0.50,
      mapY: 0.90,
    ),
  ];
}
