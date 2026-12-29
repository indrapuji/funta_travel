import 'package:material_ui/material_ui.dart';

import '../data/picked_for_you_data.dart';
import '../models/user_profile_models.dart';
import '../repositories/destination_repository.dart';
import '../repositories/funta_api_repository.dart';
import 'smart_loop_service.dart';

typedef CityStopMeta = ({
  String serviceId,
  String baseHours,
  int durationMin,
  String category,
});

typedef PickedStopMeta = ({
  String detailKey,
  String serviceId,
  String name,
  String area,
  String img,
  String reason,
  String baseHours,
  int durationMin,
});

typedef PickedDayCost = ({int tickets, int transit, int total});

typedef PickedDisplayMetrics = ({
  double distKm,
  String distance,
  String saved,
});

class PickedForYouCityPlanResult {
  final CuratedDayPlan? singleDayPlan;
  final List<CuratedDayPlan> multiDayPlans;
  final Map<String, StopDetail> stopDetails;
  final Map<String, DrivingLegGuide> drivingGuides;
  final Map<String, Offset> stopCoords;
  final Map<String, CityStopMeta> stopMetaByKey;
  final String? heroImageAsset;
  final String? errorMessage;

  const PickedForYouCityPlanResult({
    this.singleDayPlan,
    this.multiDayPlans = const [],
    this.stopDetails = const {},
    this.drivingGuides = const {},
    this.stopCoords = const {},
    this.stopMetaByKey = const {},
    this.heroImageAsset,
    this.errorMessage,
  });
}

/// Pure curation, preference scoring, scheduling, cost, and metric helpers
/// extracted from `PickedForYouScreen` so UI stays decoupled from business logic.
class PickedForYouService {
  const PickedForYouService._();

  static PickedTransportKey resolvePickedTransport(String mode) {
    final m = mode.trim().toLowerCase();
    if (m.contains('walk') ||
        m.contains('foot') ||
        m.contains('jalan') ||
        m.contains('pedestrian')) {
      return PickedTransportKey.walking;
    }
    if (m.contains('cycl') ||
        m.contains('bike') ||
        m.contains('bicycle') ||
        m.contains('sepeda')) {
      return PickedTransportKey.cycling;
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
      return PickedTransportKey.transit;
    }
    if (m.contains('driv') ||
        RegExp(r'\bcar\b').hasMatch(m) ||
        m.contains('rental') ||
        m.contains('mobil') ||
        m.contains('taxi') ||
        m.contains('grab') ||
        m.contains('gojek') ||
        m.contains('ride')) {
      return PickedTransportKey.driving;
    }
    return PickedTransportKey.transit;
  }

  static int extractBaseLegMinutes(String transitStr) {
    final match =
        RegExp(r'(\d+)\s*min', caseSensitive: false).firstMatch(transitStr);
    return int.tryParse(match?.group(1) ?? '') ?? 12;
  }

  static int legMinutesForPickedMode({
    required PickedTransportKey modeKey,
    required String detailKey,
    required int baseMinutes,
  }) {
    switch (modeKey) {
      case PickedTransportKey.driving:
        final mapped = kSingleDayDrivingGuides[detailKey]?.minutes;
        return mapped ?? (baseMinutes * 0.85).round();
      case PickedTransportKey.cycling:
        return (baseMinutes * 1.35).round();
      case PickedTransportKey.walking:
        return (baseMinutes * 2.5).round();
      case PickedTransportKey.transit:
        return baseMinutes;
    }
  }

  static int parseRupiah(String? value) {
    if (value == null || RegExp(r'free', caseSensitive: false).hasMatch(value)) {
      return 0;
    }
    final digits = value.replaceAll(RegExp(r'[^\d]'), '');
    return digits.isEmpty ? 0 : (int.tryParse(digits) ?? 0);
  }

  static String formatRupiah(int amount) {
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

  static int parseDurationMinutes(String text) {
    final hoursMatch = RegExp(r'(\d+)\s*h').firstMatch(text);
    final minsMatch = RegExp(r'(\d+)\s*m').firstMatch(text);
    final h = hoursMatch != null ? int.tryParse(hoursMatch.group(1)!) ?? 0 : 0;
    final m = minsMatch != null ? int.tryParse(minsMatch.group(1)!) ?? 0 : 0;
    final total = h * 60 + m;
    return total > 0 ? total : 90;
  }

  static String formatDurationMin(int mins) {
    final h = mins ~/ 60;
    final m = mins % 60;
    if (h <= 0) return '${m}m';
    return '${h}h ${m.toString().padLeft(2, '0')}m';
  }

  static String formatAreaLabel(DestinationModel m) {
    final dist = m.district.trim();
    if (dist.isNotEmpty && dist.toLowerCase() != m.city.trim().toLowerCase()) {
      return dist;
    }
    return m.city;
  }

  static StopDetail buildCityStopDetail(DestinationModel m) {
    final fee = SmartLoopService.formatRupiah(m.ticketPriceIdr);
    final ticketNote = m.ticketPriceIdr <= 0
        ? 'Free public entry · open access area.'
        : 'Estimated ticket per person. Check official counter for holiday rates.';
    final highlights = <String>[
      m.category,
      if (m.district.trim().isNotEmpty) m.district.trim(),
      '★ ${m.rating.toStringAsFixed(1)} rating',
      'Est. ${formatDurationMin(m.estimatedVisitMins)} visit',
    ];
    return StopDetail(
      fee: fee,
      ticketNote: ticketNote,
      desc: m.description,
      highlights: highlights,
    );
  }

  static String buildCityStopReason(DestinationModel m, {bool isAlt = false}) {
    final cat = m.category.trim().isNotEmpty ? m.category.trim() : 'Highlight';
    final area = m.district.trim().isNotEmpty ? m.district.trim() : m.city;
    final rating = m.rating.toStringAsFixed(1);
    return isAlt
        ? 'Swap option · Top $cat pick in $area (★ $rating)'
        : 'Top $cat pick in $area · ★ $rating rated';
  }

  static double scoreDestinationPreference({
    required DestinationModel destination,
    required Set<String> presetIdSet,
    required List<String> normalizedInterests,
    required TravelPreferencesData? preferences,
  }) {
    var score = destination.rating;
    if (presetIdSet.contains(destination.id)) {
      score += 0.25;
    }
    if (normalizedInterests.isNotEmpty) {
      final haystack =
          '${destination.category} ${destination.name} ${destination.description}'
              .toLowerCase();
      var matches = 0;
      for (final interest in normalizedInterests) {
        final matched = haystack.contains(interest) ||
            (interest == 'food' &&
                (haystack.contains('culinary') ||
                    haystack.contains('cafe') ||
                    haystack.contains('market'))) ||
            (interest == 'culture' &&
                (haystack.contains('heritage') ||
                    haystack.contains('temple') ||
                    haystack.contains('museum') ||
                    haystack.contains('palace'))) ||
            (interest == 'nature' &&
                (haystack.contains('beach') ||
                    haystack.contains('park') ||
                    haystack.contains('volcano') ||
                    haystack.contains('garden'))) ||
            (interest == 'wellness' &&
                (haystack.contains('spa') ||
                    haystack.contains('botanical') ||
                    haystack.contains('promenade')));
        if (matched) matches++;
      }
      if (matches > 0) {
        score += 0.50 + (matches - 1) * 0.15;
      }
    }
    if (preferences?.budget == TravelBudgetTier.budget) {
      if (destination.ticketPriceIdr <= 50000) {
        score += 0.35;
      } else if (destination.ticketPriceIdr > 150000) {
        score -= 0.25;
      }
    } else if (preferences?.budget == TravelBudgetTier.luxury) {
      if (destination.ticketPriceIdr >= 100000 || destination.rating >= 4.7) {
        score += 0.25;
      }
    }
    return score;
  }

  static Future<PickedForYouCityPlanResult> loadCityCuratedPlans({
    required String cityShort,
    required String hotel,
    required String transport,
    required String departureTimeStr,
    required String pace,
    required bool isMulti,
    required int effectiveDays,
    List<String>? initialStopIds,
    TravelPreferencesData? initialPreferences,
  }) async {
    try {
      final results = await Future.wait([
        DestinationRepository.instance.fetchDestinations(
          city: cityShort,
          limit: 50,
        ),
        FuntaApiRepository.instance.fetchRoutePresets(city: cityShort),
      ]);

      final resp = results[0] as PaginatedDestinationsResponse;
      final catalog = resp.destinations;
      final presets = results[1] as List<Map<String, dynamic>>;

      if (catalog.isEmpty) {
        return PickedForYouCityPlanResult(
          errorMessage: 'No curated stops found for $cityShort yet.',
        );
      }

      final byId = <String, DestinationModel>{
        for (final d in catalog) d.id: d,
      };

      List<String> presetStopIds = const [];
      if (initialStopIds != null && initialStopIds.isNotEmpty) {
        presetStopIds = initialStopIds;
      } else if (presets.isNotEmpty) {
        Map<String, dynamic>? bestPreset;
        for (final p in presets) {
          final days = (p['duration_days'] as num?)?.toInt() ?? 1;
          if ((isMulti && days > 1) || (!isMulti && days == 1)) {
            bestPreset = p;
            break;
          }
        }
        bestPreset ??= presets.first;
        presetStopIds = (bestPreset['stop_ids'] as List?)
                ?.whereType<String>()
                .toList() ??
            const [];
      }

      final normalizedInterests =
          (initialPreferences?.interests ?? const <String>[])
              .map((e) => e.trim().toLowerCase())
              .where((e) => e.isNotEmpty)
              .toList();
      final presetIdSet = presetStopIds.toSet();

      final orderedCandidates = <DestinationModel>[];
      final seenCandidateIds = <String>{};
      if (normalizedInterests.isEmpty &&
          (initialPreferences == null ||
              initialPreferences.budget == TravelBudgetTier.mid)) {
        for (final id in presetStopIds) {
          final model = byId[id];
          if (model != null && seenCandidateIds.add(model.id)) {
            orderedCandidates.add(model);
          }
        }
      }

      final sortedCatalog = List<DestinationModel>.of(catalog)
        ..sort(
          (a, b) => scoreDestinationPreference(
            destination: b,
            presetIdSet: presetIdSet,
            normalizedInterests: normalizedInterests,
            preferences: initialPreferences,
          ).compareTo(
            scoreDestinationPreference(
              destination: a,
              presetIdSet: presetIdSet,
              normalizedInterests: normalizedInterests,
              preferences: initialPreferences,
            ),
          ),
        );

      final usedCats =
          orderedCandidates.map((e) => e.category.toLowerCase()).toSet();
      for (final model in sortedCatalog) {
        if (!seenCandidateIds.contains(model.id) &&
            usedCats.add(model.category.toLowerCase())) {
          seenCandidateIds.add(model.id);
          orderedCandidates.add(model);
        }
      }
      for (final model in sortedCatalog) {
        if (seenCandidateIds.add(model.id)) {
          orderedCandidates.add(model);
        }
      }

      final origin = SmartLoopService.resolveOriginCoords(hotel, cityShort);
      final travelMode = SmartLoopService.normalizeTravelMode(transport);
      final depMin =
          SmartLoopService.parseTimeMinutes(departureTimeStr) ?? (8 * 60);
      final today = DateTime.now();

      final stopDetails = <String, StopDetail>{};
      final drivingGuides = <String, DrivingLegGuide>{};
      final stopCoords = <String, Offset>{};
      final stopMetaByKey = <String, CityStopMeta>{};

      void registerCityDestination(
        String detailKey,
        DestinationModel m,
        int legMinutes,
      ) {
        final normalizedHours =
            SmartLoopService.normalizeHoursLabel(m.openHours);
        final durationMin = m.estimatedVisitMins.clamp(30, 300);
        stopDetails[detailKey] = buildCityStopDetail(m);
        stopMetaByKey[detailKey] = (
          serviceId: m.id,
          baseHours: normalizedHours,
          durationMin: durationMin,
          category: m.category,
        );
        final canvasPt = SmartLoopService.projectCityCoordToCanvas(
          lat: m.latitude,
          lng: m.longitude,
          city: cityShort,
        );
        stopCoords[detailKey] = Offset(canvasPt.dx, canvasPt.dy);

        final parkingFee = SmartLoopService.parkingFeeIdrForStop(
          m.id,
          city: cityShort,
          travelMode: transport,
        );
        final areaLabel =
            m.district.trim().isNotEmpty ? m.district.trim() : cityShort;
        drivingGuides[detailKey] = DrivingLegGuide(
          via: 'Via $cityShort Arterial Route',
          parking: '$areaLabel Parking Area',
          price:
              parkingFee <= 0 ? 'Free' : SmartLoopService.formatRupiah(parkingFee),
          minutes: legMinutes.clamp(6, 90),
        );
      }

      CuratedStop buildCuratedStop({
        required DestinationModel primary,
        required DestinationModel alt,
        required String timeRange,
        required int legMinutes,
        required String transitLabel,
      }) {
        registerCityDestination(primary.id, primary, legMinutes);
        registerCityDestination('${primary.id}-alt', alt, legMinutes);
        return CuratedStop(
          id: primary.id,
          name: primary.name,
          area: formatAreaLabel(primary),
          time: timeRange,
          duration: formatDurationMin(primary.estimatedVisitMins.clamp(30, 300)),
          openHours: SmartLoopService.normalizeHoursLabel(primary.openHours),
          transit: transitLabel,
          reason: buildCityStopReason(primary),
          imageAsset: primary.imageUrl,
          altName: alt.name,
          altArea: formatAreaLabel(alt),
          altImageAsset: alt.imageUrl,
          altReason: buildCityStopReason(alt, isAlt: true),
        );
      }

      DestinationModel pickAltFor(
        DestinationModel primary,
        Set<String> usedPrimaryIds,
        Set<String> usedAltIds,
        int fallbackIdx,
      ) {
        for (final m in sortedCatalog) {
          if (m.id != primary.id &&
              !usedPrimaryIds.contains(m.id) &&
              !usedAltIds.contains(m.id)) {
            usedAltIds.add(m.id);
            return m;
          }
        }
        for (final m in sortedCatalog) {
          if (m.id != primary.id && !usedAltIds.contains(m.id)) {
            usedAltIds.add(m.id);
            return m;
          }
        }
        if (sortedCatalog.length > 1) {
          final candidate =
              sortedCatalog[(fallbackIdx + 1) % sortedCatalog.length];
          return candidate.id == primary.id
              ? sortedCatalog.firstWhere(
                  (m) => m.id != primary.id,
                  orElse: () => primary,
                )
              : candidate;
        }
        return primary;
      }

      if (!isMulti) {
        final paceTarget =
            pace == 'Relaxed' ? 3 : (pace == 'Packed' ? 5 : 4);
        final takeCount = orderedCandidates.length < paceTarget
            ? orderedCandidates.length
            : paceTarget;
        final rawSelected = orderedCandidates.take(takeCount).toList();
        final coords = rawSelected
            .map(
              (m) => SmartLoopService.resolveStopCoords(
                m.id,
                area: m.district,
                city: cityShort,
              ),
            )
            .toList();
        final hoursList = rawSelected
            .map((m) => SmartLoopService.normalizeHoursLabel(m.openHours))
            .toList();
        final durationsList =
            rawSelected.map((m) => m.estimatedVisitMins.clamp(30, 300)).toList();

        final order = SmartLoopService.optimizeLoopIndices(
          origin: origin,
          coords: coords,
          hoursList: hoursList,
          departureMin: depMin,
          travelMode: travelMode,
          durationsMin: durationsList,
          stopIds: rawSelected.map((m) => m.id).toList(),
          names: rawSelected.map((m) => m.name).toList(),
          categories: rawSelected.map((m) => m.category).toList(),
          tripWeekday: today.weekday,
        );
        final optimized = [for (final idx in order) rawSelected[idx]];
        final optCoords = [for (final idx in order) coords[idx]];

        final rawMetrics = SmartLoopService.estimateLoopMetrics(
          origin: origin,
          coords: coords,
          travelMode: travelMode,
          departureMin: depMin,
        );
        final optMetrics = SmartLoopService.estimateLoopMetrics(
          origin: origin,
          coords: optCoords,
          travelMode: travelMode,
          departureMin: depMin,
        );
        final savedMin = (rawMetrics.transitMin - optMetrics.transitMin) > 8
            ? (rawMetrics.transitMin - optMetrics.transitMin)
            : 12;

        final schedule = SmartLoopService.buildOpeningAwareSchedule(
          origin: origin,
          orderedStops: [
            for (final m in optimized)
              (
                id: m.id,
                name: m.name,
                coord: SmartLoopService.resolveStopCoords(
                  m.id,
                  area: m.district,
                  city: cityShort,
                ),
                hours: SmartLoopService.normalizeHoursLabel(m.openHours),
                durationMin: m.estimatedVisitMins.clamp(30, 300),
              ),
          ],
          travelMode: transport,
          departureMin: depMin,
          tripWeekday: today.weekday,
          includeLunchBreak: true,
        );

        final usedPrimaryIds = optimized.map((e) => e.id).toSet();
        final usedAltIds = <String>{};
        final builtStops = <CuratedStop>[];
        for (int i = 0; i < optimized.length; i++) {
          final m = optimized[i];
          final alt = pickAltFor(m, usedPrimaryIds, usedAltIds, i);
          final sched = i < schedule.stops.length ? schedule.stops[i] : null;
          final legMin = sched?.legMin ?? 14;
          final prevName = i == 0 ? hotel : optimized[i - 1].name;
          final prevId = i == 0 ? 'hotel' : optimized[i - 1].id;
          final guide = SmartLoopService.cityDetailedTransitGuide(
            fromId: prevId,
            toId: m.id,
            fromName: prevName,
            toName: m.name,
            city: cityShort,
          );
          final transitSummary = guide.rides != null && guide.rides!.isNotEmpty
              ? '$legMin min · ${guide.rides!.first.line}'
              : (guide.isWalk
                  ? '$legMin min · Walk'
                  : '$legMin min · Public Transit');
          builtStops.add(
            buildCuratedStop(
              primary: m,
              alt: alt,
              timeRange: sched?.timeRange ?? '09:00 – 10:30',
              legMinutes: legMin,
              transitLabel: transitSummary,
            ),
          );
        }

        return PickedForYouCityPlanResult(
          singleDayPlan: CuratedDayPlan(
            dayTitle: 'Day 1 · Highlights of $cityShort',
            distance: '${optMetrics.distKm.toStringAsFixed(1)} km',
            saved: '${savedMin}m Saved',
            stops: builtStops,
          ),
          stopDetails: stopDetails,
          drivingGuides: drivingGuides,
          stopCoords: stopCoords,
          stopMetaByKey: stopMetaByKey,
          heroImageAsset: optimized.first.imageUrl,
        );
      }

      final perDay = pace == 'Relaxed' ? 2 : (pace == 'Packed' ? 4 : 3);
      final desiredStops = (effectiveDays * perDay).clamp(4, catalog.length);
      final pool = orderedCandidates.take(desiredStops).toList();
      final clusters = SmartLoopService.clusterStopsIntoDays<DestinationModel>(
        stops: pool,
        dayCount: effectiveDays,
        origin: origin,
        travelMode: travelMode,
        idOf: (m) => m.id,
        nameOf: (m) => m.name,
        categoryOf: (m) => m.category,
        areaOf: (m) => m.district,
        hoursOf: (m) => SmartLoopService.normalizeHoursLabel(m.openHours),
        durationOf: (m) => m.estimatedVisitMins.clamp(30, 300),
        departureMin: depMin,
        city: cityShort,
        startWeekday: today.weekday,
      );

      final usedPrimaryIds = pool.map((e) => e.id).toSet();
      final usedAltIds = <String>{};
      final builtPlans = <CuratedDayPlan>[];

      for (int cIdx = 0; cIdx < clusters.length; cIdx++) {
        final cluster = clusters[cIdx];
        final dayDate = today.add(Duration(days: cIdx));
        final schedule = SmartLoopService.buildOpeningAwareSchedule(
          origin: origin,
          orderedStops: [
            for (final m in cluster.stops)
              (
                id: m.id,
                name: m.name,
                coord: SmartLoopService.resolveStopCoords(
                  m.id,
                  area: m.district,
                  city: cityShort,
                ),
                hours: SmartLoopService.normalizeHoursLabel(m.openHours),
                durationMin: m.estimatedVisitMins.clamp(30, 300),
              ),
          ],
          travelMode: transport,
          departureMin: depMin,
          tripWeekday: dayDate.weekday,
          includeLunchBreak: true,
        );

        final builtStops = <CuratedStop>[];
        for (int i = 0; i < cluster.stops.length; i++) {
          final m = cluster.stops[i];
          final alt = pickAltFor(m, usedPrimaryIds, usedAltIds, cIdx * 3 + i);
          final sched = i < schedule.stops.length ? schedule.stops[i] : null;
          final legMin = sched?.legMin ?? 14;
          final prevName = i == 0 ? hotel : cluster.stops[i - 1].name;
          final prevId = i == 0 ? 'hotel' : cluster.stops[i - 1].id;
          final guide = SmartLoopService.cityDetailedTransitGuide(
            fromId: prevId,
            toId: m.id,
            fromName: prevName,
            toName: m.name,
            city: cityShort,
          );
          final transitSummary = guide.rides != null && guide.rides!.isNotEmpty
              ? '$legMin min · ${guide.rides!.first.line}'
              : (guide.isWalk
                  ? '$legMin min · Walk'
                  : '$legMin min · Public Transit');
          builtStops.add(
            buildCuratedStop(
              primary: m,
              alt: alt,
              timeRange: sched?.timeRange ?? '09:00 – 10:30',
              legMinutes: legMin,
              transitLabel: transitSummary,
            ),
          );
        }

        final savedMin = (cluster.distKm * 1.4).round().clamp(10, 45);
        builtPlans.add(
          CuratedDayPlan(
            dayTitle: 'Day ${cluster.day} · ${cluster.theme}',
            distance: '${cluster.distKm.toStringAsFixed(1)} km',
            saved: '${savedMin}m Saved',
            stops: builtStops,
          ),
        );
      }

      return PickedForYouCityPlanResult(
        multiDayPlans: builtPlans,
        stopDetails: stopDetails,
        drivingGuides: drivingGuides,
        stopCoords: stopCoords,
        stopMetaByKey: stopMetaByKey,
        heroImageAsset: pool.first.imageUrl,
      );
    } catch (_) {
      return PickedForYouCityPlanResult(
        errorMessage: 'Unable to load curated stops for $cityShort.',
      );
    }
  }

  static PickedStopMeta resolveStopMeta({
    required int dayIdx,
    required CuratedStop stop,
    required Set<String> swappedKeys,
    required bool usesStaticJakartaData,
    required Map<String, CityStopMeta> cityStopMetaByKey,
  }) {
    final isSwapped = swappedKeys.contains('$dayIdx-${stop.id}');
    final detailKey = isSwapped ? '${stop.id}-alt' : stop.id;
    final name = isSwapped ? stop.altName : stop.name;
    final area = isSwapped ? stop.altArea : stop.area;
    final img = isSwapped ? stop.altImageAsset : stop.imageAsset;
    final reason = isSwapped ? stop.altReason : stop.reason;

    if (!usesStaticJakartaData) {
      final dynamicMeta = cityStopMetaByKey[detailKey];
      return (
        detailKey: detailKey,
        serviceId: dynamicMeta?.serviceId ?? stop.id,
        name: name,
        area: area,
        img: img,
        reason: reason,
        baseHours: dynamicMeta?.baseHours ?? stop.openHours,
        durationMin: dynamicMeta?.durationMin ?? parseDurationMinutes(stop.duration),
      );
    }

    final lower = name.toLowerCase();
    String serviceId = detailKey;
    String baseHours = stop.openHours;
    int durationMin = parseDurationMinutes(stop.duration);

    if (isSwapped) {
      if (lower.contains('national museum')) {
        serviceId = 'monas-alt';
        baseHours = '08:00 – 16:00';
        durationMin = 90;
      } else if (lower.contains('lapangan banteng')) {
        serviceId = 'istiqlal-alt';
        baseHours = '06:00 – 21:00';
        durationMin = 75;
      } else if (lower.contains('bank indonesia')) {
        serviceId = 'museum-bi';
        baseHours = '08:00 – 15:30';
        durationMin = 90;
      } else if (lower.contains('glodok')) {
        serviceId = 'glodok';
        baseHours = '07:00 – 19:00';
        durationMin = 105;
      } else if (lower.contains('scbd') || lower.contains('ashta')) {
        serviceId = 'grand-indo-alt';
        baseHours = '10:00 – 23:00';
        durationMin = 150;
      } else if (lower.contains('sunda kelapa')) {
        serviceId = 'glodok-alt';
        baseHours = '06:00 – 18:00';
        durationMin = 90;
      } else if (lower.contains('jiexpo') || lower.contains('kemayoran')) {
        serviceId = 'ancol-alt';
        baseHours = '10:00 – 22:00';
        durationMin = 120;
      } else if (lower.contains('ragunan')) {
        serviceId = 'ragunan';
        baseHours = '07:00 – 16:00';
        durationMin = 150;
      } else if (lower.contains('grand indonesia')) {
        serviceId = 'grand-indo';
        baseHours = '10:00 – 22:00';
        durationMin = 150;
      }
    }

    return (
      detailKey: detailKey,
      serviceId: serviceId,
      name: name,
      area: area,
      img: img,
      reason: reason,
      baseHours: baseHours,
      durationMin: durationMin,
    );
  }

  static SmartDaySchedule computeScheduleForDay({
    required int dayIdx,
    required CuratedDayPlan plan,
    required PickedTransportKey modeKey,
    required String hotel,
    required String destination,
    required String transport,
    required String departureTimeStr,
    required Set<String> swappedKeys,
    required bool usesStaticJakartaData,
    required Map<String, CityStopMeta> cityStopMetaByKey,
  }) {
    final origin = SmartLoopService.resolveOriginCoords(hotel, destination);
    final dayDate = DateTime.now().add(Duration(days: dayIdx));
    final legMins = <int>[];
    final orderedStops = <({
      String id,
      String name,
      GeoCoord coord,
      String hours,
      int durationMin,
    })>[];

    for (final stop in plan.stops) {
      final meta = resolveStopMeta(
        dayIdx: dayIdx,
        stop: stop,
        swappedKeys: swappedKeys,
        usesStaticJakartaData: usesStaticJakartaData,
        cityStopMetaByKey: cityStopMetaByKey,
      );
      legMins.add(
        legMinutesForPickedMode(
          modeKey: modeKey,
          detailKey: meta.detailKey,
          baseMinutes: extractBaseLegMinutes(stop.transit),
        ),
      );
      orderedStops.add((
        id: meta.serviceId,
        name: meta.name,
        coord: SmartLoopService.resolveStopCoords(
          meta.serviceId,
          area: meta.area,
          city: destination,
        ),
        hours: meta.baseHours,
        durationMin: meta.durationMin,
      ));
    }
    legMins.add(
      legMinutesForPickedMode(
        modeKey: modeKey,
        detailKey: 'return',
        baseMinutes: 15,
      ),
    );

    final depMin = SmartLoopService.parseTimeMinutes(departureTimeStr) ?? (8 * 60);
    return SmartLoopService.buildOpeningAwareSchedule(
      origin: origin,
      orderedStops: orderedStops,
      travelMode: transport,
      departureMin: depMin,
      legMinsOverride: usesStaticJakartaData ? legMins : null,
      tripWeekday: dayDate.weekday,
      includeLunchBreak: true,
    );
  }

  static TransitGuide getTransitGuide({
    required String detailKey,
    required bool usesStaticJakartaData,
    required bool isMulti,
    required String hotel,
    required String cityShort,
    String? fromId,
    String? toId,
    String? fromName,
    String? toName,
  }) {
    if (usesStaticJakartaData) {
      if (!isMulti && detailKey == 'kota-tua') {
        return kKotaTuaSingleDayGuide;
      }
      return kPublicTransitGuides[detailKey] ?? kPublicTransitGuides['return']!;
    }
    final guide = SmartLoopService.cityDetailedTransitGuide(
      fromId: fromId ?? 'hotel',
      toId: toId ?? detailKey,
      fromName: fromName ?? hotel,
      toName: toName ?? hotel,
      city: cityShort,
    );
    return TransitGuide(
      how: guide.how,
      price: guide.price,
      transferNote: guide.transferNote,
      rides: guide.rides
          ?.map(
            (r) => TransitRide(line: r.line, route: r.route, fare: r.fare),
          )
          .toList(),
    );
  }

  static DrivingLegGuide getDrivingGuide({
    required String detailKey,
    required bool usesStaticJakartaData,
    required String cityShort,
    required String transport,
    required Map<String, DrivingLegGuide> cityDrivingGuides,
  }) {
    if (usesStaticJakartaData) {
      return kSingleDayDrivingGuides[detailKey] ??
          const DrivingLegGuide(
            via: 'City Arterial Route',
            parking: 'Designated Stop Parking',
            price: 'Rp 10.000',
            minutes: 12,
          );
    }
    if (detailKey == 'return') {
      return DrivingLegGuide(
        via: 'Via $cityShort Main Corridor',
        parking: 'Hotel Basement Parking',
        price: 'Included',
        minutes: 14,
      );
    }
    final mapped = cityDrivingGuides[detailKey];
    if (mapped != null) return mapped;
    final fee = SmartLoopService.parkingFeeIdrForStop(
      detailKey,
      city: cityShort,
      travelMode: transport,
    );
    return DrivingLegGuide(
      via: 'Via $cityShort Arterial Route',
      parking: 'Designated Stop Parking',
      price: fee <= 0 ? 'Free' : SmartLoopService.formatRupiah(fee),
      minutes: 14,
    );
  }

  static PickedDayCost calculateDayCost({
    required List<CuratedStop> stops,
    required int dayIdx,
    required PickedTransportKey modeKey,
    required String hotel,
    required String cityShort,
    required String transport,
    required bool isMulti,
    required bool usesStaticJakartaData,
    required Set<String> swappedKeys,
    required Map<String, CityStopMeta> cityStopMetaByKey,
    required Map<String, StopDetail> cityStopDetails,
    required Map<String, DrivingLegGuide> cityDrivingGuides,
  }) {
    int tickets = 0;
    int transit = 0;
    String prevId = 'hotel';
    String prevName = hotel;
    for (final stop in stops) {
      final meta = resolveStopMeta(
        dayIdx: dayIdx,
        stop: stop,
        swappedKeys: swappedKeys,
        usesStaticJakartaData: usesStaticJakartaData,
        cityStopMetaByKey: cityStopMetaByKey,
      );
      final detail = usesStaticJakartaData
          ? kStopDetails[meta.detailKey]
          : (cityStopDetails[meta.detailKey] ?? kStopDetails[meta.detailKey]);
      tickets += parseRupiah(detail?.fee);
      if (modeKey == PickedTransportKey.transit) {
        final guide = getTransitGuide(
          detailKey: meta.detailKey,
          usesStaticJakartaData: usesStaticJakartaData,
          isMulti: isMulti,
          hotel: hotel,
          cityShort: cityShort,
          fromId: prevId,
          toId: meta.serviceId,
          fromName: prevName,
          toName: meta.name,
        );
        transit += parseRupiah(guide.price);
      } else if (modeKey == PickedTransportKey.driving) {
        transit += parseRupiah(
          getDrivingGuide(
            detailKey: meta.detailKey,
            usesStaticJakartaData: usesStaticJakartaData,
            cityShort: cityShort,
            transport: transport,
            cityDrivingGuides: cityDrivingGuides,
          ).price,
        );
      }
      prevId = meta.serviceId;
      prevName = meta.name;
    }
    if (modeKey == PickedTransportKey.transit && stops.isNotEmpty) {
      final returnGuide = getTransitGuide(
        detailKey: 'return',
        usesStaticJakartaData: usesStaticJakartaData,
        isMulti: isMulti,
        hotel: hotel,
        cityShort: cityShort,
        fromId: prevId,
        toId: 'hotel',
        fromName: prevName,
        toName: hotel,
      );
      transit += parseRupiah(returnGuide.price);
    }
    return (tickets: tickets, transit: transit, total: tickets + transit);
  }

  static PickedDisplayMetrics computeDisplayMetrics({
    required int dayIdx,
    required CuratedDayPlan plan,
    required SmartDaySchedule schedule,
    required Set<String> swappedKeys,
    required String departureTimeStr,
    required String initialDepartureTime,
    required String hotel,
    required String destination,
    required String transport,
    required bool usesStaticJakartaData,
    required Map<String, CityStopMeta> cityStopMetaByKey,
  }) {
    final hasSwap = swappedKeys.any((k) => k.startsWith('$dayIdx-'));
    final depChanged = departureTimeStr != initialDepartureTime;
    final fallbackDist =
        double.tryParse(plan.distance.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
    if (!hasSwap && !depChanged) {
      return (
        distKm: fallbackDist,
        distance: plan.distance,
        saved: plan.saved,
      );
    }
    if (plan.stops.isEmpty) {
      return (distKm: 0.0, distance: '0.0 km', saved: '0m Saved');
    }

    final origin = SmartLoopService.resolveOriginCoords(hotel, destination);
    final travelMode = SmartLoopService.normalizeTravelMode(transport);
    final depMin = schedule.effectiveDepartureMin;
    final coords = [
      for (final stop in plan.stops)
        () {
          final meta = resolveStopMeta(
            dayIdx: dayIdx,
            stop: stop,
            swappedKeys: swappedKeys,
            usesStaticJakartaData: usesStaticJakartaData,
            cityStopMetaByKey: cityStopMetaByKey,
          );
          return SmartLoopService.resolveStopCoords(
            meta.serviceId,
            area: meta.area,
            city: destination,
          );
        }(),
    ];
    final currentMetrics = SmartLoopService.estimateLoopMetrics(
      origin: origin,
      coords: coords,
      travelMode: travelMode,
      departureMin: depMin,
    );

    int savedMin = 0;
    if (coords.length >= 4) {
      final zigzag = <GeoCoord>[
        coords[0],
        coords[2],
        coords[1],
        ...coords.sublist(3),
      ];
      final zigMetrics = SmartLoopService.estimateLoopMetrics(
        origin: origin,
        coords: zigzag,
        travelMode: travelMode,
        departureMin: depMin,
      );
      savedMin = zigMetrics.transitMin - currentMetrics.transitMin;
    } else if (coords.length == 3) {
      final altOrder = <GeoCoord>[coords[1], coords[0], coords[2]];
      final altMetrics = SmartLoopService.estimateLoopMetrics(
        origin: origin,
        coords: altOrder,
        travelMode: travelMode,
        departureMin: depMin,
      );
      savedMin = altMetrics.transitMin - currentMetrics.transitMin;
    }
    final savedLabel = savedMin >= 5
        ? '${savedMin}m Saved'
        : (currentMetrics.transitMin > 0 ? 'Optimal' : '0m Saved');

    return (
      distKm: currentMetrics.distKm,
      distance: '${currentMetrics.distKm.toStringAsFixed(1)} km',
      saved: savedLabel,
    );
  }
}
