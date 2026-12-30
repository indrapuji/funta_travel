import 'package:material_ui/material_ui.dart';

import '../models/multi_day_models.dart';
import '../repositories/destination_repository.dart';
import '../repositories/funta_api_repository.dart';
import 'smart_loop_service.dart';

/// Shared loader that hydrates Multi-Day screens from the fake REST API
/// (`DestinationRepository` + `FuntaApiRepository` backed by `MockRestServer`)
/// rather than duplicating hardcoded destination/itinerary arrays per screen.
class MultiDayApiLoader {
  const MultiDayApiLoader._();

  static String shortCity(String city) {
    final first = city.split(',').first.trim();
    return first.isNotEmpty ? first : 'Jakarta';
  }

  /// Fetches destination catalog items from `/api/v1/destinations` for [city]
  /// and maps them into [ActiveTripStop] entries with projected loop coords.
  static Future<List<ActiveTripStop>> fetchCatalogStops({
    required String city,
    int limit = 50,
  }) async {
    final cityShort = shortCity(city);
    final resp = await DestinationRepository.instance.fetchDestinations(
      city: cityShort,
      limit: limit,
    );
    final dests = resp.destinations;
    if (dests.isEmpty) return const [];

    double minLat = dests.first.latitude;
    double maxLat = dests.first.latitude;
    double minLng = dests.first.longitude;
    double maxLng = dests.first.longitude;
    for (final d in dests) {
      if (d.latitude < minLat) minLat = d.latitude;
      if (d.latitude > maxLat) maxLat = d.latitude;
      if (d.longitude < minLng) minLng = d.longitude;
      if (d.longitude > maxLng) maxLng = d.longitude;
    }
    final latSpan = (maxLat - minLat).abs() < 0.001 ? 0.05 : (maxLat - minLat);
    final lngSpan = (maxLng - minLng).abs() < 0.001 ? 0.05 : (maxLng - minLng);

    return dests.map((m) {
      final nx = ((m.longitude - minLng) / lngSpan).clamp(0.0, 1.0);
      final ny = (1.0 - (m.latitude - minLat) / latSpan).clamp(0.0, 1.0);
      return ActiveTripStop(
        id: m.id,
        name: m.name,
        area: m.district.isNotEmpty ? m.district : m.city,
        durationMin: m.estimatedVisitMins,
        hours: SmartLoopService.normalizeHoursLabel(m.openHours),
        imageAsset: m.imageUrl,
        mapCoord: Offset(105 + nx * 175, 105 + ny * 260),
      );
    }).toList();
  }

  /// Fetches raw [DestinationModel] items from `/api/v1/destinations` so
  /// callers that need ratings, fees, categories, or lat/lng can read them directly.
  static Future<List<DestinationModel>> fetchDestinations({
    required String city,
    int limit = 50,
  }) async {
    final resp = await DestinationRepository.instance.fetchDestinations(
      city: shortCity(city),
      limit: limit,
    );
    return resp.destinations;
  }

  /// Builds default multi-day [ActiveTripDayPlan] loops using the fake REST API:
  /// fetches city destinations from `/api/v1/destinations`, checks
  /// `/api/v1/routes/presets` for a matching multi-day preset stop selection,
  /// clusters stops into days via [SmartLoopService], and computes each day's
  /// distance and travel time via `/api/v1/routes/compute`.
  static Future<List<ActiveTripDayPlan>> fetchDefaultDayPlans({
    required MultiDayTripDraft draft,
    int maxStopsPerDay = 4,
  }) async {
    final cityShort = shortCity(draft.city);
    final dayCount = draft.days < 1 ? 1 : draft.days;
    final catalog = await fetchCatalogStops(city: cityShort, limit: 50);
    if (catalog.isEmpty) return const [];

    List<ActiveTripStop> chosen = const [];
    try {
      final presets = await FuntaApiRepository.instance.fetchRoutePresets(
        city: cityShort,
        tripType: 'multi_day',
      );
      if (presets.isNotEmpty) {
        final rawIds = presets.first['stop_ids'];
        if (rawIds is List) {
          final catalogById = {for (final s in catalog) s.id: s};
          final matched = <ActiveTripStop>[];
          for (final rawId in rawIds) {
            final key = rawId.toString();
            final found = catalogById[key];
            if (found != null) matched.add(found);
          }
          if (matched.length >= dayCount) {
            chosen = matched;
          }
        }
      }
    } catch (_) {
      // Fallback to first N destinations from /api/v1/destinations.
    }

    if (chosen.isEmpty) {
      final targetCount = (dayCount * maxStopsPerDay).clamp(1, catalog.length);
      chosen = catalog.take(targetCount).toList();
    }

    final origin = SmartLoopService.resolveOriginCoords(draft.hotel, draft.city);
    final hasCustomEnd = (draft.endLocation ?? '').trim().isNotEmpty;
    final lastDayEndOrigin = hasCustomEnd
        ? SmartLoopService.resolveEndpointCoords(
            endLocation: draft.endLocation,
            hotel: draft.hotel,
            city: draft.city,
          )
        : null;
    final departureMin =
        SmartLoopService.parseTimeMinutes(draft.departureTime) ?? (9 * 60);
    final clusters = SmartLoopService.clusterStopsIntoDays<ActiveTripStop>(
      stops: chosen,
      dayCount: dayCount,
      origin: origin,
      lastDayEndOrigin: lastDayEndOrigin,
      pace: draft.pace,
      travelMode: draft.transport,
      idOf: (s) => s.id,
      nameOf: (s) => s.name,
      areaOf: (s) => s.area,
      hoursOf: (s) => s.hours,
      durationOf: (s) => s.durationMin,
      departureMin: departureMin,
      city: draft.city,
      startWeekday: draft.checkin.weekday,
    );

    final travelMode = SmartLoopService.normalizeTravelMode(draft.transport);
    final hotelName = draft.hotel.split(',').first.trim();
    final endName = hasCustomEnd
        ? draft.endLocation!.split(',').first.trim()
        : hotelName;
    final plans = <ActiveTripDayPlan>[];

    for (int i = 0; i < clusters.length; i++) {
      final cluster = clusters[i];
      final isLastDay = i == clusters.length - 1;
      final dayDest = (isLastDay && lastDayEndOrigin != null)
          ? lastDayEndOrigin
          : origin;
      final dayDestName = (isLastDay && hasCustomEnd) ? endName : hotelName;
      double distKm = 12.0;
      int transitMin = 35;
      var dayStops = cluster.stops;

      if (cluster.stops.isNotEmpty) {
        try {
          final res = await FuntaApiRepository.instance.computeRoute(
            origin: {
              'name': hotelName,
              'latitude': origin.lat,
              'longitude': origin.lng,
            },
            destination: {
              'name': dayDestName,
              'latitude': dayDest.lat,
              'longitude': dayDest.lng,
            },
            waypoints: cluster.stops.map((s) {
              final c = SmartLoopService.resolveStopCoords(
                s.id,
                area: s.area,
                city: draft.city,
              );
              return {
                'id': s.id,
                'name': s.name,
                'latitude': c.lat,
                'longitude': c.lng,
                'hours': s.hours,
                'duration_min': s.durationMin,
              };
            }).toList(),
            travelMode: travelMode,
            optimizeWaypointOrder: true,
            departureTime: draft.departureTime,
            tripWeekday: draft.checkin.add(Duration(days: i)).weekday,
            pace: draft.pace,
            city: cityShort,
          );
          final orderRaw = res['optimized_waypoint_order'];
          if (orderRaw is List && orderRaw.length == cluster.stops.length) {
            final reordered = <ActiveTripStop>[];
            for (final rawIdx in orderRaw) {
              final k = (rawIdx as num).toInt();
              if (k >= 0 && k < cluster.stops.length) {
                reordered.add(cluster.stops[k]);
              }
            }
            if (reordered.length == cluster.stops.length) {
              dayStops = reordered;
            }
          }
          final apiDist = (res['distance_km'] as num?)?.toDouble();
          final apiSec = (res['duration_seconds'] as num?)?.toInt();
          if (apiDist != null && apiDist > 0) distKm = apiDist;
          if (apiSec != null && apiSec > 0) {
            transitMin = (apiSec / 60).round().clamp(5, 600);
          }
        } catch (_) {
          // Keep safe default estimate when route computation fails.
        }
      }

      plans.add(
        ActiveTripDayPlan(
          day: cluster.day,
          theme: cluster.theme,
          distKm: distKm,
          transitMin: transitMin,
          stops: dayStops,
        ),
      );
    }

    return plans;
  }
}
