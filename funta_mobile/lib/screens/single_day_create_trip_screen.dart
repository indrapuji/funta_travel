import 'dart:math' as math;
import 'dart:ui' show FontFeature, ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../repositories/funta_api_repository.dart';
import '../services/smart_loop_service.dart';
import '../theme/funta_theme.dart';
import '../widgets/funta_smart_image.dart';
import 'single_day_choose_destinations_screen.dart';

const Color _kInverseSurface = Color(0xFF2F2F42);

class SingleDayTripDraft {
  final String tripName;
  final String city;
  final String hotel;
  final String? endLocation;
  final DateTime tripDate;
  final TimeOfDay departureTime;
  final TimeOfDay returnTime;
  final String transport;
  final String pace;

  const SingleDayTripDraft({
    required this.tripName,
    required this.city,
    required this.hotel,
    this.endLocation,
    required this.tripDate,
    required this.departureTime,
    required this.returnTime,
    required this.transport,
    required this.pace,
  });

  SingleDayTripDraft copyWith({
    String? tripName,
    String? city,
    String? hotel,
    String? endLocation,
    bool clearEndLocation = false,
    DateTime? tripDate,
    TimeOfDay? departureTime,
    TimeOfDay? returnTime,
    String? transport,
    String? pace,
  }) {
    return SingleDayTripDraft(
      tripName: tripName ?? this.tripName,
      city: city ?? this.city,
      hotel: hotel ?? this.hotel,
      endLocation: clearEndLocation ? null : (endLocation ?? this.endLocation),
      tripDate: tripDate ?? this.tripDate,
      departureTime: departureTime ?? this.departureTime,
      returnTime: returnTime ?? this.returnTime,
      transport: transport ?? this.transport,
      pace: pace ?? this.pace,
    );
  }

  Map<String, dynamic> toJson() => {
        'trip_name': tripName,
        'city': city,
        'hotel': hotel,
        if (endLocation != null && endLocation!.trim().isNotEmpty)
          'end_location': endLocation!.trim(),
        'trip_date_ms': tripDate.millisecondsSinceEpoch,
        'departure_hour': departureTime.hour,
        'departure_minute': departureTime.minute,
        'return_hour': returnTime.hour,
        'return_minute': returnTime.minute,
        'transport': transport,
        'pace': pace,
      };

  factory SingleDayTripDraft.fromJson(Map<String, dynamic> json) {
    final dateMs = (json['trip_date_ms'] as num?)?.toInt();
    final rawEnd = (json['end_location'] as String?)?.trim();
    return SingleDayTripDraft(
      tripName: (json['trip_name'] as String?) ?? '',
      city: (json['city'] as String?) ?? 'Jakarta, Indonesia',
      hotel: (json['hotel'] as String?) ?? '',
      endLocation: (rawEnd != null && rawEnd.isNotEmpty) ? rawEnd : null,
      tripDate: dateMs != null
          ? DateTime.fromMillisecondsSinceEpoch(dateMs)
          : DateTime.now(),
      departureTime: TimeOfDay(
        hour: (json['departure_hour'] as num?)?.toInt() ?? 8,
        minute: (json['departure_minute'] as num?)?.toInt() ?? 0,
      ),
      returnTime: TimeOfDay(
        hour: (json['return_hour'] as num?)?.toInt() ?? 20,
        minute: (json['return_minute'] as num?)?.toInt() ?? 0,
      ),
      transport: (json['transport'] as String?) ?? 'Public Transportation',
      pace: (json['pace'] as String?) ?? 'Balanced',
    );
  }
}

class _StayOption {
  final String name;
  final String subtitle;

  const _StayOption({
    required this.name,
    required this.subtitle,
  });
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
  final String stops;

  const _PaceOption({
    required this.value,
    required this.label,
    required this.stops,
  });
}

const List<_TransportOption> _kTransportOptions = [
  _TransportOption(
    value: 'Driving',
    label: 'Driving',
    icon: Icons.directions_car_outlined,
  ),
  _TransportOption(
    value: 'Walking',
    label: 'Walking',
    icon: Icons.directions_walk_rounded,
  ),
  _TransportOption(
    value: 'Cycling',
    label: 'Cycling',
    icon: Icons.directions_bike_rounded,
  ),
  _TransportOption(
    value: 'Public Transportation',
    label: 'Public Transit',
    icon: Icons.directions_transit_outlined,
  ),
];

const List<_PaceOption> _kPaceOptions = [
  _PaceOption(value: 'Relaxed', label: 'Relaxed', stops: '2–3 stops'),
  _PaceOption(value: 'Balanced', label: 'Balanced', stops: '4 stops'),
  _PaceOption(value: 'Packed', label: 'Packed', stops: '5–6 stops'),
];

class SingleDayCreateTripScreen extends StatefulWidget {
  final SingleDayTripDraft? initialDraft;
  final VoidCallback? onBack;
  final ValueChanged<SingleDayTripDraft>? onContinue;

  const SingleDayCreateTripScreen({
    super.key,
    this.initialDraft,
    this.onBack,
    this.onContinue,
  });

  @override
  State<SingleDayCreateTripScreen> createState() =>
      _SingleDayCreateTripScreenState();
}

class _SingleDayCreateTripScreenState extends State<SingleDayCreateTripScreen> {
  static const String _defaultCity = 'Jakarta, Indonesia';
  static const String _defaultTransport = 'Public Transportation';
  static const String _defaultPace = 'Balanced';

  late final TextEditingController _tripNameController;
  late final TextEditingController _cityController;
  late final TextEditingController _hotelController;

  late DateTime _tripDate;
  late TimeOfDay _departureTime;
  late TimeOfDay _returnTime;
  late String _transport;
  late String _pace;

  @override
  void initState() {
    super.initState();
    final d = widget.initialDraft;
    final initialCity = (d != null && d.city.trim().isNotEmpty)
        ? d.city.trim()
        : _defaultCity;
    final initialCityShort = initialCity.split(',').first.trim();
    final safeInitialCityShort =
        initialCityShort.isNotEmpty ? initialCityShort : 'Jakarta';
    _tripNameController = TextEditingController(
      text: (d != null && d.tripName.trim().isNotEmpty)
          ? d.tripName.trim()
          : '$safeInitialCityShort Day Trip',
    );
    _cityController = TextEditingController(text: initialCity);
    _hotelController = TextEditingController(
      text: (d != null && d.hotel.trim().isNotEmpty)
          ? d.hotel.trim()
          : SmartLoopService.defaultStayForCity(safeInitialCityShort),
    );
    _tripDate = d?.tripDate ?? DateTime(2026, 5, 14);
    _departureTime = d?.departureTime ?? const TimeOfDay(hour: 8, minute: 0);
    _returnTime = d?.returnTime ?? const TimeOfDay(hour: 21, minute: 0);
    _transport = (d != null && _isValidTransport(d.transport))
        ? d.transport
        : _defaultTransport;
    _pace = (d != null && _isValidPace(d.pace)) ? d.pace : _defaultPace;

    _normalizeTimeWindow();
  }

  @override
  void dispose() {
    _tripNameController.dispose();
    _cityController.dispose();
    _hotelController.dispose();
    super.dispose();
  }

  bool _isValidTransport(String value) {
    return value == 'Driving' ||
        value == 'Walking' ||
        value == 'Cycling' ||
        value == 'Public Transportation';
  }

  bool _isValidPace(String value) {
    return value == 'Relaxed' || value == 'Balanced' || value == 'Packed';
  }

  int _toMinutes(TimeOfDay t) => t.hour * 60 + t.minute;

  TimeOfDay _fromMinutes(int total) {
    final clamped = total.clamp(0, 23 * 60 + 59);
    return TimeOfDay(hour: clamped ~/ 60, minute: clamped % 60);
  }

  void _normalizeTimeWindow() {
    final startMins = _toMinutes(_departureTime);
    final endMins = _toMinutes(_returnTime);
    if (endMins <= startMins) {
      final adjusted = math.min(23 * 60 + 59, startMins + 180);
      _returnTime = _fromMinutes(adjusted);
    }
  }

  double get _windowHours {
    final startMins = _toMinutes(_departureTime);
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

  String _formatTime(TimeOfDay t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String get _resolvedTripName {
    final val = _tripNameController.text.trim();
    return val.isNotEmpty ? val : '$_cityShort Day Trip';
  }

  String get _resolvedCity {
    final val = _cityController.text.trim();
    return val.isNotEmpty ? val : _defaultCity;
  }

  String get _resolvedHotel {
    final val = _hotelController.text.trim();
    return val.isNotEmpty
        ? val
        : SmartLoopService.defaultStayForCity(_cityShort);
  }

  String get _hotelShort {
    final first = _resolvedHotel.split(',').first.trim();
    return first.isNotEmpty ? first : _resolvedHotel;
  }

  String get _cityShort {
    final first = _resolvedCity.split(',').first.trim();
    return first.isNotEmpty ? first : 'Jakarta';
  }

  Future<void> _pickTripDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tripDate,
      firstDate: DateTime(2025, 1, 1),
      lastDate: DateTime(2030, 12, 31),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _tripDate = picked;
    });
  }

  Future<void> _pickStartTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _departureTime,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child ?? const SizedBox.shrink(),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _departureTime = picked;
      _normalizeTimeWindow();
    });
  }

  Future<void> _pickReturnTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _returnTime,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child ?? const SizedBox.shrink(),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _returnTime = picked;
      _normalizeTimeWindow();
    });
  }

  Future<void> _openCityPickerSheet() async {
    final currentCity = _cityShort.toLowerCase();
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Center(
          heightFactor: 1.0,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              decoration: BoxDecoration(
                color: FuntaColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF202033).withValues(alpha: 0.14),
                    blurRadius: 28,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color:
                              FuntaColors.outlineVariant.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    const Text(
                      'Select Destination City',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (int i = 0;
                        i < SmartLoopService.supportedCities.length;
                        i++) ...[
                      if (i > 0) const SizedBox(height: 8),
                      Material(
                        color: currentCity ==
                                SmartLoopService.supportedCities[i].city
                                    .toLowerCase()
                            ? FuntaColors.primaryFixed
                            : FuntaColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(16),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => Navigator.of(sheetContext).pop(
                            SmartLoopService.supportedCities[i].city,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.location_city_rounded,
                                  size: 18,
                                  color: FuntaColors.primary,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        SmartLoopService
                                            .supportedCities[i].label,
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                          color: FuntaColors.onSurface,
                                        ),
                                      ),
                                      Text(
                                        SmartLoopService
                                            .supportedCities[i].subtitle,
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          color: FuntaColors.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (currentCity ==
                                    SmartLoopService.supportedCities[i].city
                                        .toLowerCase())
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    size: 18,
                                    color: FuntaColors.primary,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
    if (selected == null || !mounted) return;
    final match = SmartLoopService.supportedCities.firstWhere(
      (c) => c.city == selected,
    );
    final prevCity = _cityShort;
    setState(() {
      _cityController.text = match.label;
      _hotelController.text = match.defaultStay;
      final currentName = _tripNameController.text.trim();
      if (currentName.isEmpty || currentName == '$prevCity Day Trip') {
        _tripNameController.text = '${match.city} Day Trip';
      }
    });
  }

  Future<void> _openHotelPickerSheet() async {
    final currentHotel = _resolvedHotel.toLowerCase();
    List<_StayOption> stayOptions = const [];
    try {
      final suggestions = await FuntaApiRepository.instance.autocompletePlaces(
        input: '',
        city: _cityShort,
        type: 'lodging',
      );
      stayOptions = suggestions
          .map(
            (item) => _StayOption(
              name: (item['primary_text'] as String?) ?? '',
              subtitle: (item['secondary_text'] as String?) ?? '',
            ),
          )
          .where((s) => s.name.isNotEmpty)
          .toList();
    } catch (_) {
      stayOptions = const [];
    }
    if (!mounted) return;
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Center(
          heightFactor: 1.0,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              decoration: BoxDecoration(
                color: FuntaColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF202033).withValues(alpha: 0.14),
                    blurRadius: 28,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color:
                              FuntaColors.outlineVariant.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Select $_cityShort Stay',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onSurface,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(sheetContext).pop(),
                          style: IconButton.styleFrom(
                            backgroundColor: FuntaColors.surfaceContainerLow,
                            minimumSize: const Size(36, 36),
                            padding: EdgeInsets.zero,
                          ),
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: FuntaColors.onSurfaceVariant,
                          ),
                          tooltip: 'Close stay picker',
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (stayOptions.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          'No stay suggestions found for this city.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: FuntaColors.onSurfaceVariant,
                          ),
                        ),
                      )
                    else
                      for (int i = 0; i < stayOptions.length; i++) ...[
                        if (i > 0) const SizedBox(height: 8),
                        _buildStayOptionTile(
                          option: stayOptions[i],
                          isSelected: currentHotel ==
                              stayOptions[i].name.toLowerCase(),
                          onTap: () => Navigator.of(sheetContext)
                              .pop(stayOptions[i].name),
                        ),
                      ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
    if (selected == null || !mounted) return;
    setState(() {
      _hotelController.text = selected;
    });
  }

  Widget _buildStayOptionTile({
    required _StayOption option,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: isSelected
          ? FuntaColors.primaryFixed.withValues(alpha: 0.5)
          : FuntaColors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? FuntaColors.primary.withValues(alpha: 0.35)
                  : FuntaColors.outlineVariant.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      option.subtitle,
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
              const SizedBox(width: 12),
              Icon(
                isSelected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 22,
                color: isSelected
                    ? FuntaColors.primary
                    : FuntaColors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleContinue() {
    final draft = SingleDayTripDraft(
      tripName: _resolvedTripName,
      city: _resolvedCity,
      hotel: _resolvedHotel,
      tripDate: _tripDate,
      departureTime: _departureTime,
      returnTime: _returnTime,
      transport: _transport,
      pace: _pace,
    );
    if (widget.onContinue != null) {
      widget.onContinue!.call(draft);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SingleDayChooseDestinationsScreen(draft: draft),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FuntaColors.surface,
      body: Stack(
        children: [
          Column(
            children: [
              // Sticky Frosted Header
              ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: Container(
                    decoration: BoxDecoration(
                      color: FuntaColors.surface.withValues(alpha: 0.95),
                      border: Border(
                        bottom: BorderSide(
                          color: FuntaColors.outlineVariant
                              .withValues(alpha: 0.25),
                        ),
                      ),
                    ),
                    child: SafeArea(
                      bottom: false,
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 448),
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
                                  tooltip: 'Back to Plan',
                                ),
                                const Expanded(
                                  child: Column(
                                    children: [
                                      Text(
                                        'Plan Your Adventure',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: FuntaColors.onSurface,
                                        ),
                                      ),
                                      Text(
                                        'Single-Day Smart Route',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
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
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: FuntaColors.primaryFixed,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: const Text(
                                    '1 / 4',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: FuntaColors.onPrimaryFixedVariant,
                                      fontFeatures: [
                                        FontFeature.tabularFigures(),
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
                  ),
                ),
              ),

              // Main Scrollable Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 120),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 448),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildHeroBanner(),
                          const SizedBox(height: 20),
                          _buildTripDetailsCard(),
                          const SizedBox(height: 20),
                          _buildDateWindowCard(),
                          const SizedBox(height: 20),
                          _buildTransportCard(),
                          const SizedBox(height: 20),
                          _buildPaceCard(),
                          const SizedBox(height: 20),
                          _buildSummaryCard(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Sticky Bottom CTA
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Container(
                  decoration: BoxDecoration(
                    color: FuntaColors.surface.withValues(alpha: 0.95),
                    border: Border(
                      top: BorderSide(
                        color:
                            FuntaColors.outlineVariant.withValues(alpha: 0.25),
                      ),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 448),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(24, 14, 24, 16),
                          child: SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: FilledButton(
                              onPressed: _handleContinue,
                              style: FilledButton.styleFrom(
                                backgroundColor: FuntaColors.primary,
                                foregroundColor: FuntaColors.onPrimary,
                                shape: const StadiumBorder(),
                                elevation: 4,
                                shadowColor:
                                    FuntaColors.primary.withValues(alpha: 0.25),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Choose Destinations',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Icon(Icons.arrow_forward_rounded, size: 20),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroBanner() {
    return Container(
      height: 144,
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
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          FuntaSmartImage(
            SmartLoopService.heroImageForCity(_cityShort),
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              color: FuntaColors.primary,
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  _kInverseSurface.withValues(alpha: 0.9),
                  _kInverseSurface.withValues(alpha: 0.3),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 12,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        margin: const EdgeInsets.only(bottom: 4),
                        decoration: BoxDecoration(
                          color: FuntaColors.primaryContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.loop_rounded,
                              size: 14,
                              color: FuntaColors.onPrimary,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Circular 1-Day Route',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: FuntaColors.onPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        _resolvedTripName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.2,
                          color: FuntaColors.onPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: FuntaColors.surfaceContainerLowest
                        .withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    '1 Day',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: FuntaColors.onSurface,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardContainer({required Widget child}) {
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
      child: child,
    );
  }

  Widget _buildTripDetailsCard() {
    return _buildCardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildInputLabel('Trip Name'),
          const SizedBox(height: 6),
          _buildStyledTextField(
            controller: _tripNameController,
            icon: Icons.luggage_rounded,
            hintText: '$_cityShort Day Trip',
          ),
          const SizedBox(height: 16),
          _buildInputLabel('Destination City'),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _buildStyledTextField(
                  controller: _cityController,
                  icon: Icons.location_city_rounded,
                  hintText: _defaultCity,
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 46,
                child: TextButton.icon(
                  onPressed: _openCityPickerSheet,
                  style: TextButton.styleFrom(
                    backgroundColor: FuntaColors.primaryFixed,
                    foregroundColor: FuntaColors.onPrimaryFixedVariant,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: const Icon(Icons.map_outlined, size: 16),
                  label: const Text(
                    'Pick',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildInputLabel('Hotel / Starting Point'),
              const Text(
                'Start & End Point',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: FuntaColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _buildStyledTextField(
                  controller: _hotelController,
                  icon: Icons.hotel_rounded,
                  hintText: SmartLoopService.defaultStayForCity(_cityShort),
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 46,
                child: TextButton.icon(
                  onPressed: _openHotelPickerSheet,
                  style: TextButton.styleFrom(
                    backgroundColor: FuntaColors.primaryFixed,
                    foregroundColor: FuntaColors.onPrimaryFixedVariant,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: const Icon(Icons.pin_drop_outlined, size: 16),
                  label: const Text(
                    'Pick',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInputLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: FuntaColors.onSurfaceVariant,
      ),
    );
  }

  Widget _buildStyledTextField({
    required TextEditingController controller,
    required IconData icon,
    required String hintText,
    double fontSize = 15,
  }) {
    return TextField(
      controller: controller,
      onChanged: (_) => setState(() {}),
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w600,
        color: FuntaColors.onSurface,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        filled: true,
        fillColor: FuntaColors.surfaceContainerLow,
        isDense: true,
        prefixIcon: Icon(icon, size: 18, color: FuntaColors.primary),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: FuntaColors.primary,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildDateWindowCard() {
    return _buildCardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Date & Time Window',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: FuntaColors.onSurface,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: FuntaColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '1 Day · ${_formatHours(_windowHours)}h Window',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.primary,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildPickerField(
            label: 'Trip Date',
            value: _formatDate(_tripDate),
            icon: Icons.calendar_today_outlined,
            onTap: _pickTripDate,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildPickerField(
                  label: 'Start Time',
                  value: _formatTime(_departureTime),
                  icon: Icons.schedule_rounded,
                  onTap: _pickStartTime,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildPickerField(
                  label: 'Return By',
                  value: _formatTime(_returnTime),
                  icon: Icons.schedule_rounded,
                  onTap: _pickReturnTime,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPickerField({
    required String label,
    required String value,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: FuntaColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Material(
          color: FuntaColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      value,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: FuntaColors.onSurface,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  Icon(
                    icon,
                    size: 16,
                    color: FuntaColors.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTransportCard() {
    return _buildCardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Transport Mode',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: FuntaColors.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 3.1,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: _kTransportOptions.map((opt) {
              final active = _transport == opt.value;
              return Material(
                color: active
                    ? FuntaColors.primaryFixed.withValues(alpha: 0.6)
                    : FuntaColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  onTap: () => setState(() => _transport = opt.value),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: active
                            ? FuntaColors.primary
                            : FuntaColors.outlineVariant.withValues(alpha: 0.3),
                        width: active ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          opt.icon,
                          size: 20,
                          color: active
                              ? FuntaColors.primary
                              : FuntaColors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            opt.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight:
                                  active ? FontWeight.w700 : FontWeight.w600,
                              color: active
                                  ? FuntaColors.onPrimaryFixedVariant
                                  : FuntaColors.onSurface,
                            ),
                          ),
                        ),
                      ],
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

  Widget _buildPaceCard() {
    return _buildCardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Daily Pace',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: FuntaColors.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (int i = 0; i < _kPaceOptions.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: _buildPaceOption(_kPaceOptions[i]),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaceOption(_PaceOption opt) {
    final active = _pace == opt.value;
    return Material(
      color: active
          ? FuntaColors.primaryFixed.withValues(alpha: 0.6)
          : FuntaColors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => setState(() => _pace = opt.value),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          constraints: const BoxConstraints(minHeight: 62),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: active
                  ? FuntaColors.primary
                  : FuntaColors.outlineVariant.withValues(alpha: 0.3),
              width: active ? 2 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                opt.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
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
                opt.stops,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: active
                      ? FuntaColors.onPrimaryFixedVariant.withValues(alpha: 0.8)
                      : FuntaColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard() {
    final startStr = _formatTime(_departureTime);
    final endStr = _formatTime(_returnTime);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: FuntaColors.primary.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.auto_awesome_rounded,
                size: 18,
                color: FuntaColors.primary,
              ),
              SizedBox(width: 8),
              Text(
                'SMART TRIP SUMMARY',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: FuntaColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              style: const TextStyle(
                fontSize: 13,
                height: 1.5,
                fontWeight: FontWeight.w500,
                color: FuntaColors.onSurface,
              ),
              children: [
                TextSpan(
                  text: '1-day $_resolvedTripName',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                TextSpan(
                  text: ' ($startStr–$endStr) starting & ending at ',
                ),
                TextSpan(
                  text: _hotelShort,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                TextSpan(text: ' · $_pace pace · $_transport.'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
