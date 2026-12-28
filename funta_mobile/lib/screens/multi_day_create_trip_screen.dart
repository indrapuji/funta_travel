import 'package:material_ui/material_ui.dart';
import '../repositories/funta_api_repository.dart';
import '../services/smart_loop_service.dart';
import '../theme/funta_theme.dart';
import 'multi_day_choose_destinations_screen.dart';

class MultiDayTripDraft {
  final String tripName;
  final String city;
  final String hotel;
  final DateTime checkin;
  final DateTime checkout;
  final int days;
  final String transport;
  final String pace;
  final String departureTime;

  const MultiDayTripDraft({
    required this.tripName,
    required this.city,
    required this.hotel,
    required this.checkin,
    required this.checkout,
    required this.days,
    required this.transport,
    required this.pace,
    required this.departureTime,
  });

  MultiDayTripDraft copyWith({
    String? tripName,
    String? city,
    String? hotel,
    DateTime? checkin,
    DateTime? checkout,
    int? days,
    String? transport,
    String? pace,
    String? departureTime,
  }) {
    return MultiDayTripDraft(
      tripName: tripName ?? this.tripName,
      city: city ?? this.city,
      hotel: hotel ?? this.hotel,
      checkin: checkin ?? this.checkin,
      checkout: checkout ?? this.checkout,
      days: days ?? this.days,
      transport: transport ?? this.transport,
      pace: pace ?? this.pace,
      departureTime: departureTime ?? this.departureTime,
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

class MultiDayCreateTripScreen extends StatefulWidget {
  final MultiDayTripDraft? initialDraft;
  final VoidCallback? onBack;

  const MultiDayCreateTripScreen({
    super.key,
    this.initialDraft,
    this.onBack,
  });

  @override
  State<MultiDayCreateTripScreen> createState() =>
      _MultiDayCreateTripScreenState();
}

class _MultiDayCreateTripScreenState extends State<MultiDayCreateTripScreen> {
  static const String _defaultTripName = 'Jakarta Adventure';
  static const String _defaultCity = 'Jakarta, Indonesia';
  static const String _defaultHotel = 'Thamrin Skyline Hotel, Jakarta';
  static const String _defaultTransport = 'Public Transportation';
  static const String _defaultPace = 'Balanced';
  static const String _defaultDepartureTime = '08:00';

  late final TextEditingController _tripNameController;
  late final TextEditingController _cityController;
  late final TextEditingController _hotelController;

  late DateTime _checkin;
  late DateTime _checkout;
  late int _days;
  late String _transport;
  late String _pace;
  late String _departureTime;

  @override
  void initState() {
    super.initState();
    final d = widget.initialDraft;
    _tripNameController = TextEditingController(
      text: (d != null && d.tripName.trim().isNotEmpty)
          ? d.tripName.trim()
          : _defaultTripName,
    );
    _cityController = TextEditingController(
      text: (d != null && d.city.trim().isNotEmpty)
          ? d.city.trim()
          : _defaultCity,
    );
    _hotelController = TextEditingController(
      text: (d != null && d.hotel.trim().isNotEmpty)
          ? d.hotel.trim()
          : _defaultHotel,
    );

    _checkin = d?.checkin ?? DateTime(2026, 5, 14);
    _checkout = d?.checkout ?? DateTime(2026, 5, 16);
    _transport = (d != null && _isValidTransport(d.transport))
        ? d.transport
        : _defaultTransport;
    _pace = (d != null && _isValidPace(d.pace)) ? d.pace : _defaultPace;
    _departureTime = (d != null && d.departureTime.trim().isNotEmpty)
        ? d.departureTime.trim()
        : _defaultDepartureTime;
    _days = 3;
    _clampDateRange(notifyMax: false);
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

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  void _clampDateRange({bool notifyMax = true}) {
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
      if (notifyMax && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Multi-day routes are limited to 7 days maximum.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } else {
      _days = rawDays.clamp(1, 7);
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
      _clampDateRange();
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
      _clampDateRange();
    });
  }

  String get _resolvedTripName {
    final val = _tripNameController.text.trim();
    return val.isNotEmpty ? val : _defaultTripName;
  }

  String get _resolvedCity {
    final val = _cityController.text.trim();
    return val.isNotEmpty ? val : _defaultCity;
  }

  String get _resolvedHotel {
    final val = _hotelController.text.trim();
    return val.isNotEmpty ? val : _defaultHotel;
  }

  String get _hotelShort {
    final first = _resolvedHotel.split(',').first.trim();
    return first.isNotEmpty ? first : _resolvedHotel;
  }

  String get _cityShort {
    final first = _resolvedCity.split(',').first.trim();
    return first.isNotEmpty ? first : 'Jakarta';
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
      if (currentName.isEmpty || currentName == '$prevCity Adventure') {
        _tripNameController.text = '${match.city} Adventure';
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
        return Container(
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
                      color: FuntaColors.outlineVariant.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _cityShort.toLowerCase().contains('jakarta')
                            ? 'Select Jakarta Stay'
                            : 'Select $_cityShort Stay',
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
                      isSelected:
                          currentHotel == stayOptions[i].name.toLowerCase(),
                      onTap: () =>
                          Navigator.of(sheetContext).pop(stayOptions[i].name),
                    ),
                  ],
              ],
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
    final draft = MultiDayTripDraft(
      tripName: _resolvedTripName,
      city: _resolvedCity,
      hotel: _resolvedHotel,
      checkin: _checkin,
      checkout: _checkout,
      days: _days,
      transport: _transport,
      pace: _pace,
      departureTime: _departureTime,
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MultiDayChooseDestinationsScreen(draft: draft),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nights = (_days - 1).clamp(0, 6);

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
                                'Multi-Day Smart Route',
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
                            '1 / 5',
                            style: TextStyle(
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

              // Main Scrollable Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHeroBanner(),
                      const SizedBox(height: 20),
                      _buildTripDetailsCard(),
                      const SizedBox(height: 20),
                      _buildDatesCard(nights),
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
            ],
          ),

          // Sticky Bottom CTA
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
          Image.asset(
            'assets/images/hotel_thamrin_skyline_jakarta.jpg',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              color: FuntaColors.primary,
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  Color(0xE62F2F42),
                  Color(0x4D2F2F42),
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
                              'Circular Daily Routes',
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
                  child: Text(
                    '$_days Day${_days > 1 ? 's' : ''}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: FuntaColors.onSurface,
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
            hintText: 'Jakarta Adventure',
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
                  hintText: 'Jakarta, Indonesia',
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
                'Start & End Daily',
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
                  hintText: 'Thamrin Skyline Hotel, Jakarta',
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

  Widget _buildDatesCard(int nights) {
    return _buildCardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Travel Dates',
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
                  '$_days Day${_days > 1 ? 's' : ''} · $nights Night${nights != 1 ? 's' : ''}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildDateTile(
                  label: 'Check-in',
                  value: _formatDate(_checkin),
                  onTap: _pickCheckin,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildDateTile(
                  label: 'Check-out',
                  value: _formatDate(_checkout),
                  onTap: _pickCheckout,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDateTile({
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInputLabel(label),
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
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.calendar_today_outlined,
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
                      ? FuntaColors.onPrimaryFixedVariant
                          .withValues(alpha: 0.8)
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
                  text: '$_days-day $_resolvedTripName',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const TextSpan(text: ' starting & ending daily at '),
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
