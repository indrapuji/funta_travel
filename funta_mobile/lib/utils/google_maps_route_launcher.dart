import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/destination_coordinate_registry.dart';
import '../services/smart_loop_service.dart';

/// Maps Funta transport labels to Google Maps Directions URL `travelmode` values.
String googleMapsTravelMode(String transport) {
  final m = transport.trim().toLowerCase();
  if (m.contains('walk') || m.contains('foot') || m.contains('jalan')) {
    return 'walking';
  }
  if (m.contains('cycl') ||
      m.contains('bicycle') ||
      m.contains('bike') ||
      m.contains('sepeda')) {
    return 'bicycling';
  }
  if (m.contains('driv') ||
      m.contains('drive') ||
      m.contains('car') ||
      m.contains('rental') ||
      m.contains('mobil') ||
      m.contains('ride') ||
      m.contains('taxi') ||
      m.contains('grab') ||
      m.contains('gojek')) {
    return 'driving';
  }
  return 'transit';
}

String? _lookupCoordQuery(String id) {
  final fromRegistry = DestinationCoordinateRegistry.lookupQuery(id);
  if (fromRegistry != null) return fromRegistry;
  final fromLoop = SmartLoopService.exactCoordForId(id);
  if (fromLoop != null) {
    return '${fromLoop.lat.toStringAsFixed(6)},${fromLoop.lng.toStringAsFixed(6)}';
  }
  return null;
}

/// Resolves a stop or anchor into a precise GPS coordinate or place query for Google Maps.
String resolveGoogleMapsPlaceQuery({
  required String id,
  required String name,
  String? city,
}) {
  final normId = id.trim().toLowerCase();
  final cleanName = name.trim();
  final lowerName = cleanName.toLowerCase();
  final inferredCity = (city != null && city.trim().isNotEmpty)
      ? city.split(',').first.trim()
      : SmartLoopService.inferCityFromContext(
          hotel: normId == 'hotel' ? cleanName : null,
          tripName: cleanName,
          stopIds: [normId],
        );

  if (normId == 'hotel') {
    final hotelCoord = SmartLoopService.resolveOriginCoords(
      cleanName,
      inferredCity,
    );
    final isKnownCityOrHotel = lowerName.isEmpty ||
        lowerName.contains('thamrin') ||
        lowerName.contains('scbd') ||
        lowerName.contains('kota tua') ||
        lowerName.contains('malioboro') ||
        lowerName.contains('braga') ||
        lowerName.contains('tunjungan') ||
        lowerName.contains('sanur') ||
        lowerName.contains('yogyakarta') ||
        lowerName.contains('bandung') ||
        lowerName.contains('surabaya') ||
        lowerName.contains('denpasar') ||
        lowerName.contains('jakarta');
    if (isKnownCityOrHotel) {
      return '${hotelCoord.lat.toStringAsFixed(6)},${hotelCoord.lng.toStringAsFixed(6)}';
    }
    if (lowerName.contains(inferredCity.toLowerCase())) {
      return cleanName;
    }
    return '$cleanName, $inferredCity, Indonesia';
  }

  final byId = _lookupCoordQuery(normId);
  if (byId != null) return byId;

  String? matchedSlug;
  if (lowerName.contains('monas') || lowerName.contains('monumen nasional')) {
    matchedSlug = 'monas';
  } else if (lowerName.contains('national museum') ||
      lowerName.contains('museum nasional')) {
    matchedSlug = 'monas-alt';
  } else if (lowerName.contains('istiqlal')) {
    matchedSlug = 'istiqlal';
  } else if (lowerName.contains('cathedral') ||
      lowerName.contains('katedral')) {
    matchedSlug = 'cathedral';
  } else if (lowerName.contains('lapangan banteng')) {
    matchedSlug = 'lapangan-banteng';
  } else if (lowerName.contains('kota tua') || lowerName.contains('batavia')) {
    matchedSlug = 'kota-tua';
  } else if (lowerName.contains('glodok')) {
    matchedSlug = 'glodok';
  } else if (lowerName.contains('sunda kelapa')) {
    matchedSlug = 'sunda-kelapa';
  } else if (lowerName.contains('macan')) {
    matchedSlug = 'museum-macan';
  } else if (lowerName.contains('dufan') ||
      lowerName.contains('dunia fantasi')) {
    matchedSlug = 'dest_jkt_06';
  } else if (lowerName.contains('ancol')) {
    matchedSlug = 'ancol';
  } else if (lowerName.contains('taman mini') || lowerName.contains('tmii')) {
    matchedSlug = 'tmii';
  } else if (lowerName.contains('ragunan')) {
    matchedSlug = 'ragunan';
  } else if (lowerName.contains('hutan kota') ||
      lowerName.contains('gbk') ||
      lowerName.contains('gelora bung karno') ||
      lowerName.contains('senayan park')) {
    matchedSlug = 'gbk-senayan';
  } else if (lowerName.contains('plaza senayan') ||
      lowerName.contains('senayan city')) {
    matchedSlug = 'dest_jkt_19';
  } else if (lowerName.contains('pasir putih')) {
    matchedSlug = 'dest_jkt_10';
  } else if (lowerName.contains('pik')) {
    matchedSlug = 'pik-cove';
  } else if (lowerName.contains('grand indonesia') ||
      lowerName.contains('bundaran hi')) {
    matchedSlug = 'grand-indo';
  } else if (lowerName.contains('scbd') || lowerName.contains('ashta')) {
    matchedSlug = 'scbd';
  } else if (lowerName.contains('sabang')) {
    matchedSlug = 'dest_jkt_09';
  } else if (lowerName.contains('ismail marzuki')) {
    matchedSlug = 'dest_jkt_14';
  } else if (lowerName.contains('tebet')) {
    matchedSlug = 'dest_jkt_16';
  } else if (lowerName.contains('setu babakan')) {
    matchedSlug = 'dest_jkt_17';
  } else if (lowerName.contains('blok m') || lowerName.contains('melawai')) {
    matchedSlug = 'dest_jkt_18';
  } else if (lowerName.contains('kepulauan seribu')) {
    matchedSlug = 'dest_jkt_20';
  }
  if (matchedSlug != null) {
    final matchedQuery = _lookupCoordQuery(matchedSlug);
    if (matchedQuery != null) return matchedQuery;
  }

  if (cleanName.isEmpty) {
    final c = SmartLoopService.resolveStopCoords(normId, city: inferredCity);
    return '${c.lat.toStringAsFixed(6)},${c.lng.toStringAsFixed(6)}';
  }
  if (lowerName.contains(inferredCity.toLowerCase())) return cleanName;
  return '$cleanName, $inferredCity, Indonesia';
}

/// Resolves a stop or anchor into finite latitude/longitude coordinates for map rendering.
({double lat, double lng}) resolvePlaceCoordinates({
  required String id,
  required String name,
  String? city,
}) {
  final query = resolveGoogleMapsPlaceQuery(id: id, name: name, city: city);
  final parts = query.split(',');
  if (parts.length == 2) {
    final lat = double.tryParse(parts[0].trim());
    final lng = double.tryParse(parts[1].trim());
    if (lat != null && lng != null && lat.isFinite && lng.isFinite) {
      return (lat: lat, lng: lng);
    }
  }
  final fallback = SmartLoopService.resolveStopCoords(
    id,
    city: city ??
        SmartLoopService.inferCityFromContext(
          hotel: id.trim().toLowerCase() == 'hotel' ? name : null,
          tripName: name,
          stopIds: [id],
        ),
  );
  return (lat: fallback.lat, lng: fallback.lng);
}

Future<void> _launchGoogleMapsUri(
  BuildContext context,
  Uri uri,
) async {
  try {
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Could not open Google Maps.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Could not open Google Maps.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }
}

/// Launches Google Maps turn-by-turn directions for a single leg (`from -> to`)
/// preserving the trip's transport mode (`walking`, `bicycling`, `driving`, `transit`).
Future<void> launchGoogleMapsLeg(
  BuildContext context, {
  required String fromId,
  required String fromName,
  required String toId,
  required String toName,
  required String transport,
  String? city,
}) async {
  final resolvedCity = city ??
      SmartLoopService.inferCityFromContext(
        hotel: fromId == 'hotel'
            ? fromName
            : (toId == 'hotel' ? toName : null),
        stopIds: [fromId, toId],
      );
  final queryParams = <String, String>{
    'api': '1',
    'origin': resolveGoogleMapsPlaceQuery(
      id: fromId,
      name: fromName,
      city: resolvedCity,
    ),
    'destination': resolveGoogleMapsPlaceQuery(
      id: toId,
      name: toName,
      city: resolvedCity,
    ),
    'travelmode': googleMapsTravelMode(transport),
  };

  final uri = Uri.https('www.google.com', '/maps/dir/', queryParams);
  await _launchGoogleMapsUri(context, uri);
}

/// Launches Google Maps with the full circular route (`hotel -> stops -> hotel`)
/// and exact transport mode.
///
/// Note: Google Maps URL API does not support multi-stop `waypoints` when
/// `travelmode=transit`. In transit mode, this opens the active/next leg
/// (`activeLegIdx`) cleanly so Google Maps shows public transit directions
/// without dropping or failing the route.
Future<void> launchGoogleMapsCircularRoute(
  BuildContext context, {
  required String hotel,
  required List<({String id, String name})> stops,
  required String transport,
  int activeLegIdx = 0,
  String? city,
}) async {
  final resolvedCity = city ??
      SmartLoopService.inferCityFromContext(
        hotel: hotel,
        stopIds: stops.map((s) => s.id).toList(),
      );
  if (stops.isEmpty) {
    final hotelQuery = resolveGoogleMapsPlaceQuery(
      id: 'hotel',
      name: hotel,
      city: resolvedCity,
    );
    final uri = Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': hotelQuery,
      'travelmode': googleMapsTravelMode(transport),
    });
    await _launchGoogleMapsUri(context, uri);
    return;
  }

  final travelMode = googleMapsTravelMode(transport);

  if (travelMode == 'transit') {
    final safeIdx = activeLegIdx.clamp(0, stops.length);
    final fromId = safeIdx == 0 ? 'hotel' : stops[safeIdx - 1].id;
    final fromName = safeIdx == 0 ? hotel : stops[safeIdx - 1].name;
    final toId = safeIdx >= stops.length ? 'hotel' : stops[safeIdx].id;
    final toName = safeIdx >= stops.length ? hotel : stops[safeIdx].name;

    await launchGoogleMapsLeg(
      context,
      fromId: fromId,
      fromName: fromName,
      toId: toId,
      toName: toName,
      transport: transport,
      city: resolvedCity,
    );
    return;
  }

  final hotelQuery = resolveGoogleMapsPlaceQuery(
    id: 'hotel',
    name: hotel,
    city: resolvedCity,
  );
  final waypointQueries = stops
      .map(
        (s) => resolveGoogleMapsPlaceQuery(
          id: s.id,
          name: s.name,
          city: resolvedCity,
        ),
      )
      .toList();

  final queryParams = <String, String>{
    'api': '1',
    'origin': hotelQuery,
    'destination': hotelQuery,
    'waypoints': waypointQueries.join('|'),
    'travelmode': travelMode,
  };

  final uri = Uri.https('www.google.com', '/maps/dir/', queryParams);
  await _launchGoogleMapsUri(context, uri);
}
