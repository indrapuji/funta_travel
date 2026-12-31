import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:material_ui/material_ui.dart';
import '../data/plan_first_trip_data.dart';
import '../models/user_profile_models.dart';
import '../services/location_service.dart';
import '../services/plan_first_trip_service.dart';
import '../services/smart_loop_service.dart';
import '../theme/funta_theme.dart';
import 'multi_day_create_trip_screen.dart';
import 'picked_for_you_screen.dart';
import '../widgets/funta_smart_image.dart';
import '../widgets/common/funta_toast.dart';
import 'single_day_create_trip_screen.dart';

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
  TripMode _mode = TripMode.single;
  PlanStyle _planStyle = PlanStyle.picked;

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
  int _geoRequestId = 0;
  bool _userOverrodeLocation = false;
  bool _originIsExplicitPin = false;

  @override
  void initState() {
    super.initState();
    final cachedLocation = FuntaLocationService.instance.lastLocation;
    final initialCity = cachedLocation != null
        ? cachedLocation.nearestLocation
        : (widget.initialDestination.trim().isNotEmpty
            ? widget.initialDestination.trim()
            : kCityPresets.first.city);
    final preset = _getActivePreset(initialCity);
    final primaryStay = preset.stays.first;
    final initialHotel = cachedLocation != null
        ? 'My Current Location (${cachedLocation.nearestCity})'
        : primaryStay.name;

    final rawInitialName = widget.initialTripName.trim();
    final resolvedTripName =
        rawInitialName.isEmpty || rawInitialName == 'My First Jakarta Escape'
            ? _getDefaultTripName(initialCity, TripMode.single)
            : rawInitialName;

    _cityController = TextEditingController(text: initialCity);
    _hotelController = TextEditingController(text: initialHotel);
    _tripNameController = TextEditingController(text: resolvedTripName);
    _lat = cachedLocation?.latitude ?? primaryStay.lat;
    _lng = cachedLocation?.longitude ?? primaryStay.lng;
    _originIsExplicitPin = cachedLocation != null;
    if (cachedLocation != null) {
      _pinBadgeText =
          'GPS Location · ${_lat.toStringAsFixed(4)}, ${_lng.toStringAsFixed(4)}';
    }
    SmartLoopService.registerOriginCoords(
      initialHotel,
      initialCity,
      lat: _lat,
      lng: _lng,
    );

    if (cachedLocation == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_userOverrodeLocation) {
          _detectMyLocation(silentOnError: true);
        }
      });
    }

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
        case TravelTransportMode.cycling:
          _transport = 'Cycling';
          break;
        case TravelTransportMode.walking:
          _transport = 'Walking';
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

  CityPreset? _matchCityPreset(String rawCity) =>
      PlanFirstTripService.matchCityPreset(rawCity);

  CityPreset _getActivePreset(String cityVal) =>
      PlanFirstTripService.getActivePreset(cityVal);

  String _getDefaultTripName(String cityVal, TripMode targetMode) =>
      PlanFirstTripService.getDefaultTripName(cityVal, targetMode);

  bool _isAnyDefaultTripName(String value) =>
      PlanFirstTripService.isAnyDefaultTripName(value);

  int _toMinutes(TimeOfDay t) => PlanFirstTripService.toMinutes(t);

  TimeOfDay _fromMinutes(int total) => PlanFirstTripService.fromMinutes(total);

  double get _windowHours {
    final startMins = _toMinutes(_startTime);
    final endMins = _toMinutes(_returnTime);
    if (endMins <= startMins) return 3;
    return (((endMins - startMins) / 60) * 10).round() / 10;
  }

  String _formatHours(double value) => PlanFirstTripService.formatHours(value);

  String _formatDate(DateTime date) => PlanFirstTripService.formatDate(date);

  String _formatTime(TimeOfDay time) => PlanFirstTripService.formatTime(time);

  void _setMode(TripMode nextMode) {
    setState(() {
      _mode = nextMode;
      if (_isAnyDefaultTripName(_tripNameController.text)) {
        _tripNameController.text =
            _getDefaultTripName(_cityController.text, nextMode);
      }
    });
  }

  void _applyDetectedLocation(
    FuntaUserLocation loc, {
    required bool showToast,
    bool isManualTap = false,
  }) {
    final cityLabel = loc.nearestLocation;
    final hotelLabel = 'My Current Location (${loc.nearestCity})';
    setState(() {
      _isLocating = false;
      _cityController.text = cityLabel;
      _hotelController.text = hotelLabel;
      _lat = loc.latitude;
      _lng = loc.longitude;
      _originIsExplicitPin = true;
      _pinBadgeText =
          'GPS Location · ${_lat.toStringAsFixed(4)}, ${_lng.toStringAsFixed(4)}';
      if (_isAnyDefaultTripName(_tripNameController.text)) {
        _tripNameController.text = _getDefaultTripName(cityLabel, _mode);
      }
    });
    SmartLoopService.registerOriginCoords(
      hotelLabel,
      cityLabel,
      lat: loc.latitude,
      lng: loc.longitude,
    );
    if (!showToast) return;
    if (isManualTap) {
      showFuntaSuccessToast(
        context,
        'Location detected near ${loc.nearestCity}',
        subtitle: hotelLabel,
      );
    } else {
      showFuntaInfoToast(
        context,
        'Location detected near ${loc.nearestCity}',
        subtitle: 'Using your current location for this trip',
      );
    }
  }

  Future<void> _detectMyLocation({
    required bool silentOnError,
    bool isManualTap = false,
  }) async {
    if (silentOnError && _userOverrodeLocation) return;
    final reqId = ++_geoRequestId;
    if (mounted) {
      setState(() => _isLocating = true);
    }

    final result = await FuntaLocationService.instance.getCurrentLocation(
      timeout: const Duration(seconds: 10),
    );
    if (!mounted || _geoRequestId != reqId) return;
    if (silentOnError && _userOverrodeLocation) {
      setState(() => _isLocating = false);
      return;
    }

    if (result.isSuccess && result.location != null) {
      _applyDetectedLocation(
        result.location!,
        showToast: true,
        isManualTap: isManualTap,
      );
      return;
    }

    setState(() => _isLocating = false);
    if (!silentOnError) {
      showFuntaErrorToast(
        context,
        result.message,
        actionLabel: result.canOpenSettings ? 'Settings' : null,
        onAction: result.canOpenSettings
            ? () {
                if (result.status == FuntaLocationStatus.serviceDisabled) {
                  FuntaLocationService.instance.openLocationSettings();
                } else {
                  FuntaLocationService.instance.openAppSettings();
                }
              }
            : null,
      );
    }
  }

  void _selectCityCard(CityPreset preset) {
    _geoRequestId += 1;
    _userOverrodeLocation = true;
    _originIsExplicitPin = false;
    final primaryStay = preset.stays.first;
    SmartLoopService.registerOriginCoords(
      primaryStay.name,
      preset.city,
      lat: primaryStay.lat,
      lng: primaryStay.lng,
    );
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

  void _selectQuickStay(CityStayPreset stay) {
    _geoRequestId += 1;
    _userOverrodeLocation = true;
    _originIsExplicitPin = true;
    final cityText = _cityController.text.trim().isNotEmpty
        ? _cityController.text.trim()
        : kCityPresets.first.city;
    SmartLoopService.registerOriginCoords(
      stay.name,
      cityText,
      lat: stay.lat,
      lng: stay.lng,
    );
    setState(() {
      _isLocating = false;
      _hotelController.text = stay.name;
      _lat = stay.lat;
      _lng = stay.lng;
      _pinBadgeText = null;
    });
  }

  void _applyMyLocationQuick() {
    _userOverrodeLocation = false;
    _detectMyLocation(silentOnError: false, isManualTap: true);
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
      showFuntaToast(
        context,
        'Return time adjusted to stay after start time.',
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
    CityStayPreset? matchedStay;
    for (final s in preset.stays) {
      if (s.name.toLowerCase() == currentHotel.toLowerCase()) {
        matchedStay = s;
        break;
      }
    }
    final fallbackStay = preset.stays.first;
    final initialDraft = DraftPin(
      name: currentHotel.isNotEmpty ? currentHotel : fallbackStay.name,
      area: matchedStay?.area ?? fallbackStay.area,
      x: matchedStay?.x ?? fallbackStay.x,
      y: matchedStay?.y ?? fallbackStay.y,
      lat: matchedStay?.lat ?? _lat,
      lng: matchedStay?.lng ?? _lng,
    );

    final result = await Navigator.of(context).push<DraftPin>(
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
    _userOverrodeLocation = true;
    _originIsExplicitPin = true;
    final cityText = _cityController.text.trim().isNotEmpty
        ? _cityController.text.trim()
        : preset.city;
    SmartLoopService.registerOriginCoords(
      result.name,
      cityText,
      lat: result.lat,
      lng: result.lng,
    );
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
        : kCityPresets.first.city;
    final resolvedHotel = _hotelController.text.trim().isNotEmpty
        ? _hotelController.text.trim()
        : preset.stays.first.name;
    final resolvedTripName = _tripNameController.text.trim().isNotEmpty
        ? _tripNameController.text.trim()
        : _getDefaultTripName(resolvedCity, _mode);

    double resolvedLat = _lat;
    double resolvedLng = _lng;
    if (!_originIsExplicitPin) {
      CityStayPreset? matchedStay;
      for (final stay in preset.stays) {
        if (stay.name.toLowerCase() == resolvedHotel.toLowerCase()) {
          matchedStay = stay;
          break;
        }
      }
      if (matchedStay != null) {
        resolvedLat = matchedStay.lat;
        resolvedLng = matchedStay.lng;
      } else {
        final fallback =
            SmartLoopService.resolveOriginCoords(resolvedHotel, resolvedCity);
        resolvedLat = fallback.lat;
        resolvedLng = fallback.lng;
      }
    }
    SmartLoopService.registerOriginCoords(
      resolvedHotel,
      resolvedCity,
      lat: resolvedLat,
      lng: resolvedLng,
    );

    if (_planStyle == PlanStyle.picked) {
      String fmtTime(TimeOfDay t) =>
          '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PickedForYouScreen(
            isMulti: _mode == TripMode.multi,
            totalDays: _mode == TripMode.multi ? _days : 1,
            tripName: resolvedTripName,
            destination: resolvedCity,
            hotel: resolvedHotel,
            transport: _transport,
            departureTime: fmtTime(_startTime),
            returnTime:
                _mode == TripMode.multi ? '19:30' : fmtTime(_returnTime),
            pace: _pace,
            originLat: resolvedLat,
            originLng: resolvedLng,
            initialPreferences: widget.initialPreferences,
          ),
        ),
      );
    } else if (_mode == TripMode.multi) {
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
              originLat: resolvedLat,
              originLng: resolvedLng,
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
              originLat: resolvedLat,
              originLng: resolvedLng,
            ),
          ),
        ),
      );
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
    final stepPillLabel = _planStyle == PlanStyle.picked
        ? 'Step 1 / 2'
        : _mode == TripMode.single
            ? 'Step 1 / 4'
            : 'Step 1 / 5';
    final styleTag =
        _planStyle == PlanStyle.picked ? 'FUNTA Picked' : 'Scratch';
    final summaryText = _mode == TripMode.single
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
                                _mode == TripMode.single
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
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: _buildModeCard(
                                active: _mode == TripMode.single,
                                icon: Icons.today_outlined,
                                title: 'Single-Day',
                                subtitle: '1 day · hourly loop',
                                onTap: () => _setMode(TripMode.single),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildModeCard(
                                active: _mode == TripMode.multi,
                                icon: Icons.date_range_outlined,
                                title: 'Multi-Day',
                                subtitle: '2–7 days · daily loops',
                                onTap: () => _setMode(TripMode.multi),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Switcher 2: Planning Style
                      _buildSectionLabel(
                        title: 'How do you want to plan?',
                        hint: 'Pick your vibe',
                      ),
                      const SizedBox(height: 10),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: _buildPlanStyleCard(
                                active: _planStyle == PlanStyle.picked,
                                icon: Icons.auto_awesome_rounded,
                                badge: 'Best',
                                title: 'FUNTA Picked For You',
                                subtitle:
                                    'Zero guesswork · top spots auto-routed',
                                onTap: () => setState(
                                  () => _planStyle = PlanStyle.picked,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildPlanStyleCard(
                                active: _planStyle == PlanStyle.scratch,
                                icon: Icons.tune_rounded,
                                badge: 'Custom',
                                title: 'Build From Scratch',
                                subtitle: 'Your picks · custom pace & order',
                                onTap: () => setState(
                                  () => _planStyle = PlanStyle.scratch,
                                ),
                              ),
                            ),
                          ],
                        ),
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
                        title: _mode == TripMode.single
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
                            _mode == TripMode.single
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
                      _mode == TripMode.single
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
                              color: FuntaColors.shadowInk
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
                            _planStyle == PlanStyle.picked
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
                          onPressed: _handleContinue,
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
                                FuntaColors.shadowInk.withValues(alpha: 0.14),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _planStyle == PlanStyle.picked
                                    ? "See FUNTA's Picked Route"
                                    : _mode == TripMode.multi
                                        ? 'Set Up Multi-Day Trip'
                                        : 'Choose Destinations',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(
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
            color: FuntaColors.shadowInk.withValues(alpha: 0.1),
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
                      _mode == TripMode.single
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
                  _mode == TripMode.single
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
                _planStyle == PlanStyle.picked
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
                _planStyle == PlanStyle.picked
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
        constraints: const BoxConstraints(minHeight: 68),
        decoration: BoxDecoration(
          color: active
              ? FuntaColors.surfaceContainerLowest
              : FuntaColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: active
                ? FuntaColors.primary
                : FuntaColors.outlineVariant.withValues(alpha: 0.35),
            width: 2,
          ),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: FuntaColors.shadowInk.withValues(alpha: 0.06),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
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
                mainAxisSize: MainAxisSize.min,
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
        constraints: const BoxConstraints(minHeight: 146),
        decoration: BoxDecoration(
          color: active
              ? FuntaColors.surfaceContainerLowest
              : FuntaColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: active
                ? FuntaColors.primary
                : FuntaColors.outlineVariant.withValues(alpha: 0.35),
            width: 2,
          ),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: FuntaColors.shadowInk.withValues(alpha: 0.06),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(
              height: 36,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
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
                        vertical: 2.5,
                      ),
                      decoration: BoxDecoration(
                        color: badge == 'Best'
                            ? FuntaColors.tertiaryFixed
                            : FuntaColors.surfaceContainerHigh.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        badge,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: badge == 'Best'
                              ? FuntaColors.onTertiaryFixed
                              : FuntaColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 34,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                        color: active ? FuntaColors.primary : FuntaColors.onSurface,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  height: 30,
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                        color: FuntaColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ],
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

  Widget _buildCityCardsStrip(CityPreset? matchedPreset) {
    return SizedBox(
      height: 136,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: kCityPresets.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final preset = kCityPresets[index];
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
                    color: FuntaColors.shadowInk.withValues(alpha: 0.06),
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
                        child: FuntaSmartImage(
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

  Widget _buildCityAndStayCard(CityPreset activePreset) {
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
            color: FuntaColors.shadowInk.withValues(alpha: 0.06),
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
              onChanged: (value) {
                _geoRequestId += 1;
                _userOverrodeLocation = true;
                final matched = _matchCityPreset(value);
                setState(() {
                  _isLocating = false;
                  if (matched != null) {
                    _originIsExplicitPin = false;
                    _lat = matched.stays.first.lat;
                    _lng = matched.stays.first.lng;
                    final currentHotel = _hotelController.text.trim();
                    final isAutoHotel =
                        currentHotel.startsWith('My Current Location (') ||
                            kCityPresets.any(
                              (c) =>
                                  c.stays.first.name.toLowerCase() ==
                                  currentHotel.toLowerCase(),
                            );
                    final nextHotel = isAutoHotel
                        ? matched.stays.first.name
                        : (currentHotel.isNotEmpty
                            ? currentHotel
                            : matched.stays.first.name);
                    if (isAutoHotel || currentHotel.isEmpty) {
                      _hotelController.text = nextHotel;
                    }
                    _pinBadgeText = 'Detected city · ${matched.shortName}';
                    if (_isAnyDefaultTripName(_tripNameController.text)) {
                      _tripNameController.text =
                          _getDefaultTripName(matched.city, _mode);
                    }
                    SmartLoopService.registerOriginCoords(
                      nextHotel,
                      matched.city,
                      lat: _lat,
                      lng: _lng,
                    );
                  }
                });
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
                  _mode == TripMode.single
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
                    onChanged: (value) {
                      _geoRequestId += 1;
                      _userOverrodeLocation = true;
                      final active = _getActivePreset(_cityController.text);
                      CityStayPreset? matchedStay;
                      final normalized = value.trim().toLowerCase();
                      for (final stay in active.stays) {
                        if (stay.name.toLowerCase() == normalized) {
                          matchedStay = stay;
                          break;
                        }
                      }
                      setState(() {
                        _isLocating = false;
                        if (matchedStay != null) {
                          _lat = matchedStay.lat;
                          _lng = matchedStay.lng;
                          _originIsExplicitPin = true;
                          SmartLoopService.registerOriginCoords(
                            matchedStay.name,
                            active.city,
                            lat: _lat,
                            lng: _lng,
                          );
                        }
                      });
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
                        _isLocating
                            ? 'Detecting location...'
                            : 'Based on My Location',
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
            color: FuntaColors.shadowInk.withValues(alpha: 0.06),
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
            color: FuntaColors.shadowInk.withValues(alpha: 0.06),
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
            color: FuntaColors.shadowInk.withValues(alpha: 0.06),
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
            children: kTransportOptions.map((opt) {
              final active = _transport == opt.value;
              final isLast = opt == kTransportOptions.last;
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
            children: kPaceOptions.map((opt) {
              final active = _pace == opt.value;
              final isLast = opt == kPaceOptions.last;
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
  final CityPreset preset;
  final DraftPin initialPin;

  const _LocationMapPickerModal({
    required this.preset,
    required this.initialPin,
  });

  @override
  State<_LocationMapPickerModal> createState() =>
      _LocationMapPickerModalState();
}

class _LocationMapPickerModalState extends State<_LocationMapPickerModal> {
  late DraftPin _draftPin;
  late final TextEditingController _nameController;
  final MapController _mapController = MapController();
  bool _mapReady = false;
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
    _mapController.dispose();
    super.dispose();
  }

  void _panToPin(DraftPin target, {double? minZoom}) {
    if (!_mapReady) return;
    final currentZoom = _mapController.camera.zoom;
    final nextZoom = minZoom != null && currentZoom < minZoom
        ? minZoom
        : currentZoom;
    _mapController.move(LatLng(target.lat, target.lng), nextZoom);
  }

  void _setDraftPin(DraftPin next, {bool panMap = true}) {
    _geoRequestId += 1;
    setState(() {
      _isLocating = false;
      _draftPin = next;
      _nameController.text = next.name;
    });
    if (panMap) {
      _panToPin(next, minZoom: 12.6);
    }
  }

  Future<void> _useMyLocation() async {
    final cached = FuntaLocationService.instance.lastLocation;
    if (cached != null) {
      final label = 'My Current Location (${cached.nearestCity})';
      final next = DraftPin(
        name: label,
        area: 'Current GPS',
        x: 50,
        y: 46,
        lat: cached.latitude,
        lng: cached.longitude,
      );
      _geoRequestId += 1;
      setState(() {
        _isLocating = false;
        _draftPin = next;
        _nameController.text = next.name;
      });
      _panToPin(next, minZoom: 13.0);
      return;
    }

    final reqId = ++_geoRequestId;
    setState(() => _isLocating = true);
    final result = await FuntaLocationService.instance.getCurrentLocation(
      timeout: const Duration(seconds: 10),
    );
    if (!mounted || _geoRequestId != reqId) return;
    if (result.isSuccess && result.location != null) {
      final loc = result.location!;
      final label = 'My Current Location (${loc.nearestCity})';
      final next = DraftPin(
        name: label,
        area: 'Current GPS',
        x: 50,
        y: 46,
        lat: loc.latitude,
        lng: loc.longitude,
      );
      setState(() {
        _isLocating = false;
        _draftPin = next;
        _nameController.text = next.name;
      });
      _panToPin(next, minZoom: 13.0);
      return;
    }

    setState(() => _isLocating = false);
    showFuntaErrorToast(
      context,
      result.message,
      actionLabel: result.canOpenSettings ? 'Settings' : null,
      onAction: result.canOpenSettings
          ? () {
              if (result.status == FuntaLocationStatus.serviceDisabled) {
                FuntaLocationService.instance.openLocationSettings();
              } else {
                FuntaLocationService.instance.openAppSettings();
              }
            }
          : null,
    );
  }

  void _handleOsmTap(LatLng point) {
    final latOffset = point.latitude - widget.preset.centerLat;
    final lngOffset = point.longitude - widget.preset.centerLng;
    final xPct = (50 + (lngOffset / 0.10) * 100).clamp(10.0, 90.0);
    final yPct = (50 - (latOffset / 0.12) * 100).clamp(18.0, 82.0);
    final area = latOffset > 0.018
        ? widget.preset.labelNorth
        : latOffset < -0.018
            ? widget.preset.labelSouth
            : widget.preset.labelCenter;

    _setDraftPin(
      DraftPin(
        name: 'Custom Pin · $area',
        area: area,
        x: xPct,
        y: yPct,
        lat: point.latitude,
        lng: point.longitude,
      ),
      panMap: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FuntaColors.surfaceContainerLow,
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                // Interactive OpenStreetMap Canvas
                Positioned.fill(
                  child: FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: LatLng(_draftPin.lat, _draftPin.lng),
                      initialZoom: 12.6,
                      minZoom: 9.0,
                      maxZoom: 18.0,
                      onMapReady: () => _mapReady = true,
                      onTap: (_, point) => _handleOsmTap(point),
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.funta.app',
                      ),
                      MarkerLayer(
                        markers: [
                          ...widget.preset.stays.map((stay) {
                            final selected = _draftPin.name.toLowerCase() ==
                                stay.name.toLowerCase();
                            return Marker(
                              point: LatLng(stay.lat, stay.lng),
                              width: 124,
                              height: 36,
                              alignment: Alignment.center,
                              child: Center(
                                child: GestureDetector(
                                  onTap: () => _setDraftPin(
                                    DraftPin(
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
                                          color: FuntaColors.shadowInk
                                              .withValues(alpha: 0.12),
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
                                        Flexible(
                                          child: Text(
                                            stay.label,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: FuntaColors.onSurface,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                          Marker(
                            point: LatLng(_draftPin.lat, _draftPin.lng),
                            width: 56,
                            height: 64,
                            alignment: Alignment.topCenter,
                            child: IgnorePointer(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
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
                        ],
                      ),
                    ],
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
                                            color: FuntaColors.shadowInk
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
                                            color: FuntaColors.shadowInk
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
                                            DraftPin(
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
                  color: FuntaColors.shadowInk.withValues(alpha: 0.1),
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

