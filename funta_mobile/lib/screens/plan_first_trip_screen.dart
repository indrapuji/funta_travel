import 'package:material_ui/material_ui.dart';
import '../models/user_profile_models.dart';
import '../repositories/destination_repository.dart';
import '../repositories/funta_api_repository.dart';
import '../services/smart_loop_service.dart';
import '../theme/funta_theme.dart';
import 'active_multi_day_trip_screen.dart';
import 'multi_day_create_trip_screen.dart';
import 'multi_day_itinerary_result_screen.dart';
import 'picked_for_you_screen.dart';
import 'single_day_choose_destinations_screen.dart';
import 'single_day_create_trip_screen.dart';
import 'single_day_itinerary_result_screen.dart';

enum _TripMode { single, multi }

enum _PlanStyle { picked, scratch }

class _CityAreaPreset {
  final String chip;
  final String area;
  final double x;
  final double y;
  final double lat;
  final double lng;

  const _CityAreaPreset({
    required this.chip,
    required this.area,
    required this.x,
    required this.y,
    required this.lat,
    required this.lng,
  });
}

class _CityStayPreset {
  final String label;
  final String name;
  final String area;
  final double x;
  final double y;
  final double lat;
  final double lng;

  const _CityStayPreset({
    required this.label,
    required this.name,
    required this.area,
    required this.x,
    required this.y,
    required this.lat,
    required this.lng,
  });
}

class _CityPreset {
  final String id;
  final String city;
  final String shortName;
  final String subtitle;
  final String imageAsset;
  final double centerLat;
  final double centerLng;
  final String labelNorth;
  final String labelCenter;
  final String labelSouth;
  final List<_CityAreaPreset> areas;
  final List<_CityStayPreset> stays;

  const _CityPreset({
    required this.id,
    required this.city,
    required this.shortName,
    required this.subtitle,
    required this.imageAsset,
    required this.centerLat,
    required this.centerLng,
    required this.labelNorth,
    required this.labelCenter,
    required this.labelSouth,
    required this.areas,
    required this.stays,
  });
}

class _DraftPin {
  final String name;
  final String area;
  final double x;
  final double y;
  final double lat;
  final double lng;

  const _DraftPin({
    required this.name,
    required this.area,
    required this.x,
    required this.y,
    required this.lat,
    required this.lng,
  });

  _DraftPin copyWith({
    String? name,
    String? area,
    double? x,
    double? y,
    double? lat,
    double? lng,
  }) {
    return _DraftPin(
      name: name ?? this.name,
      area: area ?? this.area,
      x: x ?? this.x,
      y: y ?? this.y,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
    );
  }
}

class _TransportOption {
  final String value;
  final String label;
  final IconData icon;

  const _TransportOption({
    required this.value,
    required this.label,
    required this.icon,
  });
}

class _PaceOption {
  final String value;
  final String label;
  final String sub;

  const _PaceOption({
    required this.value,
    required this.label,
    required this.sub,
  });
}

const List<_CityPreset> _kCityPresets = [
  _CityPreset(
    id: 'jakarta',
    city: 'Jakarta, Indonesia',
    shortName: 'Jakarta',
    subtitle: 'Capital',
    imageAsset: 'assets/images/dest_monas_jakarta_1797582601392.jpg',
    centerLat: -6.1950,
    centerLng: 106.8230,
    labelNorth: 'KOTA TUA',
    labelCenter: 'MONAS · THAMRIN',
    labelSouth: 'SUDIRMAN · SCBD',
    areas: [
      _CityAreaPreset(
        chip: 'Thamrin',
        area: 'Central Jakarta',
        x: 50,
        y: 44,
        lat: -6.1944,
        lng: 106.8229,
      ),
      _CityAreaPreset(
        chip: 'SCBD',
        area: 'South Jakarta',
        x: 54,
        y: 68,
        lat: -6.2250,
        lng: 106.8096,
      ),
      _CityAreaPreset(
        chip: 'Kota Tua',
        area: 'West Jakarta',
        x: 45,
        y: 24,
        lat: -6.1352,
        lng: 106.8133,
      ),
    ],
    stays: [
      _CityStayPreset(
        label: 'Thamrin Skyline',
        name: 'Thamrin Skyline Hotel, Jakarta',
        area: 'Central Jakarta',
        x: 50,
        y: 44,
        lat: -6.1950,
        lng: 106.8230,
      ),
      _CityStayPreset(
        label: 'SCBD Suites',
        name: 'SCBD Suites, South Jakarta',
        area: 'South Jakarta',
        x: 56,
        y: 68,
        lat: -6.2250,
        lng: 106.8096,
      ),
      _CityStayPreset(
        label: 'Kota Tua Stay',
        name: 'Kota Tua Heritage Stay, Jakarta',
        area: 'West Jakarta',
        x: 42,
        y: 25,
        lat: -6.1352,
        lng: 106.8133,
      ),
    ],
  ),
  _CityPreset(
    id: 'yogyakarta',
    city: 'Yogyakarta, Indonesia',
    shortName: 'Yogyakarta',
    subtitle: 'Temples',
    imageAsset: 'assets/images/trip_yogyakarta_borobudur_1797582605480.jpg',
    centerLat: -7.7956,
    centerLng: 110.3695,
    labelNorth: 'TUGU · UGM',
    labelCenter: 'MALIOBORO · KRATON',
    labelSouth: 'PRAWIROTAMAN',
    areas: [
      _CityAreaPreset(
        chip: 'Malioboro',
        area: 'Central Jogja',
        x: 50,
        y: 44,
        lat: -7.7926,
        lng: 110.3658,
      ),
      _CityAreaPreset(
        chip: 'Prawirotaman',
        area: 'South Jogja',
        x: 55,
        y: 68,
        lat: -7.8190,
        lng: 110.3688,
      ),
      _CityAreaPreset(
        chip: 'Tugu Station',
        area: 'North Jogja',
        x: 44,
        y: 25,
        lat: -7.7829,
        lng: 110.3670,
      ),
    ],
    stays: [
      _CityStayPreset(
        label: 'Malioboro Stay',
        name: 'Malioboro Heritage Hotel, Yogyakarta',
        area: 'Central Jogja',
        x: 50,
        y: 44,
        lat: -7.7926,
        lng: 110.3658,
      ),
      _CityStayPreset(
        label: 'Prawirotaman',
        name: 'Prawirotaman Boutique Villa, Yogyakarta',
        area: 'South Jogja',
        x: 55,
        y: 68,
        lat: -7.8190,
        lng: 110.3688,
      ),
      _CityStayPreset(
        label: 'Tugu Suites',
        name: 'Tugu Station Suites, Yogyakarta',
        area: 'North Jogja',
        x: 44,
        y: 25,
        lat: -7.7829,
        lng: 110.3670,
      ),
    ],
  ),
  _CityPreset(
    id: 'bandung',
    city: 'Bandung, Indonesia',
    shortName: 'Bandung',
    subtitle: 'Highlands',
    imageAsset: 'assets/images/dest_gedung_sate_bandung_1797841320463.jpg',
    centerLat: -6.9175,
    centerLng: 107.6191,
    labelNorth: 'DAGO · LEMBANG',
    labelCenter: 'BRAGA · ALUN-ALUN',
    labelSouth: 'PASKAL · CIBADUYUT',
    areas: [
      _CityAreaPreset(
        chip: 'Braga',
        area: 'Braga Center',
        x: 50,
        y: 44,
        lat: -6.9175,
        lng: 107.6095,
      ),
      _CityAreaPreset(
        chip: 'Dago',
        area: 'North Dago',
        x: 44,
        y: 25,
        lat: -6.8686,
        lng: 107.6186,
      ),
      _CityAreaPreset(
        chip: 'Pasir Kaliki',
        area: 'Pasir Kaliki',
        x: 56,
        y: 68,
        lat: -6.9147,
        lng: 107.5944,
      ),
    ],
    stays: [
      _CityStayPreset(
        label: 'Braga Heritage',
        name: 'Braga Heritage Hotel, Bandung',
        area: 'Braga Center',
        x: 50,
        y: 44,
        lat: -6.9175,
        lng: 107.6095,
      ),
      _CityStayPreset(
        label: 'Dago Highland',
        name: 'Dago Highland Resort, Bandung',
        area: 'North Dago',
        x: 44,
        y: 25,
        lat: -6.8686,
        lng: 107.6186,
      ),
      _CityStayPreset(
        label: 'Paskal Suites',
        name: 'Pasir Kaliki Suites, Bandung',
        area: 'Pasir Kaliki',
        x: 56,
        y: 68,
        lat: -6.9147,
        lng: 107.5944,
      ),
    ],
  ),
  _CityPreset(
    id: 'surabaya',
    city: 'Surabaya, Indonesia',
    shortName: 'Surabaya',
    subtitle: 'East Java',
    imageAsset: 'assets/images/dest_tugu_pahlawan_surabaya_1797841267342.jpg',
    centerLat: -7.2575,
    centerLng: 112.7521,
    labelNorth: 'KOTA LAMA · AMPEL',
    labelCenter: 'TUNJUNGAN · BALAI KOTA',
    labelSouth: 'GUBENG · DARMO',
    areas: [
      _CityAreaPreset(
        chip: 'Tunjungan',
        area: 'Central Surabaya',
        x: 50,
        y: 44,
        lat: -7.2620,
        lng: 112.7383,
      ),
      _CityAreaPreset(
        chip: 'Gubeng',
        area: 'Gubeng · Darmo',
        x: 56,
        y: 68,
        lat: -7.2654,
        lng: 112.7519,
      ),
      _CityAreaPreset(
        chip: 'Kota Lama',
        area: 'North Surabaya',
        x: 42,
        y: 25,
        lat: -7.2371,
        lng: 112.7381,
      ),
    ],
    stays: [
      _CityStayPreset(
        label: 'Tunjungan Stay',
        name: 'Tunjungan Plaza Hotel, Surabaya',
        area: 'Central Surabaya',
        x: 50,
        y: 44,
        lat: -7.2620,
        lng: 112.7383,
      ),
      _CityStayPreset(
        label: 'Gubeng Suites',
        name: 'Gubeng Station Suites, Surabaya',
        area: 'Gubeng · Darmo',
        x: 56,
        y: 68,
        lat: -7.2654,
        lng: 112.7519,
      ),
      _CityStayPreset(
        label: 'Kota Lama Stay',
        name: 'Kota Lama Heritage Stay, Surabaya',
        area: 'North Surabaya',
        x: 42,
        y: 25,
        lat: -7.2371,
        lng: 112.7381,
      ),
    ],
  ),
  _CityPreset(
    id: 'denpasar',
    city: 'Denpasar, Indonesia',
    shortName: 'Denpasar',
    subtitle: 'Bali',
    imageAsset: 'assets/images/dest_pantai_sanur_denpasar_1797841319598.jpg',
    centerLat: -8.6705,
    centerLng: 115.2126,
    labelNorth: 'UBUD CORRIDOR',
    labelCenter: 'RENON · PUPUTAN',
    labelSouth: 'SANUR · COAST',
    areas: [
      _CityAreaPreset(
        chip: 'Renon',
        area: 'Central Denpasar',
        x: 50,
        y: 44,
        lat: -8.6716,
        lng: 115.2335,
      ),
      _CityAreaPreset(
        chip: 'Sanur',
        area: 'Sanur Coast',
        x: 56,
        y: 68,
        lat: -8.6939,
        lng: 115.2623,
      ),
      _CityAreaPreset(
        chip: 'Seminyak Edge',
        area: 'West Denpasar',
        x: 42,
        y: 25,
        lat: -8.6815,
        lng: 115.1740,
      ),
    ],
    stays: [
      _CityStayPreset(
        label: 'Sanur Resort',
        name: 'Sanur Beachfront Resort, Denpasar',
        area: 'Sanur Coast',
        x: 56,
        y: 68,
        lat: -8.6939,
        lng: 115.2623,
      ),
      _CityStayPreset(
        label: 'Renon Suites',
        name: 'Renon Civic Suites, Denpasar',
        area: 'Central Denpasar',
        x: 50,
        y: 44,
        lat: -8.6716,
        lng: 115.2335,
      ),
      _CityStayPreset(
        label: 'Seminyak Edge',
        name: 'Seminyak Border Villa, Denpasar',
        area: 'West Denpasar',
        x: 42,
        y: 25,
        lat: -8.6815,
        lng: 115.1740,
      ),
    ],
  ),
];

const List<_TransportOption> _kTransportOptions = [
  _TransportOption(
    value: 'Public Transportation',
    label: 'Transit',
    icon: Icons.directions_transit_outlined,
  ),
  _TransportOption(
    value: 'Driving',
    label: 'Car',
    icon: Icons.directions_car_outlined,
  ),
  _TransportOption(
    value: 'Scooter',
    label: 'Scooter',
    icon: Icons.two_wheeler_rounded,
  ),
  _TransportOption(
    value: 'Walking',
    label: 'Walk',
    icon: Icons.directions_walk_rounded,
  ),
  _TransportOption(
    value: 'Cycling',
    label: 'Bike',
    icon: Icons.directions_bike_rounded,
  ),
];

const List<_PaceOption> _kPaceOptions = [
  _PaceOption(value: 'Relaxed', label: 'Relaxed', sub: '2–3 stops'),
  _PaceOption(value: 'Balanced', label: 'Balanced', sub: '4 stops'),
  _PaceOption(value: 'Packed', label: 'Packed', sub: '5–6 stops'),
];

class PlanFirstTripScreen extends StatefulWidget {
  final String initialDestination;
  final String initialTripName;
  final bool isFirstTrip;
  final VoidCallback? onBack;
  final TravelPreferencesData? initialPreferences;

  const PlanFirstTripScreen({
    super.key,
    this.initialDestination = 'Jakarta, Indonesia',
    this.initialTripName = 'My First Jakarta Escape',
    this.isFirstTrip = true,
    this.onBack,
    this.initialPreferences,
  });

  @override
  State<PlanFirstTripScreen> createState() => _PlanFirstTripScreenState();
}

class _PlanFirstTripScreenState extends State<PlanFirstTripScreen> {
  _TripMode _mode = _TripMode.single;
  _PlanStyle _planStyle = _PlanStyle.picked;

  late final TextEditingController _cityController;
  late final TextEditingController _hotelController;
  late final TextEditingController _tripNameController;

  DateTime _tripDate = DateTime(2026, 5, 14);
  TimeOfDay _startTime = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _returnTime = const TimeOfDay(hour: 21, minute: 0);
  DateTime _checkin = DateTime(2026, 5, 14);
  DateTime _checkout = DateTime(2026, 5, 16);
  int _days = 3;

  String _transport = 'Public Transportation';
  String _pace = 'Balanced';

  late double _lat;
  late double _lng;
  String? _pinBadgeText;
  bool _isLocating = false;
  bool _isGeneratingPicked = false;
  int _geoRequestId = 0;

  @override
  void initState() {
    super.initState();
    final initialCity = widget.initialDestination.trim().isNotEmpty
        ? widget.initialDestination.trim()
        : _kCityPresets.first.city;
    final preset = _getActivePreset(initialCity);
    final primaryStay = preset.stays.first;

    final rawInitialName = widget.initialTripName.trim();
    final resolvedTripName =
        rawInitialName.isEmpty || rawInitialName == 'My First Jakarta Escape'
            ? _getDefaultTripName(initialCity, _TripMode.single)
            : rawInitialName;

    _cityController = TextEditingController(text: initialCity);
    _hotelController = TextEditingController(text: primaryStay.name);
    _tripNameController = TextEditingController(text: resolvedTripName);
    _lat = primaryStay.lat;
    _lng = primaryStay.lng;

    final prefs = widget.initialPreferences;
    if (prefs != null) {
      switch (prefs.dailyPace) {
        case TravelDailyPace.relaxed:
          _pace = 'Relaxed';
          break;
        case TravelDailyPace.fast:
          _pace = 'Packed';
          break;
        case TravelDailyPace.balanced:
          _pace = 'Balanced';
          break;
      }
      switch (prefs.transport) {
        case TravelTransportMode.transit:
          _transport = 'Public Transportation';
          break;
        case TravelTransportMode.scooter:
          _transport = 'Scooter';
          break;
        case TravelTransportMode.car:
          _transport = 'Driving';
          break;
      }
      _startTime = prefs.earlyMorningStarts
          ? const TimeOfDay(hour: 8, minute: 0)
          : const TimeOfDay(hour: 9, minute: 30);
    }
  }

  @override
  void dispose() {
    _cityController.dispose();
    _hotelController.dispose();
    _tripNameController.dispose();
    super.dispose();
  }

  _CityPreset? _matchCityPreset(String rawCity) {
    final q = rawCity.trim().toLowerCase();
    if (q.isEmpty) return null;
    for (final p in _kCityPresets) {
      if (p.city.toLowerCase() == q) return p;
    }
    for (final p in _kCityPresets) {
      if (q.contains(p.shortName.toLowerCase()) ||
          p.city.toLowerCase().contains(q)) {
        return p;
      }
    }
    return null;
  }

  _CityPreset _getActivePreset(String cityVal) {
    return _matchCityPreset(cityVal) ?? _kCityPresets.first;
  }

  String _getDefaultTripName(String cityVal, _TripMode targetMode) {
    final short = cityVal.trim().split(',').first.trim();
    final safeShort = short.isEmpty ? 'Jakarta' : short;
    return targetMode == _TripMode.single
        ? '$safeShort Day Trip'
        : '$safeShort Adventure';
  }

  bool _isAnyDefaultTripName(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return true;
    for (final p in _kCityPresets) {
      if (trimmed == _getDefaultTripName(p.city, _TripMode.single) ||
          trimmed == _getDefaultTripName(p.city, _TripMode.multi)) {
        return true;
      }
    }
    return false;
  }

  int _toMinutes(TimeOfDay t) => t.hour * 60 + t.minute;

  TimeOfDay _fromMinutes(int total) {
    final clamped = total.clamp(0, 23 * 60 + 59);
    return TimeOfDay(hour: clamped ~/ 60, minute: clamped % 60);
  }

  double get _windowHours {
    final startMins = _toMinutes(_startTime);
    final endMins = _toMinutes(_returnTime);
    if (endMins <= startMins) return 3;
    return (((endMins - startMins) / 60) * 10).round() / 10;
  }

  String _formatHours(double value) {
    if (value == value.roundToDouble()) return value.round().toString();
    return value.toStringAsFixed(1);
  }

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String _formatTime(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  void _setMode(_TripMode nextMode) {
    setState(() {
      _mode = nextMode;
      if (_isAnyDefaultTripName(_tripNameController.text)) {
        _tripNameController.text =
            _getDefaultTripName(_cityController.text, nextMode);
      }
    });
  }

  void _selectCityCard(_CityPreset preset) {
    _geoRequestId += 1;
    final primaryStay = preset.stays.first;
    setState(() {
      _isLocating = false;
      _cityController.text = preset.city;
      _hotelController.text = primaryStay.name;
      _lat = primaryStay.lat;
      _lng = primaryStay.lng;
      _pinBadgeText = null;
      if (_isAnyDefaultTripName(_tripNameController.text)) {
        _tripNameController.text = _getDefaultTripName(preset.city, _mode);
      }
    });
  }

  void _selectQuickStay(_CityStayPreset stay) {
    _geoRequestId += 1;
    setState(() {
      _isLocating = false;
      _hotelController.text = stay.name;
      _lat = stay.lat;
      _lng = stay.lng;
      _pinBadgeText = null;
    });
  }

  void _applyMyLocationQuick() {
    final preset = _getActivePreset(_cityController.text);
    final reqId = ++_geoRequestId;
    setState(() => _isLocating = true);

    Future<void>.delayed(const Duration(milliseconds: 220), () {
      if (!mounted || _geoRequestId != reqId) return;
      final label =
          'My Current Location (${preset.areas.first.chip}, ${preset.shortName})';
      setState(() {
        _isLocating = false;
        _hotelController.text = label;
        _lat = preset.centerLat;
        _lng = preset.centerLng;
        _pinBadgeText =
            'GPS Location · ${_lat.toStringAsFixed(4)}, ${_lng.toStringAsFixed(4)}';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Starting point set to $label'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    });
  }

  Future<void> _pickSingleDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tripDate,
      firstDate: DateTime(2025, 1, 1),
      lastDate: DateTime(2030, 12, 31),
    );
    if (picked == null || !mounted) return;
    setState(() => _tripDate = picked);
  }

  Future<void> _pickStartTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _startTime,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _startTime = picked;
      final startMins = _toMinutes(picked);
      if (_toMinutes(_returnTime) <= startMins) {
        _returnTime = _fromMinutes(startMins + 180);
      }
    });
  }

  Future<void> _pickReturnTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _returnTime,
    );
    if (picked == null || !mounted) return;
    final startMins = _toMinutes(_startTime);
    if (_toMinutes(picked) <= startMins) {
      setState(() => _returnTime = _fromMinutes(startMins + 180));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Return time adjusted to stay after start time.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      setState(() => _returnTime = picked);
    }
  }

  Future<void> _pickCheckin() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _checkin,
      firstDate: DateTime(2025, 1, 1),
      lastDate: DateTime(2030, 12, 31),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _checkin = picked;
      _clampRange();
    });
  }

  Future<void> _pickCheckout() async {
    final maxCheckout = _checkin.add(const Duration(days: 6));
    final initial = _checkout.isBefore(_checkin)
        ? _checkin
        : _checkout.isAfter(maxCheckout)
            ? maxCheckout
            : _checkout;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: _checkin,
      lastDate: maxCheckout,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _checkout = picked;
      _clampRange();
    });
  }

  void _clampRange() {
    final c1 = DateTime(_checkin.year, _checkin.month, _checkin.day);
    final c2 = DateTime(_checkout.year, _checkout.month, _checkout.day);
    if (c2.isBefore(c1)) {
      _checkout = c1;
      _days = 1;
      return;
    }
    final rawDays = c2.difference(c1).inDays + 1;
    if (rawDays > 7) {
      _checkout = c1.add(const Duration(days: 6));
      _days = 7;
    } else {
      _days = rawDays.clamp(1, 7);
    }
  }

  Future<void> _openMapPickerModal() async {
    final preset = _getActivePreset(_cityController.text);
    final currentHotel = _hotelController.text.trim();
    _CityStayPreset? matchedStay;
    for (final s in preset.stays) {
      if (s.name.toLowerCase() == currentHotel.toLowerCase()) {
        matchedStay = s;
        break;
      }
    }
    final fallbackStay = preset.stays.first;
    final initialDraft = _DraftPin(
      name: currentHotel.isNotEmpty ? currentHotel : fallbackStay.name,
      area: matchedStay?.area ?? fallbackStay.area,
      x: matchedStay?.x ?? fallbackStay.x,
      y: matchedStay?.y ?? fallbackStay.y,
      lat: matchedStay?.lat ?? _lat,
      lng: matchedStay?.lng ?? _lng,
    );

    final result = await Navigator.of(context).push<_DraftPin>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => _LocationMapPickerModal(
          preset: preset,
          initialPin: initialDraft,
        ),
      ),
    );

    if (result == null || !mounted) return;
    _geoRequestId += 1;
    setState(() {
      _isLocating = false;
      _hotelController.text = result.name;
      _lat = result.lat;
      _lng = result.lng;
      _pinBadgeText =
          'Pinned on map · ${result.lat.toStringAsFixed(4)}, ${result.lng.toStringAsFixed(4)}';
    });
  }

  void _handleContinue() {
    final preset = _getActivePreset(_cityController.text);
    final resolvedCity = _cityController.text.trim().isNotEmpty
        ? _cityController.text.trim()
        : _kCityPresets.first.city;
    final resolvedHotel = _hotelController.text.trim().isNotEmpty
        ? _hotelController.text.trim()
        : preset.stays.first.name;
    final resolvedTripName = _tripNameController.text.trim().isNotEmpty
        ? _tripNameController.text.trim()
        : _getDefaultTripName(resolvedCity, _mode);

    if (_planStyle == _PlanStyle.picked) {
      String fmtTime(TimeOfDay t) =>
          '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
      if (SmartLoopService.isJakartaContext(city: resolvedCity)) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => PickedForYouScreen(
              isMulti: _mode == _TripMode.multi,
              totalDays: _mode == _TripMode.multi ? _days : 1,
              tripName: resolvedTripName,
              destination: resolvedCity,
              hotel: resolvedHotel,
              transport: _transport,
              departureTime: fmtTime(_startTime),
              returnTime:
                  _mode == _TripMode.multi ? '19:30' : fmtTime(_returnTime),
            ),
          ),
        );
      } else {
        _launchCityPickedRoute(
          resolvedCity: resolvedCity,
          resolvedHotel: resolvedHotel,
          resolvedTripName: resolvedTripName,
          departureStr: fmtTime(_startTime),
          returnStr: _mode == _TripMode.multi ? '19:30' : fmtTime(_returnTime),
        );
      }
    } else if (_mode == _TripMode.multi) {
      String fmtTime(TimeOfDay t) =>
          '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => MultiDayCreateTripScreen(
            initialDraft: MultiDayTripDraft(
              tripName: resolvedTripName,
              city: resolvedCity,
              hotel: resolvedHotel,
              checkin: _checkin,
              checkout: _checkout,
              days: _days,
              transport: _transport,
              pace: _pace,
              departureTime: fmtTime(_startTime),
            ),
          ),
        ),
      );
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => SingleDayCreateTripScreen(
            initialDraft: SingleDayTripDraft(
              tripName: resolvedTripName,
              city: resolvedCity,
              hotel: resolvedHotel,
              tripDate: _tripDate,
              departureTime: _startTime,
              returnTime: _returnTime,
              transport: _transport,
              pace: _pace,
            ),
          ),
        ),
      );
    }
  }

  Future<void> _launchCityPickedRoute({
    required String resolvedCity,
    required String resolvedHotel,
    required String resolvedTripName,
    required String departureStr,
    required String returnStr,
  }) async {
    if (_isGeneratingPicked) return;
    setState(() => _isGeneratingPicked = true);

    try {
      final cityShort = resolvedCity.split(',').first.trim();
      final results = await Future.wait([
        DestinationRepository.instance.fetchDestinations(
          city: cityShort,
          limit: 50,
        ),
        FuntaApiRepository.instance.fetchRoutePresets(city: cityShort),
      ]);
      if (!mounted) return;

      final resp = results[0] as PaginatedDestinationsResponse;
      final cityCatalog = resp.destinations;
      final presets = results[1] as List<Map<String, dynamic>>;

      final byId = <String, DestinationModel>{
        for (final d in cityCatalog) d.id: d,
      };
      final targetStops = _mode == _TripMode.multi
          ? (_days *
                  (_pace == 'Relaxed'
                      ? 2
                      : (_pace == 'Packed' ? 4 : 3)))
              .clamp(2, 20)
          : (_pace == 'Relaxed' ? 3 : (_pace == 'Packed' ? 5 : 4));

      final presetStopIds = <String>{};
      final orderedPresetIds = <String>[];
      for (final p in presets) {
        final rawIds = p['stop_ids'];
        if (rawIds is List) {
          for (final id in rawIds.whereType<String>()) {
            if (presetStopIds.add(id)) {
              orderedPresetIds.add(id);
            }
          }
        }
      }

      final prefs = widget.initialPreferences;
      final normalizedInterests = (prefs?.interests ?? const <String>[])
          .map((e) => e.trim().toLowerCase())
          .where((e) => e.isNotEmpty)
          .toList();

      double preferenceScore(DestinationModel m) {
        var score = m.rating;
        if (presetStopIds.contains(m.id)) {
          score += 0.25;
        }
        if (normalizedInterests.isNotEmpty) {
          final haystack =
              '${m.category} ${m.name} ${m.description}'.toLowerCase();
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
        if (prefs?.budget == TravelBudgetTier.budget) {
          if (m.ticketPriceIdr <= 50000) {
            score += 0.35;
          } else if (m.ticketPriceIdr > 150000) {
            score -= 0.25;
          }
        } else if (prefs?.budget == TravelBudgetTier.luxury) {
          if (m.ticketPriceIdr >= 100000 || m.rating >= 4.7) {
            score += 0.25;
          }
        }
        return score;
      }

      final selected = <DestinationModel>[];
      final seenIds = <String>{};
      if (normalizedInterests.isEmpty &&
          (prefs == null || prefs.budget == TravelBudgetTier.mid)) {
        for (final id in orderedPresetIds) {
          final model = byId[id];
          if (model != null && seenIds.add(id)) {
            selected.add(model);
          }
        }
      }
      final sortedCatalog = List<DestinationModel>.of(cityCatalog)
        ..sort((a, b) => preferenceScore(b).compareTo(preferenceScore(a)));
      for (final model in sortedCatalog) {
        if (selected.length >= targetStops) break;
        if (seenIds.add(model.id)) {
          selected.add(model);
        }
      }
      if (selected.length > targetStops) {
        selected.removeRange(targetStops, selected.length);
      }

      if (selected.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('No destinations found for $cityShort yet.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      final origin = SmartLoopService.resolveOriginCoords(
        resolvedHotel,
        cityShort,
      );
      final travelMode = SmartLoopService.normalizeTravelMode(_transport);
      final depMin =
          SmartLoopService.parseTimeMinutes(departureStr) ?? (8 * 60);

      if (_mode == _TripMode.multi) {
        final stops = selected.map((m) {
          final canvasPt = SmartLoopService.projectCityCoordToCanvas(
            lat: m.latitude,
            lng: m.longitude,
            city: cityShort,
          );
          return ActiveTripStop(
            id: m.id,
            name: m.name,
            area: m.district.isNotEmpty ? '${m.district}, ${m.city}' : m.city,
            durationMin: m.estimatedVisitMins,
            hours: SmartLoopService.normalizeHoursLabel(m.openHours),
            imageAsset: m.imageUrl,
            mapCoord: Offset(canvasPt.dx, canvasPt.dy),
          );
        }).toList();

        final clusters = SmartLoopService.clusterStopsIntoDays<ActiveTripStop>(
          stops: stops,
          dayCount: _days,
          origin: origin,
          travelMode: travelMode,
          idOf: (s) => s.id,
          areaOf: (s) => s.area,
          hoursOf: (s) => s.hours,
          departureMin: depMin,
          city: cityShort,
        );

        final dayPlans = clusters
            .map(
              (c) => ActiveTripDayPlan(
                day: c.day,
                theme: c.theme,
                distKm: c.distKm,
                transitMin: c.transitMin,
                stops: c.stops,
              ),
            )
            .toList();

        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => MultiDayItineraryResultScreen(
              draft: MultiDayTripDraft(
                tripName: resolvedTripName,
                city: resolvedCity,
                hotel: resolvedHotel,
                checkin: _checkin,
                checkout: _checkout,
                days: dayPlans.length,
                transport: _transport,
                pace: _pace,
                departureTime: departureStr,
              ),
              dayPlans: dayPlans,
            ),
          ),
        );
      } else {
        final rawStops = selected.map((m) {
          return SingleDayDestinationItem(
            id: m.id,
            name: m.name,
            address:
                m.district.isNotEmpty ? '${m.district}, ${m.city}' : m.city,
            rating: m.rating,
            durationMin: m.estimatedVisitMins,
            hours: SmartLoopService.normalizeHoursLabel(m.openHours),
            fee: m.formattedTicketPrice,
            cat: m.category,
            area: m.district.isNotEmpty ? m.district : m.city,
            img: m.imageUrl,
            desc: m.description,
          );
        }).toList();

        final coords = rawStops
            .map(
              (s) => SmartLoopService.resolveStopCoords(
                s.id,
                area: s.area,
                city: cityShort,
              ),
            )
            .toList();
        final order = SmartLoopService.optimizeLoopIndices(
          origin: origin,
          coords: coords,
          hoursList: rawStops.map((s) => s.hours).toList(),
          departureMin: depMin,
        );
        final orderedStops = [for (final idx in order) rawStops[idx]];

        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => SingleDayItineraryResultScreen(
              draft: SingleDayTripDraft(
                tripName: resolvedTripName,
                city: resolvedCity,
                hotel: resolvedHotel,
                tripDate: _tripDate,
                departureTime: _startTime,
                returnTime: _returnTime,
                transport: _transport,
                pace: _pace,
              ),
              selectedStops: orderedStops,
            ),
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to generate picked route right now.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isGeneratingPicked = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final matchedPreset = _matchCityPreset(_cityController.text);
    final activePreset = _getActivePreset(_cityController.text);
    final shortCity = _cityController.text.trim().split(',').first.trim();
    final displayShortCity =
        shortCity.isNotEmpty ? shortCity : activePreset.shortName;
    final nights = (_days - 1).clamp(0, 6);
    final stepPillLabel = _planStyle == _PlanStyle.picked
        ? 'Step 1 / 2'
        : _mode == _TripMode.single
            ? 'Step 1 / 4'
            : 'Step 1 / 5';
    final styleTag =
        _planStyle == _PlanStyle.picked ? 'FUNTA Picked' : 'Scratch';
    final summaryText = _mode == _TripMode.single
        ? '$displayShortCity · 1 Day · $styleTag · $_pace'
        : '$displayShortCity · $_days Days · $styleTag · $_pace';

    return Scaffold(
      backgroundColor: FuntaColors.surface,
      body: Stack(
        children: [
          Column(
            children: [
              // Sticky Header
              Container(
                decoration: BoxDecoration(
                  color: FuntaColors.surface.withValues(alpha: 0.95),
                  border: Border(
                    bottom: BorderSide(
                      color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
                    ),
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: widget.onBack ??
                              () => Navigator.of(context).maybePop(),
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            color: FuntaColors.onSurface,
                            size: 22,
                          ),
                          tooltip: 'Back to Home',
                          visualDensity: VisualDensity.compact,
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                widget.isFirstTrip
                                    ? 'Plan Your First Trip'
                                    : 'Plan Your Trip',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: FuntaColors.onSurface,
                                ),
                              ),
                              Text(
                                _mode == _TripMode.single
                                    ? 'Single-Day Smart Route'
                                    : 'Multi-Day Smart Route',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: FuntaColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: FuntaColors.primaryFixed,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            stepPillLabel,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onPrimaryFixedVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Main Scrollable Body
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 148),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Hero Intro Card
                      _buildHeroCard(),
                      const SizedBox(height: 24),

                      // Switcher 1: Trip Duration Mode
                      _buildSectionLabel(
                        title: 'How long is your trip?',
                        hint: 'Pick 1 mode',
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _buildModeCard(
                              active: _mode == _TripMode.single,
                              icon: Icons.today_outlined,
                              title: 'Single-Day',
                              subtitle: '1 day · hourly loop',
                              onTap: () => _setMode(_TripMode.single),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildModeCard(
                              active: _mode == _TripMode.multi,
                              icon: Icons.date_range_outlined,
                              title: 'Multi-Day',
                              subtitle: '2–7 days · daily loops',
                              onTap: () => _setMode(_TripMode.multi),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Switcher 2: Planning Style
                      _buildSectionLabel(
                        title: 'How do you want to plan?',
                        hint: 'Pick your vibe',
                      ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _buildPlanStyleCard(
                              active: _planStyle == _PlanStyle.picked,
                              icon: Icons.auto_awesome_rounded,
                              badge: 'Best',
                              title: 'FUNTA Picked For You',
                              subtitle:
                                  'Zero guesswork · top spots auto-routed',
                              onTap: () => setState(
                                () => _planStyle = _PlanStyle.picked,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildPlanStyleCard(
                              active: _planStyle == _PlanStyle.scratch,
                              icon: Icons.tune_rounded,
                              title: 'Build From Scratch',
                              subtitle: 'Your picks · custom pace & order',
                              onTap: () => setState(
                                () => _planStyle = _PlanStyle.scratch,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Step 1: Where & Starting Point
                      _buildStepHeader(
                        stepNumber: '1',
                        title: 'Where & Starting Point',
                        trailing: const Text(
                          'Required',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: FuntaColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildCityCardsStrip(matchedPreset),
                      const SizedBox(height: 14),
                      _buildCityAndStayCard(activePreset),
                      const SizedBox(height: 24),

                      // Step 2: Date & Time Window / Travel Dates
                      _buildStepHeader(
                        stepNumber: '2',
                        title: _mode == _TripMode.single
                            ? 'Date & Time Window'
                            : 'Travel Dates',
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: FuntaColors.tertiaryFixed,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            _mode == _TripMode.single
                                ? '1 Day · ${_formatHours(_windowHours)}h Window'
                                : '$_days Day${_days > 1 ? 's' : ''} · $nights Night${nights != 1 ? 's' : ''}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onTertiaryFixed,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _mode == _TripMode.single
                          ? _buildSingleDateCard()
                          : _buildMultiDateCard(),
                      const SizedBox(height: 24),

                      // Step 3: Transport & Daily Pace
                      _buildStepHeader(
                        stepNumber: '3',
                        title: 'Transport & Daily Pace',
                        trailing: const Text(
                          'Route style',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: FuntaColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildTransportAndPaceCard(),
                      const SizedBox(height: 24),

                      // Optional Trip Name
                      const Text.rich(
                        TextSpan(
                          text: 'Trip name ',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: FuntaColors.onSurface,
                          ),
                          children: [
                            TextSpan(
                              text: '(optional)',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                                color: FuntaColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: FuntaColors.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: FuntaColors.outlineVariant
                                .withValues(alpha: 0.4),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF202033)
                                  .withValues(alpha: 0.06),
                              blurRadius: 24,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: _tripNameController,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: FuntaColors.onSurface,
                          ),
                          decoration: InputDecoration(
                            hintText: _getDefaultTripName(
                              _cityController.text,
                              _mode,
                            ),
                            prefixIcon: const Icon(
                              Icons.edit_outlined,
                              size: 18,
                              color: FuntaColors.outline,
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Sticky Bottom Action Bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: FuntaColors.surface.withValues(alpha: 0.96),
                border: Border(
                  top: BorderSide(
                    color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
                  ),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 14, 24, 14),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              summaryText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: FuntaColors.onSurfaceVariant,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _planStyle == _PlanStyle.picked
                                ? 'Curated & optimized'
                                : 'Custom circular route',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: FuntaColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed:
                              _isGeneratingPicked ? null : _handleContinue,
                          style: FilledButton.styleFrom(
                            backgroundColor: FuntaColors.primaryContainer,
                            foregroundColor: FuntaColors.onPrimaryContainer,
                            padding: const EdgeInsets.symmetric(
                              vertical: 16,
                              horizontal: 24,
                            ),
                            shape: const StadiumBorder(),
                            elevation: 4,
                            shadowColor:
                                const Color(0xFF202033).withValues(alpha: 0.14),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _isGeneratingPicked
                                    ? 'Building Smart Loop...'
                                    : _planStyle == _PlanStyle.picked
                                        ? "See FUNTA's Picked Route"
                                        : _mode == _TripMode.multi
                                            ? 'Set Up Multi-Day Trip'
                                            : 'Choose Destinations',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: 8),
                              _isGeneratingPicked
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: FuntaColors.onPrimaryContainer,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 20,
                                    ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCard() {
    return Container(
      height: 190,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: FuntaColors.primary,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF202033).withValues(alpha: 0.1),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: FuntaColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.loop_rounded,
                      size: 14,
                      color: FuntaColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _mode == _TripMode.single
                          ? 'Circular 1-Day Route'
                          : 'Circular Daily Routes',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color:
                      FuntaColors.surfaceContainerLowest.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  _mode == _TripMode.single
                      ? '1 Day'
                      : '$_days Day${_days > 1 ? 's' : ''}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onPrimary,
                  ),
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _planStyle == _PlanStyle.picked
                    ? (widget.isFirstTrip
                        ? 'Plan your first route with FUNTA'
                        : 'Let FUNTA curate your next route')
                    : (widget.isFirstTrip
                        ? 'Build your first smart route in seconds'
                        : 'Build your smart route in seconds'),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 20,
                  height: 1.25,
                  fontWeight: FontWeight.w800,
                  color: FuntaColors.onPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _planStyle == _PlanStyle.picked
                    ? 'Top-rated local spots near your starting point, auto-ordered by opening hours & shortest travel.'
                    : 'Start & end at your stay. FUNTA organizes your stops by opening hours and shortest travel time.',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  fontWeight: FontWeight.w500,
                  color: FuntaColors.onPrimary.withValues(alpha: 0.9),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel({required String title, required String hint}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: FuntaColors.onSurface,
            ),
          ),
          Text(
            hint,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: FuntaColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeCard({
    required bool active,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: active
              ? FuntaColors.surfaceContainerLowest
              : FuntaColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: active
                ? FuntaColors.primary
                : FuntaColors.outlineVariant.withValues(alpha: 0.4),
            width: active ? 2 : 1,
          ),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: const Color(0xFF202033).withValues(alpha: 0.06),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: active
                    ? FuntaColors.primaryFixed
                    : FuntaColors.surfaceContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 20,
                color:
                    active ? FuntaColors.primary : FuntaColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color:
                          active ? FuntaColors.primary : FuntaColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: FuntaColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlanStyleCard({
    required bool active,
    required IconData icon,
    String? badge,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: active
              ? FuntaColors.surfaceContainerLowest
              : FuntaColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: active
                ? FuntaColors.primary
                : FuntaColors.outlineVariant.withValues(alpha: 0.4),
            width: active ? 2 : 1,
          ),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: const Color(0xFF202033).withValues(alpha: 0.06),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: active
                        ? FuntaColors.primaryFixed
                        : FuntaColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    size: 20,
                    color: active
                        ? FuntaColors.primary
                        : FuntaColors.onSurfaceVariant,
                  ),
                ),
                if (badge != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: FuntaColors.tertiaryFixed,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      badge,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.onTertiaryFixed,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                height: 1.2,
                fontWeight: FontWeight.w700,
                color: active ? FuntaColors.primary : FuntaColors.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 11,
                height: 1.3,
                fontWeight: FontWeight.w600,
                color: FuntaColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepHeader({
    required String stepNumber,
    required String title,
    required Widget trailing,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: FuntaColors.primaryFixed,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  stepNumber,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onPrimaryFixedVariant,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        trailing,
      ],
    );
  }

  Widget _buildCityCardsStrip(_CityPreset? matchedPreset) {
    return SizedBox(
      height: 136,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _kCityPresets.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final preset = _kCityPresets[index];
          final active = matchedPreset?.id == preset.id;
          return InkWell(
            onTap: () => _selectCityCard(preset),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: 108,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: FuntaColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: active ? FuntaColors.primary : Colors.transparent,
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF202033).withValues(alpha: 0.06),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          preset.imageAsset,
                          height: 80,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      if (active)
                        Positioned(
                          top: 6,
                          right: 6,
                          child: Container(
                            width: 20,
                            height: 20,
                            decoration: const BoxDecoration(
                              color: FuntaColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              size: 13,
                              color: FuntaColors.onPrimary,
                            ),
                          ),
                        ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 6, 4, 2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          preset.shortName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.15,
                            fontWeight: FontWeight.w700,
                            color: FuntaColors.onSurface,
                          ),
                        ),
                        Text(
                          preset.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: FuntaColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCityAndStayCard(_CityPreset activePreset) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF202033).withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Destination City',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: FuntaColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            decoration: BoxDecoration(
              color: FuntaColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
              ),
            ),
            child: TextField(
              controller: _cityController,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: FuntaColors.onSurface,
              ),
              decoration: const InputDecoration(
                prefixIcon: Icon(
                  Icons.location_city_rounded,
                  size: 18,
                  color: FuntaColors.primary,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
              ),
              onChanged: (_) {
                _geoRequestId += 1;
                setState(() => _isLocating = false);
              },
            ),
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: FuntaColors.surfaceContainer),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.hotel_rounded,
                    size: 17,
                    color: FuntaColors.primary,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'Hotel / Starting Point',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: FuntaColors.onSurface,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: FuntaColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  _mode == _TripMode.single
                      ? 'Start & End Point'
                      : 'Start & End Daily',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: FuntaColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: FuntaColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
                    ),
                  ),
                  child: TextField(
                    controller: _hotelController,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: FuntaColors.onSurface,
                    ),
                    decoration: const InputDecoration(
                      prefixIcon: Icon(
                        Icons.pin_drop_outlined,
                        size: 18,
                        color: FuntaColors.outline,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                    onChanged: (_) {
                      _geoRequestId += 1;
                      setState(() => _isLocating = false);
                    },
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: _openMapPickerModal,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: FuntaColors.primaryFixed,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.map_outlined,
                        size: 16,
                        color: FuntaColors.onPrimaryFixedVariant,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Pick',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.onPrimaryFixedVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (_pinBadgeText != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: FuntaColors.primaryFixed.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: FuntaColors.primary.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    size: 15,
                    color: FuntaColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _pinBadgeText!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: FuntaColors.onPrimaryFixedVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _openMapPickerModal,
                    child: const Text(
                      'Adjust',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              InkWell(
                onTap: _applyMyLocationQuick,
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: FuntaColors.tertiaryFixed.withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.my_location_rounded,
                        size: 13,
                        color: FuntaColors.onTertiaryFixed,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _isLocating ? 'Locating...' : 'Based on My Location',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.onTertiaryFixed,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              ...activePreset.stays.map((stay) {
                final active = _hotelController.text.trim().toLowerCase() ==
                    stay.name.toLowerCase();
                return InkWell(
                  onTap: () => _selectQuickStay(stay),
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: active
                          ? FuntaColors.primaryFixed.withValues(alpha: 0.65)
                          : FuntaColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      stay.label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: active
                            ? FuntaColors.onPrimaryFixedVariant
                            : FuntaColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSingleDateCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF202033).withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Trip Date',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: FuntaColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          InkWell(
            onTap: _pickSingleDate,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: FuntaColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
                ),
              ),
              child: Text(
                _formatDate(_tripDate),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: FuntaColors.onSurface,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildPickerTile(
                  icon: Icons.schedule_rounded,
                  label: 'Start Time',
                  value: _formatTime(_startTime),
                  valueSize: 16,
                  onTap: _pickStartTime,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildPickerTile(
                  icon: Icons.nightlight_round,
                  label: 'Return By',
                  value: _formatTime(_returnTime),
                  valueSize: 16,
                  onTap: _pickReturnTime,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMultiDateCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF202033).withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildPickerTile(
              icon: Icons.calendar_today_outlined,
              label: 'Check-in',
              value: _formatDate(_checkin),
              valueSize: 13,
              onTap: _pickCheckin,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildPickerTile(
              icon: Icons.event_outlined,
              label: 'Check-out',
              value: _formatDate(_checkout),
              valueSize: 13,
              onTap: _pickCheckout,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPickerTile({
    required IconData icon,
    required String label,
    required String value,
    required double valueSize,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: FuntaColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 15, color: FuntaColors.primary),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: FuntaColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: valueSize,
                fontWeight: FontWeight.w700,
                color: FuntaColors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransportAndPaceCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF202033).withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Transport Mode',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: FuntaColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: _kTransportOptions.map((opt) {
              final active = _transport == opt.value;
              final isLast = opt == _kTransportOptions.last;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: isLast ? 0 : 6),
                  child: InkWell(
                    onTap: () => setState(() => _transport = opt.value),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 4,
                      ),
                      decoration: BoxDecoration(
                        color: active
                            ? FuntaColors.primaryFixed.withValues(alpha: 0.65)
                            : FuntaColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: active
                              ? FuntaColors.primary
                              : FuntaColors.outlineVariant
                                  .withValues(alpha: 0.3),
                          width: active ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            opt.icon,
                            size: 19,
                            color: active
                                ? FuntaColors.primary
                                : FuntaColors.onSurfaceVariant,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            opt.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight:
                                  active ? FontWeight.w700 : FontWeight.w600,
                              color: active
                                  ? FuntaColors.onPrimaryFixedVariant
                                  : FuntaColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: FuntaColors.surfaceContainer),
          const SizedBox(height: 12),
          const Text(
            'Daily Pace',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: FuntaColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: _kPaceOptions.map((opt) {
              final active = _pace == opt.value;
              final isLast = opt == _kPaceOptions.last;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: isLast ? 0 : 8),
                  child: InkWell(
                    onTap: () => setState(() => _pace = opt.value),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 6,
                      ),
                      decoration: BoxDecoration(
                        color: active
                            ? FuntaColors.primaryFixed.withValues(alpha: 0.65)
                            : FuntaColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: active
                              ? FuntaColors.primary
                              : FuntaColors.outlineVariant
                                  .withValues(alpha: 0.3),
                          width: active ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            opt.label,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: active
                                  ? FuntaColors.onPrimaryFixedVariant
                                  : FuntaColors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            opt.sub,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: active
                                  ? FuntaColors.onPrimaryFixedVariant
                                      .withValues(alpha: 0.8)
                                  : FuntaColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _LocationMapPickerModal extends StatefulWidget {
  final _CityPreset preset;
  final _DraftPin initialPin;

  const _LocationMapPickerModal({
    required this.preset,
    required this.initialPin,
  });

  @override
  State<_LocationMapPickerModal> createState() =>
      _LocationMapPickerModalState();
}

class _LocationMapPickerModalState extends State<_LocationMapPickerModal> {
  late _DraftPin _draftPin;
  late final TextEditingController _nameController;
  bool _isLocating = false;
  int _geoRequestId = 0;

  @override
  void initState() {
    super.initState();
    _draftPin = widget.initialPin;
    _nameController = TextEditingController(text: _draftPin.name);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _setDraftPin(_DraftPin next) {
    _geoRequestId += 1;
    setState(() {
      _isLocating = false;
      _draftPin = next;
      _nameController.text = next.name;
    });
  }

  void _useMyLocation() {
    final reqId = ++_geoRequestId;
    setState(() => _isLocating = true);
    Future<void>.delayed(const Duration(milliseconds: 220), () {
      if (!mounted || _geoRequestId != reqId) return;
      final label =
          'My Current Location (${widget.preset.areas.first.chip}, ${widget.preset.shortName})';
      final next = _DraftPin(
        name: label,
        area: 'Current GPS',
        x: 50,
        y: 46,
        lat: widget.preset.centerLat,
        lng: widget.preset.centerLng,
      );
      setState(() {
        _isLocating = false;
        _draftPin = next;
        _nameController.text = next.name;
      });
    });
  }

  void _handleMapTap(TapDownDetails details, BoxConstraints constraints) {
    final width = constraints.maxWidth;
    final height = constraints.maxHeight;
    if (width <= 0 || height <= 0) return;

    final xPct = ((details.localPosition.dx / width) * 100).clamp(10.0, 90.0);
    final yPct = ((details.localPosition.dy / height) * 100).clamp(18.0, 82.0);
    final lat = widget.preset.centerLat + (0.5 - yPct / 100) * 0.12;
    final lng = widget.preset.centerLng + (xPct / 100 - 0.5) * 0.10;
    final area = yPct < 34
        ? widget.preset.labelNorth
        : yPct > 60
            ? widget.preset.labelSouth
            : widget.preset.labelCenter;

    _setDraftPin(
      _DraftPin(
        name: 'Custom Pin · $area',
        area: area,
        x: xPct,
        y: yPct,
        lat: lat,
        lng: lng,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FuntaColors.surfaceContainerLow,
      body: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final h = constraints.maxHeight;
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (d) => _handleMapTap(d, constraints),
                  child: Stack(
                    children: [
                      // Vector Map Canvas
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _VectorCityMapPainter(
                            labelNorth: widget.preset.labelNorth,
                            labelCenter: widget.preset.labelCenter,
                            labelSouth: widget.preset.labelSouth,
                          ),
                        ),
                      ),

                      // Preset Stay Pins
                      ...widget.preset.stays.map((stay) {
                        final selected = _draftPin.name.toLowerCase() ==
                            stay.name.toLowerCase();
                        return Positioned(
                          left: (stay.x / 100) * w - 60,
                          top: (stay.y / 100) * h - 15,
                          child: GestureDetector(
                            onTap: () => _setDraftPin(
                              _DraftPin(
                                name: stay.name,
                                area: stay.area,
                                x: stay.x,
                                y: stay.y,
                                lat: stay.lat,
                                lng: stay.lng,
                              ),
                            ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: FuntaColors.surfaceContainerLowest,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: selected
                                      ? FuntaColors.primary
                                      : FuntaColors.outlineVariant
                                          .withValues(alpha: 0.6),
                                  width: selected ? 1.5 : 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF202033)
                                        .withValues(alpha: 0.08),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.hotel_rounded,
                                    size: 14,
                                    color: FuntaColors.primary,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    stay.label,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: FuntaColors.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),

                      // Active Selected Pin
                      Positioned(
                        left: (_draftPin.x / 100) * w - 24,
                        top: (_draftPin.y / 100) * h - 52,
                        child: IgnorePointer(
                          child: Column(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: FuntaColors.primary
                                      .withValues(alpha: 0.22),
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: const BoxDecoration(
                                    color: FuntaColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.location_on_rounded,
                                    size: 22,
                                    color: FuntaColors.onPrimary,
                                  ),
                                ),
                              ),
                              Transform.translate(
                                offset: const Offset(0, -6),
                                child: Transform.rotate(
                                  angle: 0.785398,
                                  child: Container(
                                    width: 10,
                                    height: 10,
                                    color: FuntaColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Top Floating Header + Area Chips
                      SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  InkWell(
                                    onTap: () => Navigator.of(context).pop(),
                                    borderRadius: BorderRadius.circular(999),
                                    child: Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: FuntaColors
                                            .surfaceContainerLowest
                                            .withValues(alpha: 0.95),
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(0xFF202033)
                                                .withValues(alpha: 0.08),
                                            blurRadius: 14,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: const Icon(
                                        Icons.close_rounded,
                                        size: 20,
                                        color: FuntaColors.onSurface,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: FuntaColors
                                            .surfaceContainerLowest
                                            .withValues(alpha: 0.95),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(0xFF202033)
                                                .withValues(alpha: 0.08),
                                            blurRadius: 14,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        children: [
                                          Text(
                                            'Pin Start in ${widget.preset.shortName}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                              color: FuntaColors.onSurface,
                                            ),
                                          ),
                                          const Text(
                                            'Tap anywhere on map or use GPS',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: FuntaColors.primary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 48),
                                ],
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                height: 34,
                                child: ListView(
                                  scrollDirection: Axis.horizontal,
                                  children: [
                                    InkWell(
                                      onTap: _useMyLocation,
                                      borderRadius: BorderRadius.circular(999),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                        ),
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: FuntaColors.tertiaryFixed,
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.my_location_rounded,
                                              size: 15,
                                              color:
                                                  FuntaColors.onTertiaryFixed,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              _isLocating
                                                  ? 'Locating...'
                                                  : 'Based on My Location',
                                              style: const TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color:
                                                    FuntaColors.onTertiaryFixed,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    ...widget.preset.areas.map((areaItem) {
                                      final active =
                                          _draftPin.area == areaItem.area;
                                      return Padding(
                                        padding:
                                            const EdgeInsets.only(right: 8),
                                        child: InkWell(
                                          onTap: () => _setDraftPin(
                                            _DraftPin(
                                              name:
                                                  '${areaItem.area} Hub, ${widget.preset.shortName}',
                                              area: areaItem.area,
                                              x: areaItem.x,
                                              y: areaItem.y,
                                              lat: areaItem.lat,
                                              lng: areaItem.lng,
                                            ),
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                            ),
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              color: active
                                                  ? FuntaColors.primary
                                                  : FuntaColors
                                                      .surfaceContainerLowest
                                                      .withValues(alpha: 0.95),
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                            child: Text(
                                              areaItem.chip,
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: active
                                                    ? FontWeight.w700
                                                    : FontWeight.w600,
                                                color: active
                                                    ? FuntaColors.onPrimary
                                                    : FuntaColors
                                                        .onSurfaceVariant,
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    }),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          // Bottom Confirmation Sheet
          Container(
            decoration: BoxDecoration(
              color: FuntaColors.surfaceContainerLowest,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF202033).withValues(alpha: 0.1),
                  blurRadius: 28,
                  offset: const Offset(0, -6),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: FuntaColors.outlineVariant,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'SELECTED START POINT',
                          style: TextStyle(
                            fontSize: 11,
                            letterSpacing: 0.6,
                            fontWeight: FontWeight.w700,
                            color: FuntaColors.primary,
                          ),
                        ),
                        Flexible(
                          child: Text(
                            '${_draftPin.area} · ${_draftPin.lat.toStringAsFixed(4)}, ${_draftPin.lng.toStringAsFixed(4)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: FuntaColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: FuntaColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color:
                              FuntaColors.outlineVariant.withValues(alpha: 0.5),
                        ),
                      ),
                      child: TextField(
                        controller: _nameController,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.onSurface,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Name this starting point...',
                          prefixIcon: Icon(
                            Icons.edit_location_alt_outlined,
                            size: 18,
                            color: FuntaColors.primary,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () {
                          final chosenName = _nameController.text.trim();
                          Navigator.of(context).pop(
                            _draftPin.copyWith(
                              name: chosenName.isNotEmpty
                                  ? chosenName
                                  : _draftPin.name,
                            ),
                          );
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: FuntaColors.primary,
                          foregroundColor: FuntaColors.onPrimary,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: const StadiumBorder(),
                        ),
                        child: const Text(
                          'Confirm Starting Location',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VectorCityMapPainter extends CustomPainter {
  final String labelNorth;
  final String labelCenter;
  final String labelSouth;

  const _VectorCityMapPainter({
    required this.labelNorth,
    required this.labelCenter,
    required this.labelSouth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 390;
    final sy = size.height / 700;

    // Base fill
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = FuntaColors.surfaceContainerLow,
    );

    // Southern district shape
    final southPath = Path()
      ..moveTo(-20 * sx, 490 * sy)
      ..cubicTo(
        60 * sx,
        470 * sy,
        110 * sx,
        520 * sy,
        190 * sx,
        505 * sy,
      )
      ..cubicTo(
        270 * sx,
        490 * sy,
        330 * sx,
        530 * sy,
        420 * sx,
        500 * sy,
      )
      ..lineTo(420 * sx, 720 * sy)
      ..lineTo(-20 * sx, 720 * sy)
      ..close();
    canvas.drawPath(southPath, Paint()..color = FuntaColors.surfaceVariant);

    // Soft zone ellipses
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(145 * sx, 220 * sy),
        width: 230 * sx,
        height: 150 * sy,
      ),
      Paint()..color = const Color(0xFFEAE6FF),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(280 * sx, 320 * sy),
        width: 180 * sx,
        height: 120 * sy,
      ),
      Paint()..color = const Color(0xFFECE8FF),
    );

    // Grid lines
    final gridPaint = Paint()
      ..color = FuntaColors.surfaceVariant
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    for (final y in [150.0, 260.0, 370.0]) {
      canvas.drawLine(
        Offset(0, y * sy),
        Offset(390 * sx, y * sy),
        gridPaint,
      );
    }
    for (final x in [85.0, 195.0, 305.0]) {
      canvas.drawLine(
        Offset(x * sx, 0),
        Offset(x * sx, 520 * sy),
        gridPaint,
      );
    }

    // Curved roads
    final road1 = Path()
      ..moveTo(35 * sx, 110 * sy)
      ..cubicTo(
        115 * sx,
        180 * sy,
        160 * sx,
        255 * sy,
        255 * sx,
        335 * sy,
      )
      ..cubicTo(
        295 * sx,
        368 * sy,
        335 * sx,
        425 * sy,
        365 * sx,
        495 * sy,
      );
    canvas.drawPath(
      road1,
      Paint()
        ..color = FuntaColors.surfaceContainerLowest
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );

    final road2 = Path()
      ..moveTo(320 * sx, 80 * sy)
      ..cubicTo(
        240 * sx,
        150 * sy,
        190 * sx,
        235 * sy,
        145 * sx,
        345 * sy,
      )
      ..cubicTo(
        115 * sx,
        410 * sy,
        125 * sx,
        455 * sy,
        170 * sx,
        500 * sy,
      );
    canvas.drawPath(
      road2,
      Paint()
        ..color = FuntaColors.surfaceContainerLowest
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );

    // City district labels
    _drawLabel(
      canvas,
      text: labelNorth,
      center: Offset(195 * sx, 135 * sy),
      color: FuntaColors.outline,
      weight: FontWeight.w600,
    );
    _drawLabel(
      canvas,
      text: labelCenter,
      center: Offset(195 * sx, 275 * sy),
      color: FuntaColors.primary,
      weight: FontWeight.w700,
    );
    _drawLabel(
      canvas,
      text: labelSouth,
      center: Offset(200 * sx, 425 * sy),
      color: FuntaColors.outline,
      weight: FontWeight.w600,
    );
  }

  void _drawLabel(
    Canvas canvas, {
    required String text,
    required Offset center,
    required Color color,
    required FontWeight weight,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: weight,
          color: color,
          letterSpacing: 0.5,
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout();
    tp.paint(
      canvas,
      Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _VectorCityMapPainter oldDelegate) {
    return oldDelegate.labelNorth != labelNorth ||
        oldDelegate.labelCenter != labelCenter ||
        oldDelegate.labelSouth != labelSouth;
  }
}
