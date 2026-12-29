import 'package:material_ui/material_ui.dart';

import '../data/multi_day_guide_catalog.dart';
import '../models/multi_day_models.dart';
import '../utils/multi_day_formatters.dart';
import 'location_service.dart';
import 'smart_loop_service.dart';

class MultiActiveTransportMeta {
  final FuntaTransportKey key;
  final String headerLabel;
  final String costSubtitle;
  final String costLabel;
  final String connectorLabel;
  final IconData icon;
  final double timeMultiplier;
  final bool useParkingMonogram;

  const MultiActiveTransportMeta({
    required this.key,
    required this.headerLabel,
    required this.costSubtitle,
    required this.costLabel,
    required this.connectorLabel,
    required this.icon,
    required this.timeMultiplier,
    this.useParkingMonogram = false,
  });
}

const Map<FuntaTransportKey, MultiActiveTransportMeta>
    kMultiActiveTransportMeta = {
  FuntaTransportKey.transit: MultiActiveTransportMeta(
    key: FuntaTransportKey.transit,
    headerLabel: 'Transit',
    costSubtitle: 'Entry tickets + public transit',
    costLabel: 'Public Transit',
    connectorLabel: 'Public Transit',
    icon: Icons.directions_transit_rounded,
    timeMultiplier: 1.0,
  ),
  FuntaTransportKey.driving: MultiActiveTransportMeta(
    key: FuntaTransportKey.driving,
    headerLabel: 'Driving',
    costSubtitle: 'Entry tickets + est. parking',
    costLabel: 'Parking',
    connectorLabel: 'Private Car / Driving',
    icon: Icons.directions_car_rounded,
    timeMultiplier: 0.85,
    useParkingMonogram: true,
  ),
  FuntaTransportKey.walking: MultiActiveTransportMeta(
    key: FuntaTransportKey.walking,
    headerLabel: 'Walking',
    costSubtitle: 'Entry tickets · Free on foot',
    costLabel: 'Walking',
    connectorLabel: 'Walking',
    icon: Icons.directions_walk_rounded,
    timeMultiplier: 2.5,
  ),
  FuntaTransportKey.cycling: MultiActiveTransportMeta(
    key: FuntaTransportKey.cycling,
    headerLabel: 'Cycling',
    costSubtitle: 'Entry tickets · Free by bike',
    costLabel: 'Cycling',
    connectorLabel: 'Cycling',
    icon: Icons.directions_bike_rounded,
    timeMultiplier: 1.5,
  ),
};

/// Pure transport metadata, live schedule, leg duration, distance/transit
/// recalculation, and day cost calculation helpers extracted from
/// `ActiveMultiDayTripScreen`.
class ActiveMultiDayTripService {
  const ActiveMultiDayTripService._();

  static MultiActiveTransportMeta getTransportMeta(String mode) {
    return kMultiActiveTransportMeta[resolveMultiDayTransportKey(mode)]!;
  }

  static int scaleLegMinutes(int baseMins, double multiplier) =>
      (baseMins * multiplier).round().clamp(4, 180);

  static int legMinutesForLeg({
    required ActiveTripDayPlan plan,
    required int legIdx,
    required bool isReturn,
    required String city,
    required String hotel,
    required String transport,
    required MultiActiveTransportMeta transportMeta,
    required bool isCustomTrip,
  }) {
    if (SmartLoopService.isJakartaContext(city: city) || plan.stops.isEmpty) {
      final modeKey = transportMeta.key;
      if (isReturn) {
        return switch (modeKey) {
          FuntaTransportKey.walking => 31,
          FuntaTransportKey.cycling => 18,
          FuntaTransportKey.transit => 14,
          FuntaTransportKey.driving => 12,
        };
      }
      final baseLegMins =
          (plan.transitMin ~/ (plan.stops.length + 1)).clamp(7, 90);
      if (isCustomTrip && plan.day == 1 && plan.stops.length == 4) {
        return switch (modeKey) {
          FuntaTransportKey.walking => 20,
          FuntaTransportKey.cycling => 12,
          FuntaTransportKey.transit => 9,
          FuntaTransportKey.driving => 8,
        };
      }
      return scaleLegMinutes(baseLegMins, transportMeta.timeMultiplier);
    }
    final origin = SmartLoopService.resolveOriginCoords(hotel, city);
    final fromCoord = legIdx <= 0
        ? origin
        : SmartLoopService.resolveStopCoords(
            plan.stops[legIdx - 1].id,
            area: plan.stops[legIdx - 1].area,
            city: city,
          );
    final toCoord = isReturn
        ? origin
        : SmartLoopService.resolveStopCoords(
            plan.stops[legIdx].id,
            area: plan.stops[legIdx].area,
            city: city,
          );
    final km = FuntaLocationService.haversineDistanceKm(
          fromCoord.lat,
          fromCoord.lng,
          toCoord.lat,
          toCoord.lng,
        ) *
        1.28;
    final speed = SmartLoopService.speedKmhForMode(transport);
    return ((km / speed) * 60).round().clamp(5, 180);
  }

  static SmartDaySchedule computeLiveDaySchedule({
    required ActiveTripDayPlan plan,
    required String city,
    required String hotel,
    required String transport,
    required String departureTime,
    required int delayMin,
    required int tripWeekday,
    required MultiActiveTransportMeta transportMeta,
    required bool isCustomTrip,
  }) {
    final origin = SmartLoopService.resolveOriginCoords(hotel, city);
    final baseDep = SmartLoopService.parseTimeMinutes(departureTime) ?? (8 * 60);
    final effDep = (baseDep + delayMin).clamp(5 * 60, 22 * 60);
    final legOverrides = <int>[
      for (int i = 0; i < plan.stops.length; i++)
        legMinutesForLeg(
          plan: plan,
          legIdx: i,
          isReturn: false,
          city: city,
          hotel: hotel,
          transport: transport,
          transportMeta: transportMeta,
          isCustomTrip: isCustomTrip,
        ),
      legMinutesForLeg(
        plan: plan,
        legIdx: plan.stops.length,
        isReturn: true,
        city: city,
        hotel: hotel,
        transport: transport,
        transportMeta: transportMeta,
        isCustomTrip: isCustomTrip,
      ),
    ];
    return SmartLoopService.buildOpeningAwareSchedule(
      origin: origin,
      orderedStops: plan.stops
          .map(
            (s) => (
              id: s.id,
              name: s.name,
              coord: SmartLoopService.resolveStopCoords(
                s.id,
                area: s.area,
                city: city,
              ),
              hours: s.hours,
              durationMin: s.durationMin,
            ),
          )
          .toList(),
      travelMode: transport,
      departureMin: effDep,
      legMinsOverride: legOverrides,
      allowAutoShiftDeparture: false,
      tripWeekday: tripWeekday,
      includeLunchBreak: true,
    );
  }

  static ({double distKm, int transitMin}) recalcDayMetrics({
    required List<ActiveTripStop> stops,
    required String city,
    required String hotel,
    required String transport,
    required String departureTime,
  }) {
    if (stops.isEmpty) return (distKm: 0.0, transitMin: 0);
    final origin = SmartLoopService.resolveOriginCoords(hotel, city);
    final coords = stops
        .map(
          (s) => SmartLoopService.resolveStopCoords(
            s.id,
            area: s.area,
            city: city,
          ),
        )
        .toList();
    final depMin = SmartLoopService.parseTimeMinutes(departureTime) ?? (8 * 60);
    return SmartLoopService.estimateLoopMetrics(
      origin: origin,
      coords: coords,
      travelMode: transport,
      departureMin: depMin,
    );
  }

  static ({int tickets, int transit, int total}) calcPlanCost({
    required ActiveTripDayPlan plan,
    required String city,
    required String hotel,
    required String transport,
    required FuntaTransportKey modeKey,
    required bool isCustomTrip,
  }) {
    int tickets = 0;
    int transit = 0;
    for (int i = 0; i < plan.stops.length; i++) {
      final s = plan.stops[i];
      tickets += MultiDayFormatters.parseRupiah(
        resolveMultiDayStopFee(s.id, isCustomTrip: isCustomTrip),
      );
      if (modeKey == FuntaTransportKey.transit) {
        final prev = i == 0 ? null : plan.stops[i - 1];
        final guide = resolveMultiDayTransitGuide(
          toId: s.id,
          fromId: prev?.id ?? 'hotel',
          fromName: prev?.name ?? hotel,
          toName: s.name,
          hotel: hotel,
          city: city,
          isCustomTrip: isCustomTrip,
        );
        transit += MultiDayFormatters.parseRupiah(guide.price);
      } else if (modeKey == FuntaTransportKey.driving) {
        transit += resolveMultiDayParkingFeeIdr(
          s.id,
          city: city,
          travelMode: transport,
        );
      }
    }
    if (modeKey == FuntaTransportKey.transit && plan.stops.isNotEmpty) {
      final last = plan.stops.last;
      final returnGuide = resolveMultiDayTransitGuide(
        toId: 'return',
        fromId: last.id,
        fromName: last.name,
        toName: hotel,
        hotel: hotel,
        city: city,
        isCustomTrip: isCustomTrip,
      );
      transit += MultiDayFormatters.parseRupiah(returnGuide.price);
    }
    return (tickets: tickets, transit: transit, total: tickets + transit);
  }
}
