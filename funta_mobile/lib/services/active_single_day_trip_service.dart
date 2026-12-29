import '../data/active_single_day_trip_data.dart';
import 'location_service.dart';
import 'smart_loop_service.dart';

/// Pure transport resolution, formatting, scheduling, distance recalculation,
/// transit guide, and cost calculation helpers extracted from
/// `ActiveSingleDayTripScreen`.
class ActiveSingleDayTripService {
  const ActiveSingleDayTripService._();

  static ActiveTransportKey resolveActiveTransport(String mode) {
    final m = mode.trim().toLowerCase();
    if (m.contains('walk') || m.contains('foot') || m.contains('jalan')) {
      return ActiveTransportKey.walking;
    }
    if (m.contains('cycl') ||
        m.contains('bike') ||
        m.contains('bicycle') ||
        m.contains('sepeda')) {
      return ActiveTransportKey.cycling;
    }
    if (m.contains('car') ||
        m.contains('drive') ||
        m.contains('driv') ||
        m.contains('rental') ||
        m.contains('mobil')) {
      return ActiveTransportKey.driving;
    }
    return ActiveTransportKey.transit;
  }

  static String legTimeForMode({
    required ActiveTransportKey modeKey,
    required String stopKey,
    required int baseMinutes,
  }) {
    switch (modeKey) {
      case ActiveTransportKey.walking:
        return '${(baseMinutes * 2.2).round()} min';
      case ActiveTransportKey.cycling:
        return '${(baseMinutes * 1.33).round()} min';
      case ActiveTransportKey.driving:
        final mapped = kDrivingLegMinutes[stopKey];
        return '${mapped ?? (baseMinutes * 0.9).round()} min';
      case ActiveTransportKey.transit:
        return '$baseMinutes min';
    }
  }

  static int extractMinuteValue(String transitStr) {
    final match = RegExp(r'(\d+)').firstMatch(transitStr);
    return int.tryParse(match?.group(1) ?? '') ?? 10;
  }

  static int parseIdr(String? value) {
    if (value == null || RegExp(r'free', caseSensitive: false).hasMatch(value)) {
      return 0;
    }
    final digits = value.replaceAll(RegExp(r'[^\d]'), '');
    return digits.isEmpty ? 0 : (int.tryParse(digits) ?? 0);
  }

  static String formatIdr(int amount) {
    if (amount <= 0) return 'Free';
    final s = amount.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final posFromRight = s.length - i;
      buf.write(s[i]);
      if (posFromRight > 1 && posFromRight % 3 == 1) {
        buf.write('.');
      }
    }
    return 'Rp $buf';
  }

  static int parseDurationMin(String raw) {
    final s = raw.trim().toLowerCase();
    int total = 0;
    final hMatch = RegExp(r'(\d+)\s*h').firstMatch(s);
    final mMatch = RegExp(r'(\d+)\s*m').firstMatch(s);
    if (hMatch != null) total += (int.tryParse(hMatch.group(1)!) ?? 0) * 60;
    if (mMatch != null) total += int.tryParse(mMatch.group(1)!) ?? 0;
    if (total > 0) return total.clamp(20, 360);
    final numOnly = RegExp(r'(\d+)').firstMatch(s);
    if (numOnly != null) {
      final n = int.tryParse(numOnly.group(1)!) ?? 75;
      return (s.contains('hour') || s.contains('jam') || n <= 6) ? n * 60 : n;
    }
    return 75;
  }

  static String stopFee(SingleDayStopItem stop) {
    final guideKey = stop.guideKey ?? stop.id;
    final curated = kSingleStopFees[guideKey] ?? kSingleStopFees[stop.id];
    if (curated != null) return curated;
    return SmartLoopService.formattedTicketFeeForStop(stop.id);
  }

  static SingleTransitGuide guideForLeg({
    required List<SingleDayStopItem> activeStops,
    required int legIdx,
    required bool isReturn,
    required String city,
    required String hotel,
  }) {
    final isJakarta = SmartLoopService.isJakartaContext(city: city);
    if (isReturn) {
      final fromStop = activeStops.isNotEmpty ? activeStops.last : null;
      if (isJakarta) {
        return kSingleTransitGuides['return']!;
      }
      final dynamicGuide = SmartLoopService.cityDetailedTransitGuide(
        fromId: fromStop?.id ?? 'return',
        toId: 'hotel',
        fromName: fromStop?.name ?? 'Last Stop',
        toName: hotel,
        city: city,
      );
      return SingleTransitGuide(
        how: dynamicGuide.how,
        price: dynamicGuide.price,
        transferNote: dynamicGuide.transferNote,
        rides: dynamicGuide.rides
            ?.map((r) =>
                SingleTransitRide(line: r.line, route: r.route, fare: r.fare))
            .toList(),
      );
    }

    final stop = activeStops[legIdx];
    final guideKey = stop.guideKey ?? stop.id;
    if (isJakarta && kSingleTransitGuides.containsKey(guideKey)) {
      return kSingleTransitGuides[guideKey]!;
    }
    final fromStop = legIdx > 0 ? activeStops[legIdx - 1] : null;
    final dynamicGuide = SmartLoopService.cityDetailedTransitGuide(
      fromId: fromStop?.id ?? 'hotel',
      toId: stop.id,
      fromName: fromStop?.name ?? hotel,
      toName: stop.name,
      city: city,
    );
    return SingleTransitGuide(
      how: dynamicGuide.how,
      price: dynamicGuide.price,
      transferNote: dynamicGuide.transferNote,
      rides: dynamicGuide.rides
          ?.map((r) =>
              SingleTransitRide(line: r.line, route: r.route, fare: r.fare))
          .toList(),
    );
  }

  static String legTimeForStop({
    required List<SingleDayStopItem> activeStops,
    required int legIdx,
    required bool isReturn,
    required String city,
    required String hotel,
    required String transport,
    required ActiveTransportKey modeKey,
  }) {
    final isJakarta = SmartLoopService.isJakartaContext(city: city);
    if (isJakarta) {
      final stopKey = isReturn
          ? 'return'
          : (activeStops[legIdx].guideKey ?? activeStops[legIdx].id);
      return legTimeForMode(
        modeKey: modeKey,
        stopKey: stopKey,
        baseMinutes: isReturn
            ? 15
            : (modeKey == ActiveTransportKey.transit
                ? extractMinuteValue(activeStops[legIdx].transit)
                : (legIdx % 2 == 0 ? 10 : 15)),
      );
    }
    final origin = SmartLoopService.resolveOriginCoords(hotel, city);
    final fromCoord = legIdx <= 0
        ? origin
        : SmartLoopService.resolveStopCoords(
            activeStops[legIdx - 1].id,
            area: activeStops[legIdx - 1].area,
            city: city,
          );
    final toCoord = isReturn
        ? origin
        : SmartLoopService.resolveStopCoords(
            activeStops[legIdx].id,
            area: activeStops[legIdx].area,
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
    final mins = ((km / speed) * 60).round().clamp(5, 180);
    return '$mins min';
  }

  static SmartDaySchedule computeLiveSchedule({
    required List<SingleDayStopItem> activeStops,
    required String city,
    required String hotel,
    required String transport,
    required String departureTime,
    required int delayMin,
    required ActiveTransportKey modeKey,
    required int effectiveWeekday,
  }) {
    final origin = SmartLoopService.resolveOriginCoords(hotel, city);
    final baseDep = SmartLoopService.parseTimeMinutes(departureTime) ?? (8 * 60);
    final effDep = (baseDep + delayMin).clamp(5 * 60, 22 * 60);
    final legOverrides = <int>[
      for (int i = 0; i < activeStops.length; i++)
        extractMinuteValue(
          legTimeForStop(
            activeStops: activeStops,
            legIdx: i,
            isReturn: false,
            city: city,
            hotel: hotel,
            transport: transport,
            modeKey: modeKey,
          ),
        ),
      extractMinuteValue(
        legTimeForStop(
          activeStops: activeStops,
          legIdx: activeStops.length,
          isReturn: true,
          city: city,
          hotel: hotel,
          transport: transport,
          modeKey: modeKey,
        ),
      ),
    ];
    return SmartLoopService.buildOpeningAwareSchedule(
      origin: origin,
      orderedStops: activeStops
          .map(
            (s) => (
              id: s.id,
              name: s.name,
              coord: SmartLoopService.resolveStopCoords(
                s.guideKey ?? s.id,
                area: s.area,
                city: city,
              ),
              hours: s.openHours,
              durationMin: parseDurationMin(s.duration),
            ),
          )
          .toList(),
      travelMode: transport,
      departureMin: effDep,
      legMinsOverride: legOverrides,
      allowAutoShiftDeparture: false,
      tripWeekday: effectiveWeekday,
      includeLunchBreak: true,
    );
  }

  static String recalcDistLabel({
    required List<SingleDayStopItem> stops,
    required String city,
    required String hotel,
    required String transport,
    required String departureTime,
  }) {
    if (stops.isEmpty) return '0.0 km';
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
    final metrics = SmartLoopService.estimateLoopMetrics(
      origin: origin,
      coords: coords,
      travelMode: transport,
      departureMin: depMin,
    );
    return '${metrics.distKm.toStringAsFixed(1)} km';
  }

  static ({int tickets, int transport, int total}) calcCost({
    required List<SingleDayStopItem> activeStops,
    required String city,
    required String hotel,
    required String transport,
    required ActiveTransportKey modeKey,
  }) {
    int tickets = 0;
    int transportCost = 0;
    for (int i = 0; i < activeStops.length; i++) {
      final stop = activeStops[i];
      final guideKey = stop.guideKey ?? stop.id;
      tickets += parseIdr(stopFee(stop));
      switch (modeKey) {
        case ActiveTransportKey.transit:
          final guide = guideForLeg(
            activeStops: activeStops,
            legIdx: i,
            isReturn: false,
            city: city,
            hotel: hotel,
          );
          transportCost += parseIdr(guide.price);
          break;
        case ActiveTransportKey.driving:
          transportCost += kDrivingParkingFees[guideKey] ??
              SmartLoopService.parkingFeeIdrForStop(
                stop.id,
                city: city,
                travelMode: transport,
              );
          break;
        case ActiveTransportKey.cycling:
        case ActiveTransportKey.walking:
          break;
      }
    }
    if (modeKey == ActiveTransportKey.transit) {
      transportCost += parseIdr(
        guideForLeg(
          activeStops: activeStops,
          legIdx: activeStops.length,
          isReturn: true,
          city: city,
          hotel: hotel,
        ).price,
      );
    }
    return (
      tickets: tickets,
      transport: transportCost,
      total: tickets + transportCost,
    );
  }
}
