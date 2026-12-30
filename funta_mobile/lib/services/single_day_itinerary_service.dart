import 'package:material_ui/material_ui.dart';

import '../data/single_day_itinerary_data.dart';
import '../repositories/funta_api_repository.dart';
import '../screens/active_single_day_trip_screen.dart';
import '../screens/single_day_choose_destinations_screen.dart';
import '../screens/single_day_create_trip_screen.dart';
import '../screens/single_day_route_map_screen.dart';
import 'location_service.dart';
import 'smart_loop_service.dart';

class SingleDayHydratedRoute {
  final double? distanceKm;
  final int? transitMinutes;
  final List<int>? legMinutes;
  final String? smartTransitOrTrafficNote;
  final String? lunchBreakNote;
  final String? paceWarning;
  final List<String> scheduleAdjustments;
  final List<String> scheduleWarnings;

  const SingleDayHydratedRoute({
    this.distanceKm,
    this.transitMinutes,
    this.legMinutes,
    this.smartTransitOrTrafficNote,
    this.lunchBreakNote,
    this.paceWarning,
    this.scheduleAdjustments = const [],
    this.scheduleWarnings = const [],
  });
}

/// Pure route hydration, schedule, transit/mode guide, and cost helpers
/// extracted from `SingleDayItineraryResultScreen`.
class SingleDayItineraryService {
  const SingleDayItineraryService._();

  static String fmtTimeMin(int min) {
    final h = (min ~/ 60) % 24;
    final m = min % 60;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
  }

  static String fmtDurationMin(int min) {
    final h = min ~/ 60;
    final m = min % 60;
    return m > 0 ? '${h}h ${m}m' : '${h}h';
  }

  static int parseIdrAmount(String? raw) {
    if (raw == null || raw.toLowerCase().contains('free')) return 0;
    final digits = raw.replaceAll(RegExp(r'[^\d]'), '');
    return digits.isEmpty ? 0 : (int.tryParse(digits) ?? 0);
  }

  static String formatIdrAmount(int amount) {
    if (amount <= 0) return 'Free';
    final digits = amount.toString();
    final buf = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final fromEnd = digits.length - i;
      buf.write(digits[i]);
      if (fromEnd > 1 && fromEnd % 3 == 1) {
        buf.write('.');
      }
    }
    return 'Rp $buf';
  }

  static ItineraryTransportKey resolveItineraryTransport(String mode) {
    final m = mode.trim().toLowerCase();
    if (m.contains('walk') ||
        m.contains('foot') ||
        m.contains('jalan') ||
        m.contains('pedestrian')) {
      return ItineraryTransportKey.walking;
    }
    if (m.contains('cycl') ||
        m.contains('bike') ||
        m.contains('bicycle') ||
        m.contains('sepeda')) {
      return ItineraryTransportKey.cycling;
    }
    if (m.contains('transit') ||
        m.contains('public') ||
        m.contains('mrt') ||
        m.contains('transjakarta') ||
        m.contains('bus') ||
        m.contains('train') ||
        m.contains('rail') ||
        m.contains('krl') ||
        m.contains('lrt') ||
        m.contains('commuter') ||
        m.contains('shuttle')) {
      return ItineraryTransportKey.transit;
    }
    if (m.contains('driv') ||
        RegExp(r'\bcar\b').hasMatch(m) ||
        m.contains('rental') ||
        m.contains('mobil') ||
        m.contains('taxi') ||
        m.contains('grab') ||
        m.contains('gojek') ||
        m.contains('ride')) {
      return ItineraryTransportKey.driving;
    }
    return ItineraryTransportKey.transit;
  }

  static bool isPublicTransitMode(String mode) =>
      resolveItineraryTransport(mode) == ItineraryTransportKey.transit;

  static IconData modeTransportIcon(String mode) {
    switch (resolveItineraryTransport(mode)) {
      case ItineraryTransportKey.driving:
        return Icons.directions_car_rounded;
      case ItineraryTransportKey.cycling:
        return Icons.directions_bike_rounded;
      case ItineraryTransportKey.walking:
        return Icons.directions_walk_rounded;
      case ItineraryTransportKey.transit:
        return Icons.directions_transit_rounded;
    }
  }

  static Future<SingleDayHydratedRoute?> hydrateComputedRoute({
    required SingleDayTripDraft draft,
    required List<SingleDayDestinationItem> stops,
    required int departStartMin,
  }) async {
    if (stops.isEmpty) return null;
    final origin = SmartLoopService.resolveOriginCoords(
      draft.hotel,
      draft.city,
    );
    final endCoord = SmartLoopService.resolveEndpointCoords(
      endLocation: draft.endLocation,
      hotel: draft.hotel,
      city: draft.city,
    );
    final endLabel = (draft.endLocation ?? '').trim().isNotEmpty
        ? draft.endLocation!.trim()
        : draft.hotel.split(',').first.trim();
    final travelMode = SmartLoopService.normalizeTravelMode(draft.transport);
    final departStr = fmtTimeMin(departStartMin);
    try {
      final result = await FuntaApiRepository.instance.computeRoute(
        origin: {
          'name': draft.hotel.split(',').first.trim(),
          'latitude': origin.lat,
          'longitude': origin.lng,
        },
        destination: {
          'name': endLabel,
          'latitude': endCoord.lat,
          'longitude': endCoord.lng,
        },
        waypoints: stops.map((s) {
          final c = SmartLoopService.resolveStopCoords(
            s.id,
            area: s.area,
            city: draft.city,
          );
          return {
            'id': s.id,
            'name': s.name,
            'category': s.cat,
            'latitude': c.lat,
            'longitude': c.lng,
            'hours': s.hours,
            'duration_min': s.durationMin,
          };
        }).toList(),
        travelMode: travelMode,
        optimizeWaypointOrder: false,
        departureTime: departStr,
        tripWeekday: draft.tripDate.weekday,
        pace: draft.pace,
        city: draft.city,
      );

      final legMins = <int>[];
      String? transitHint;
      final legs = result['legs'];
      if (legs is List) {
        for (final leg in legs) {
          if (leg is Map<String, dynamic>) {
            final sec = (leg['duration_seconds'] as num?)?.toInt() ?? 600;
            legMins.add((sec / 60).round().clamp(3, 180));
            transitHint ??= leg['transit_hint'] as String?;
          }
        }
      }

      final closed = result['closed_day_warnings'] is List
          ? (result['closed_day_warnings'] as List).whereType<String>().toList()
          : const <String>[];
      final hours = result['opening_hour_warnings'] is List
          ? (result['opening_hour_warnings'] as List)
              .whereType<String>()
              .toList()
          : const <String>[];
      final adjustments = result['schedule_adjustments'] is List
          ? (result['schedule_adjustments'] as List)
              .whereType<String>()
              .toList()
          : const <String>[];
      final totalSec = (result['duration_seconds'] as num?)?.toInt();

      return SingleDayHydratedRoute(
        distanceKm: (result['distance_km'] as num?)?.toDouble(),
        transitMinutes:
            (totalSec != null && totalSec > 0) ? (totalSec / 60).round() : null,
        legMinutes: legMins.length >= stops.length ? legMins : null,
        smartTransitOrTrafficNote:
            transitHint ?? (result['traffic_note'] as String?),
        lunchBreakNote: result['lunch_break_note'] as String?,
        paceWarning: result['pace_warning'] as String?,
        scheduleAdjustments: adjustments,
        scheduleWarnings: [...closed, ...hours],
      );
    } catch (_) {
      return null;
    }
  }

  static int legMinutesForIndex({
    required int index,
    required List<SingleDayDestinationItem> stops,
    required String city,
    required String hotel,
    required String transport,
    required ItineraryTransportKey modeKey,
    List<int>? apiLegMins,
  }) {
    if (apiLegMins != null && index >= 0 && index < apiLegMins.length) {
      return apiLegMins[index];
    }
    if (index >= 0 && index < stops.length) {
      final stop = stops[index];
      if (!SmartLoopService.isJakartaContext(stopId: stop.id, city: city)) {
        final fromCoord = index == 0
            ? SmartLoopService.resolveOriginCoords(hotel, city)
            : SmartLoopService.resolveStopCoords(
                stops[index - 1].id,
                area: stops[index - 1].area,
                city: city,
              );
        final toCoord = SmartLoopService.resolveStopCoords(
          stop.id,
          area: stop.area,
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
        return ((km / speed) * 60).round().clamp(5, 95);
      }
    }
    if (modeKey == ItineraryTransportKey.transit) {
      return 10 + (index % 2) * 5;
    }
    return nonTransitGuideForStop(
      stopId: stops[index].id,
      city: city,
      hotel: hotel,
      transport: transport,
      modeKey: modeKey,
    ).minutes;
  }

  static int returnLegMinutes({
    required List<SingleDayDestinationItem> stops,
    required String city,
    required String hotel,
    String? endLocation,
    required String transport,
    required ItineraryTransportKey modeKey,
    List<int>? apiLegMins,
  }) {
    if (apiLegMins != null && apiLegMins.length > stops.length) {
      return apiLegMins.last;
    }
    final hasCustomEnd = (endLocation ?? '').trim().isNotEmpty;
    if (stops.isNotEmpty &&
        (hasCustomEnd ||
            !SmartLoopService.isJakartaContext(
                stopId: stops.last.id, city: city))) {
      final last = stops.last;
      final fromCoord = SmartLoopService.resolveStopCoords(
        last.id,
        area: last.area,
        city: city,
      );
      final toCoord = SmartLoopService.resolveEndpointCoords(
        endLocation: endLocation,
        hotel: hotel,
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
      return ((km / speed) * 60).round().clamp(5, 95);
    }
    return modeKey == ItineraryTransportKey.transit
        ? 15
        : nonTransitGuideForStop(
            stopId: 'return',
            city: city,
            hotel: hotel,
            transport: transport,
            modeKey: modeKey,
          ).minutes;
  }

  static SmartDaySchedule computeSchedule({
    required SingleDayTripDraft draft,
    required List<SingleDayDestinationItem> stops,
    required String city,
    required int departStartMin,
    required ItineraryTransportKey modeKey,
    List<int>? apiLegMins,
  }) {
    final origin = SmartLoopService.resolveOriginCoords(draft.hotel, city);
    final endOrigin = SmartLoopService.resolveEndpointCoords(
      endLocation: draft.endLocation,
      hotel: draft.hotel,
      city: city,
    );
    final legOverrides = <int>[
      for (int i = 0; i < stops.length; i++)
        legMinutesForIndex(
          index: i,
          stops: stops,
          city: city,
          hotel: draft.hotel,
          transport: draft.transport,
          modeKey: modeKey,
          apiLegMins: apiLegMins,
        ),
      returnLegMinutes(
        stops: stops,
        city: city,
        hotel: draft.hotel,
        endLocation: draft.endLocation,
        transport: draft.transport,
        modeKey: modeKey,
        apiLegMins: apiLegMins,
      ),
    ];
    return SmartLoopService.buildOpeningAwareSchedule(
      origin: origin,
      endOrigin: endOrigin,
      orderedStops: stops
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
      travelMode: draft.transport,
      departureMin: departStartMin,
      legMinsOverride: legOverrides,
      tripWeekday: draft.tripDate.weekday,
    );
  }

  static SingleDayTransitGuide transitGuideForLeg({
    required String fromId,
    required String toId,
    required String fromName,
    required String toName,
    required String city,
    required String hotel,
  }) {
    final isJakarta = SmartLoopService.isJakartaContext(city: city);
    if (toId == 'return' || toId == 'hotel') {
      if (isJakarta) {
        return kSinglePublicTransitGuides['return']!;
      }
      final dynamicGuide = SmartLoopService.cityDetailedTransitGuide(
        fromId: fromId,
        toId: 'hotel',
        fromName: fromName,
        toName: hotel,
        city: city,
      );
      return SingleDayTransitGuide(
        how: dynamicGuide.how,
        price: dynamicGuide.price,
        transferNote: dynamicGuide.transferNote,
        rides: dynamicGuide.rides
            ?.map(
              (r) => SingleDayTransitRide(
                line: r.line,
                route: r.route,
                fare: r.fare,
              ),
            )
            .toList(),
      );
    }
    if (isJakarta && kSinglePublicTransitGuides.containsKey(toId)) {
      return kSinglePublicTransitGuides[toId]!;
    }
    final dynamicGuide = SmartLoopService.cityDetailedTransitGuide(
      fromId: fromId,
      toId: toId,
      fromName: fromName,
      toName: toName,
      city: city,
    );
    return SingleDayTransitGuide(
      how: dynamicGuide.how,
      price: dynamicGuide.price,
      transferNote: dynamicGuide.transferNote,
      rides: dynamicGuide.rides
          ?.map(
            (r) => SingleDayTransitRide(
              line: r.line,
              route: r.route,
              fare: r.fare,
            ),
          )
          .toList(),
    );
  }

  static SingleDayModeLegGuide nonTransitGuideForStop({
    required String stopId,
    required String city,
    required String hotel,
    required String transport,
    required ItineraryTransportKey modeKey,
  }) {
    final isJakarta = SmartLoopService.isJakartaContext(city: city);
    switch (modeKey) {
      case ItineraryTransportKey.driving:
        if (isJakarta && kDrivingLegGuides.containsKey(stopId)) {
          return kDrivingLegGuides[stopId]!;
        }
        if (stopId == 'return' || stopId == 'hotel') {
          return const SingleDayModeLegGuide(
            title: 'Return to Hotel',
            subtitle: 'Hotel drop-off · Valet / self parking',
            price: 'No parking',
            priceAmount: 0,
            minutes: 12,
          );
        }
        final parkFee = SmartLoopService.parkingFeeIdrForStop(
          stopId,
          city: city,
          travelMode: transport,
        );
        return SingleDayModeLegGuide(
          title: '$city City Arterial Route',
          subtitle: 'Designated stop parking',
          price: parkFee <= 0
              ? 'No parking'
              : SmartLoopService.formatRupiah(parkFee),
          priceAmount: parkFee,
          minutes: 12,
        );
      case ItineraryTransportKey.cycling:
        if (isJakarta && kCyclingLegGuides.containsKey(stopId)) {
          return kCyclingLegGuides[stopId]!;
        }
        return SingleDayModeLegGuide(
          title: '$city Bike-Friendly Route',
          subtitle: 'Secure bike parking at stop',
          price: 'Free',
          priceAmount: 0,
          minutes: 11,
        );
      case ItineraryTransportKey.walking:
        if (isJakarta && kWalkingLegGuides.containsKey(stopId)) {
          return kWalkingLegGuides[stopId]!;
        }
        return SingleDayModeLegGuide(
          title: '$city Pedestrian Walk',
          subtitle: '~1,800 steps · Sidewalk route',
          price: 'Free',
          priceAmount: 0,
          minutes: 18,
          isWalk: true,
        );
      case ItineraryTransportKey.transit:
        final dynamicGuide = SmartLoopService.cityTransitLegGuide(
          fromId: 'hotel',
          toId: stopId,
          fromName: hotel,
          toName: stopId,
          city: city,
        );
        return SingleDayModeLegGuide(
          title: dynamicGuide.line,
          subtitle: dynamicGuide.route,
          price: dynamicGuide.price,
          priceAmount: parseIdrAmount(dynamicGuide.price),
          minutes: 12,
          isWalk: dynamicGuide.isWalk,
        );
    }
  }

  static ({int tickets, int transit}) calculateCostBreakdown({
    required List<SingleDayDestinationItem> stops,
    required String city,
    required String hotel,
    required String transport,
  }) {
    final travelMode = SmartLoopService.normalizeTravelMode(transport);
    int tickets = 0;
    int transit = 0;
    for (int i = 0; i < stops.length; i++) {
      final s = stops[i];
      final det = kSingleStopDetails[s.id];
      if (det != null) {
        tickets += parseIdrAmount(det.fee);
      } else if (s.fee.trim().isNotEmpty) {
        tickets += parseIdrAmount(s.fee);
      } else {
        tickets += SmartLoopService.ticketPriceIdrForStop(s.id);
      }

      if (travelMode == 'transit') {
        final prev = i == 0 ? null : stops[i - 1];
        final guide = transitGuideForLeg(
          fromId: prev?.id ?? 'hotel',
          toId: s.id,
          fromName: prev?.name ?? hotel,
          toName: s.name,
          city: city,
          hotel: hotel,
        );
        transit += parseIdrAmount(guide.price);
      } else if (travelMode == 'driving') {
        transit += (SmartLoopService.isJakartaContext(city: city) &&
                kDrivingLegGuides.containsKey(s.id))
            ? kDrivingLegGuides[s.id]!.priceAmount
            : SmartLoopService.parkingFeeIdrForStop(
                s.id,
                city: city,
                travelMode: transport,
              );
      }
    }
    if (travelMode == 'transit' && stops.isNotEmpty) {
      final last = stops.last;
      final returnGuide = transitGuideForLeg(
        fromId: last.id,
        toId: 'return',
        fromName: last.name,
        toName: hotel,
        city: city,
        hotel: hotel,
      );
      transit += parseIdrAmount(returnGuide.price);
    }
    return (tickets: tickets, transit: transit);
  }

  static List<SingleDayStopItem> buildActiveStops({
    required SingleDayTripDraft draft,
    required List<SingleDayDestinationItem> stops,
    required String city,
    required int departStartMin,
    required ItineraryTransportKey modeKey,
    List<int>? apiLegMins,
    SmartDaySchedule? precomputed,
  }) {
    final schedule = precomputed ??
        computeSchedule(
          draft: draft,
          stops: stops,
          city: city,
          departStartMin: departStartMin,
          modeKey: modeKey,
          apiLegMins: apiLegMins,
        );
    final result = <SingleDayStopItem>[];
    for (int i = 0; i < stops.length; i++) {
      final s = stops[i];
      final sched = i < schedule.stops.length ? schedule.stops[i] : null;
      final legMin = sched?.legMin ??
          legMinutesForIndex(
            index: i,
            stops: stops,
            city: city,
            hotel: draft.hotel,
            transport: draft.transport,
            modeKey: modeKey,
            apiLegMins: apiLegMins,
          );
      final legKm = (1.8 + (i % 3) * 0.9).toStringAsFixed(1);
      final timeWindow = sched != null
          ? sched.timeRange
          : '${fmtTimeMin(departStartMin)} – ${fmtTimeMin(departStartMin + s.durationMin)}';
      final durMin = sched?.visitDurationMin ?? s.durationMin;
      final det = kSingleStopDetails[s.id];
      final canvasPt = SmartLoopService.resolveStopCanvasPoint(
        s.id,
        area: s.area,
        city: city,
      );
      final coord =
          kSingleDayMapCoords[s.id]?.pos ?? Offset(canvasPt.dx, canvasPt.dy);
      result.add(
        SingleDayStopItem(
          id: s.id,
          guideKey: s.id,
          name: s.name,
          area: det?.area ?? s.address,
          time: timeWindow,
          duration: fmtDurationMin(durMin),
          openHours: s.hours,
          transit: '$legMin min · $legKm km',
          imageAsset: s.img,
          mapCoord: coord,
        ),
      );
    }
    return result;
  }
}
