import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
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
  if (m.contains('motor') || m.contains('scooter')) {
    return 'two-wheeler';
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

const Map<String, String> _kPlaceCoordsById = {
  // Slug IDs & alternate IDs used in active trip / itinerary screens
  'monas': '-6.175392,106.827153',
  'monas-alt': '-6.176400,106.821600',
  'istiqlal': '-6.170200,106.831400',
  'istiqlal-alt': '-6.170600,106.835000',
  'lapangan-banteng': '-6.170600,106.835000',
  'cathedral': '-6.169100,106.833000',
  'kota-tua': '-6.135200,106.813300',
  'kota-tua-alt': '-6.143600,106.812400',
  'glodok': '-6.143600,106.812400',
  'glodok-alt': '-6.120500,106.808700',
  'sunda-kelapa': '-6.120500,106.808700',
  'museum-macan': '-6.191200,106.768600',
  'ancol': '-6.125600,106.838800',
  'ancol-alt': '-6.157300,106.854800',
  'kemayoran': '-6.157300,106.854800',
  'tmii': '-6.302400,106.895200',
  'taman-mini': '-6.302400,106.895200',
  'tmii-alt': '-6.312500,106.820200',
  'ragunan': '-6.312500,106.820200',
  'gbk-senayan': '-6.213400,106.803500',
  'senayan-park': '-6.213400,106.803500',
  'pik-cove': '-6.096800,106.741800',
  'grand-indo': '-6.195000,106.819900',
  'bundaran-hi': '-6.195000,106.819900',
  'grand-indo-alt': '-6.213400,106.803500',
  'scbd': '-6.224800,106.807600',
  'scbd-alt': '-6.195000,106.819900',

  // Full IDs from assets/mock/destinations_db.json
  'dest_jkt_01': '-6.175392,106.827153',
  'dest_jkt_02': '-6.135200,106.813300',
  'dest_jkt_03': '-6.125600,106.838800',
  'dest_jkt_04': '-6.302400,106.895200',
  'dest_jkt_05': '-6.170200,106.831400',
  'dest_jkt_06': '-6.125300,106.833500',
  'dest_jkt_07': '-6.195000,106.819900',
  'dest_jkt_08': '-6.312500,106.820200',
  'dest_jkt_09': '-6.186900,106.824500',
  'dest_jkt_10': '-6.077200,106.737600',
  'dest_jkt_11': '-6.191200,106.768600',
  'dest_jkt_12': '-6.176400,106.821600',
  'dest_jkt_13': '-6.169100,106.833000',
  'dest_jkt_14': '-6.189500,106.838900',
  'dest_jkt_15': '-6.213400,106.803500',
  'dest_jkt_16': '-6.238900,106.853200',
  'dest_jkt_17': '-6.340800,106.826600',
  'dest_jkt_18': '-6.244200,106.798600',
  'dest_jkt_19': '-6.225900,106.799500',
  'dest_jkt_20': '-5.746900,106.614700',
};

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

  final byId = _kPlaceCoordsById[normId];
  if (byId != null) return byId;

  final smartCoord = SmartLoopService.exactCoordForId(normId);
  if (smartCoord != null) {
    return '${smartCoord.lat.toStringAsFixed(6)},${smartCoord.lng.toStringAsFixed(6)}';
  }

  if (lowerName.contains('monas') || lowerName.contains('monumen nasional')) {
    return _kPlaceCoordsById['monas']!;
  }
  if (lowerName.contains('national museum') ||
      lowerName.contains('museum nasional')) {
    return _kPlaceCoordsById['monas-alt']!;
  }
  if (lowerName.contains('istiqlal')) {
    return _kPlaceCoordsById['istiqlal']!;
  }
  if (lowerName.contains('cathedral') || lowerName.contains('katedral')) {
    return _kPlaceCoordsById['cathedral']!;
  }
  if (lowerName.contains('lapangan banteng')) {
    return _kPlaceCoordsById['lapangan-banteng']!;
  }
  if (lowerName.contains('kota tua') || lowerName.contains('batavia')) {
    return _kPlaceCoordsById['kota-tua']!;
  }
  if (lowerName.contains('glodok')) {
    return _kPlaceCoordsById['glodok']!;
  }
  if (lowerName.contains('sunda kelapa')) {
    return _kPlaceCoordsById['sunda-kelapa']!;
  }
  if (lowerName.contains('macan')) {
    return _kPlaceCoordsById['museum-macan']!;
  }
  if (lowerName.contains('dufan') || lowerName.contains('dunia fantasi')) {
    return _kPlaceCoordsById['dest_jkt_06']!;
  }
  if (lowerName.contains('ancol')) {
    return _kPlaceCoordsById['ancol']!;
  }
  if (lowerName.contains('taman mini') || lowerName.contains('tmii')) {
    return _kPlaceCoordsById['tmii']!;
  }
  if (lowerName.contains('ragunan')) {
    return _kPlaceCoordsById['ragunan']!;
  }
  if (lowerName.contains('hutan kota') ||
      lowerName.contains('gbk') ||
      lowerName.contains('gelora bung karno') ||
      lowerName.contains('senayan park')) {
    return _kPlaceCoordsById['gbk-senayan']!;
  }
  if (lowerName.contains('plaza senayan') ||
      lowerName.contains('senayan city')) {
    return _kPlaceCoordsById['dest_jkt_19']!;
  }
  if (lowerName.contains('pasir putih')) {
    return _kPlaceCoordsById['dest_jkt_10']!;
  }
  if (lowerName.contains('pik')) {
    return _kPlaceCoordsById['pik-cove']!;
  }
  if (lowerName.contains('grand indonesia') ||
      lowerName.contains('bundaran hi')) {
    return _kPlaceCoordsById['grand-indo']!;
  }
  if (lowerName.contains('scbd') || lowerName.contains('ashta')) {
    return _kPlaceCoordsById['scbd']!;
  }
  if (lowerName.contains('sabang')) {
    return _kPlaceCoordsById['dest_jkt_09']!;
  }
  if (lowerName.contains('ismail marzuki')) {
    return _kPlaceCoordsById['dest_jkt_14']!;
  }
  if (lowerName.contains('tebet')) {
    return _kPlaceCoordsById['dest_jkt_16']!;
  }
  if (lowerName.contains('setu babakan')) {
    return _kPlaceCoordsById['dest_jkt_17']!;
  }
  if (lowerName.contains('blok m') || lowerName.contains('melawai')) {
    return _kPlaceCoordsById['dest_jkt_18']!;
  }
  if (lowerName.contains('kepulauan seribu')) {
    return _kPlaceCoordsById['dest_jkt_20']!;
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
/// preserving the trip's transport mode (`walking`, `bicycling`, `driving`, `transit`, `two-wheeler`).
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
