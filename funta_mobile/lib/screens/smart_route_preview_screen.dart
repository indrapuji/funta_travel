import 'package:material_ui/material_ui.dart';
import '../theme/funta_theme.dart';

class SmartRoutePreviewScreen extends StatefulWidget {
  final String tripName;
  final String destination;
  final String originFullLabel;
  final String originShortName;
  final String initialTravelBy;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool isFlexible;
  final String companion;
  final VoidCallback? onBack;

  const SmartRoutePreviewScreen({
    super.key,
    this.tripName = 'My First Bali Escape',
    this.destination = 'Bali',
    this.originFullLabel = 'Jakarta, Indonesia',
    this.originShortName = 'Jakarta',
    this.initialTravelBy = 'auto',
    this.startDate,
    this.endDate,
    this.isFlexible = false,
    this.companion = 'Couple',
    this.onBack,
  });

  @override
  State<SmartRoutePreviewScreen> createState() =>
      _SmartRoutePreviewScreenState();
}

enum _RouteMode { twoWheeler, drive, transit }

class _TravelByOption {
  final String id;
  final String label;
  final IconData buttonIcon;
  final IconData originIcon;
  final String hint;
  final IconData departIcon;
  final String departVerb;
  final String departSub;
  final String day4MapArea;

  const _TravelByOption({
    required this.id,
    required this.label,
    required this.buttonIcon,
    required this.originIcon,
    required this.hint,
    required this.departIcon,
    required this.departVerb,
    required this.departSub,
    required this.day4MapArea,
  });
}

class _ModeOption {
  final _RouteMode mode;
  final String label;
  final IconData icon;
  final String note;
  final Map<int, List<String>> days;

  const _ModeOption({
    required this.mode,
    required this.label,
    required this.icon,
    required this.note,
    required this.days,
  });
}

class _MapPinData {
  final double x;
  final double y;
  final String number;
  final Color fill;

  const _MapPinData({
    required this.x,
    required this.y,
    required this.number,
    required this.fill,
  });
}

class _DayMapSpec {
  final String label;
  final List<Offset> mainPoints;
  final Offset returnCtrl1;
  final Offset returnCtrl2;
  final List<_MapPinData> pins;

  const _DayMapSpec({
    required this.label,
    required this.mainPoints,
    required this.returnCtrl1,
    required this.returnCtrl2,
    required this.pins,
  });
}

class _RouteStopData {
  final String number;
  final String time;
  final String duration;
  final String title;
  final String subtitle;
  final String? imageUrl;
  final IconData? icon;
  final bool isDeparture;
  final bool isLoopReturnAfter;

  const _RouteStopData({
    required this.number,
    required this.time,
    required this.duration,
    required this.title,
    required this.subtitle,
    this.imageUrl,
    this.icon,
    this.isDeparture = false,
    this.isLoopReturnAfter = false,
  });
}

const String _imgRiceTerrace =
    'https://lh3.googleusercontent.com/aida/ALJJyrA92VMaGbssins4WDa9_H4S_zZthp-H1GF2egMUSxD9B0qowCIvmqli5DXpJJpHvzpPMyYdkf-4x1L-_Bn_cbl_R4087KI68voN_dOHQhpVYjuHWh-o4AvFylp_7IcDjoV5LaAcCh3yRAuoKptVE4Y3e9baKVZtRJVBSxaqFwZHNXocz9a-ar5L2KmnLwWXNKsAdOaXxFadyBOhvaaCLzHkhn5zXFpBjfRRbZqriz2ExKMarQ';

const String _imgTemple =
    'https://lh3.googleusercontent.com/aida/ALJJyrA5NYuUBpNT4uBD5KWacdcYdJqICFjQ3fVWgWDPpEy_CvCWgwiHjeAJW5JFCTgnNJmNLLBm3cSZ21zr6WPFUn9Eyroy1IQ-Ml1uhkCfv2JjAMVtstcbEmS3ljsOm2QoTrRTFuSUYihF9fsciumSewNgw2hzBFo3E65G6BQ1sYAblypLQBIdvIwXGUJ0UZnAtLa2v2J4kmZnvZW7lrYZ75C_AJ3zcmM6UF_sz4nVoUpkD-3jSA';

const String _imgBeach =
    'https://lh3.googleusercontent.com/aida/ALJJyrDxEWuLBz0G2bZJER8kf0gX7fzrOJgL_9OChrZsDhAVG8dO4kV6XlDRGQe1UfrstsN8wFfLfe1SpzTFiYGXyfES1zHLZOEzwPGz_Sr2pWtH8jtKyCDoDzcuBgypYlYr6A0ep-h2o8QydOuD5sO_HljoB4B7SqHitbMILuroqi9kYs9ozaCAf6KD1akFoTLVmGeQ2raKE6rcjRSLb0EnYOpNKj0yDCIw9XxmKutTotT9b3yn';

const List<_TravelByOption> _travelByOptions = [
  _TravelByOption(
    id: 'auto',
    label: 'Auto',
    buttonIcon: Icons.auto_awesome_rounded,
    originIcon: Icons.auto_awesome_rounded,
    hint: 'Smart mix · Direct flight',
    departIcon: Icons.flight_takeoff_rounded,
    departVerb: 'Return Flight',
    departSub: 'Direct Loop Finish · Tuban',
    day4MapArea: 'Return',
  ),
  _TravelByOption(
    id: 'plane',
    label: 'Plane',
    buttonIcon: Icons.flight_rounded,
    originIcon: Icons.flight_takeoff_rounded,
    hint: 'Direct flight · 1h 50m',
    departIcon: Icons.flight_takeoff_rounded,
    departVerb: 'Return Flight',
    departSub: 'Direct Loop Finish · Tuban',
    day4MapArea: 'Return',
  ),
  _TravelByOption(
    id: 'car',
    label: 'Car',
    buttonIcon: Icons.directions_car_rounded,
    originIcon: Icons.directions_car_rounded,
    hint: 'Road trip + Bali Strait ferry',
    departIcon: Icons.directions_car_rounded,
    departVerb: 'Return Drive',
    departSub: 'Gilimanuk Ferry & Toll Road',
    day4MapArea: 'Gilimanuk',
  ),
  _TravelByOption(
    id: 'train',
    label: 'Train',
    buttonIcon: Icons.train_rounded,
    originIcon: Icons.train_rounded,
    hint: 'Ferry + Java scenic rail',
    departIcon: Icons.train_rounded,
    departVerb: 'Return Rail',
    departSub: 'Ferry + Executive Night Train',
    day4MapArea: 'Ketapang',
  ),
];

const List<_ModeOption> _modeOptions = [
  _ModeOption(
    mode: _RouteMode.twoWheeler,
    label: 'Motor',
    icon: Icons.two_wheeler_rounded,
    note: 'Motor · Routes API TWO_WHEELER (Beta)',
    days: {
      1: [
        '12 min ride · 5.8 km',
        '15 min ride · 10.4 km',
        '34 min ride · 26 km',
        'Loop return to Stay · 24 min ride · 17 km',
      ],
      2: [
        '25 min ride · 18 km',
        '8 min ride · 3.2 km',
        'Loop return to Stay · 30 min ride · 22 km',
      ],
      3: [
        '16 min ride · 8.1 km',
        '24 min ride · 14.2 km',
        'Loop return to Stay · 20 min ride · 13 km',
      ],
      4: ['6 min ride · 2.2 km', '18 min ride · 13.8 km'],
    },
  ),
  _ModeOption(
    mode: _RouteMode.drive,
    label: 'Mobil',
    icon: Icons.directions_car_rounded,
    note: 'Car · Traffic-aware',
    days: {
      1: [
        '18 min drive · 6.2 km',
        '22 min drive · 11 km',
        '48 min drive · 28 km',
        'Loop return to Stay · 32 min drive · 18 km',
      ],
      2: [
        '34 min drive · 19 km',
        '10 min drive · 3.4 km',
        'Loop return to Stay · 42 min drive · 24 km',
      ],
      3: [
        '24 min drive · 8.5 km',
        '36 min drive · 15 km',
        'Loop return to Stay · 28 min drive · 14 km',
      ],
      4: ['8 min drive · 2.4 km', '24 min drive · 14.5 km'],
    },
  ),
  _ModeOption(
    mode: _RouteMode.transit,
    label: 'Transit',
    icon: Icons.directions_transit_rounded,
    note: 'Public Transit · Bus & shuttle',
    days: {
      1: [
        '32 min transit · 6.5 km',
        '38 min transit · 11.5 km',
        '1h 15m transit · 29 km',
        'Loop return to Stay · 52 min transit · 19 km',
      ],
      2: [
        '55 min shuttle · 20 km',
        '18 min shuttle · 3.8 km',
        'Loop return to Stay · 1h 05m shuttle · 25 km',
      ],
      3: [
        '40 min transit · 9 km',
        '56 min transit · 16 km',
        'Loop return to Stay · 45 min transit · 15 km',
      ],
      4: ['15 min transit · 2.6 km', '42 min shuttle · 15 km'],
    },
  ),
];

const Map<int, _DayMapSpec> _dayMapSpecs = {
  1: _DayMapSpec(
    label: 'Day 1 Loop · Ubud → Ungasan · 45.2 km',
    mainPoints: [
      Offset(62, 72),
      Offset(105, 32),
      Offset(155, 86),
      Offset(198, 48),
      Offset(245, 18),
      Offset(290, 96),
      Offset(332, 82),
    ],
    returnCtrl1: Offset(290, 132),
    returnCtrl2: Offset(110, 136),
    pins: [
      _MapPinData(x: 62, y: 72, number: '1', fill: Color(0xFF483EE5)),
      _MapPinData(x: 152, y: 56, number: '2', fill: Color(0xFF483EE5)),
      _MapPinData(x: 242, y: 46, number: '3', fill: Color(0xFF483EE5)),
      _MapPinData(x: 332, y: 82, number: '4', fill: Color(0xFF625BFF)),
    ],
  ),
  2: _DayMapSpec(
    label: 'Day 2 Loop · Bedugul → Jatiluwih · 46.4 km',
    mainPoints: [
      Offset(72, 86),
      Offset(115, 36),
      Offset(165, 28),
      Offset(210, 54),
      Offset(258, 82),
      Offset(292, 44),
      Offset(328, 74),
    ],
    returnCtrl1: Offset(280, 128),
    returnCtrl2: Offset(130, 132),
    pins: [
      _MapPinData(x: 72, y: 86, number: '1', fill: Color(0xFF483EE5)),
      _MapPinData(x: 210, y: 54, number: '2', fill: Color(0xFF483EE5)),
      _MapPinData(x: 328, y: 74, number: '3', fill: Color(0xFF625BFF)),
    ],
  ),
  3: _DayMapSpec(
    label: 'Day 3 Loop · Canggu → Tanah Lot · 37.5 km',
    mainPoints: [
      Offset(68, 62),
      Offset(120, 96),
      Offset(168, 38),
      Offset(218, 68),
      Offset(268, 98),
      Offset(298, 48),
      Offset(334, 66),
    ],
    returnCtrl1: Offset(285, 124),
    returnCtrl2: Offset(125, 122),
    pins: [
      _MapPinData(x: 68, y: 62, number: '1', fill: Color(0xFF483EE5)),
      _MapPinData(x: 218, y: 68, number: '2', fill: Color(0xFF483EE5)),
      _MapPinData(x: 334, y: 66, number: '3', fill: Color(0xFF625BFF)),
    ],
  ),
  4: _DayMapSpec(
    label: 'Day 4 Loop · Sanur → Return · 16.9 km',
    mainPoints: [
      Offset(78, 70),
      Offset(132, 42),
      Offset(178, 92),
      Offset(224, 64),
      Offset(272, 36),
      Offset(302, 74),
      Offset(334, 78),
    ],
    returnCtrl1: Offset(290, 116),
    returnCtrl2: Offset(140, 118),
    pins: [
      _MapPinData(x: 78, y: 70, number: '1', fill: Color(0xFF483EE5)),
      _MapPinData(x: 224, y: 64, number: '2', fill: Color(0xFF483EE5)),
      _MapPinData(x: 334, y: 78, number: '3', fill: Color(0xFF625BFF)),
    ],
  ),
};

const List<String> _dayTabLabels = [
  'Day 1 · Fri 14',
  'Day 2 · Sat 15',
  'Day 3 · Sun 16',
  'Day 4 · Mon 17',
];

const List<String> _monthsShort = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

class _SmartRoutePreviewScreenState extends State<SmartRoutePreviewScreen> {
  int _currentDay = 1;
  _RouteMode _currentMode = _RouteMode.drive;
  late String _travelById;
  late bool _isFlexDates;
  double _regenTurns = 0.0;

  @override
  void initState() {
    super.initState();
    final lower = widget.initialTravelBy.toLowerCase();
    _travelById = _findTravelBy(lower).id;
    _isFlexDates = widget.isFlexible;
  }

  _TravelByOption _findTravelBy(String id) {
    for (final opt in _travelByOptions) {
      if (opt.id == id) return opt;
    }
    return _travelByOptions.first;
  }

  _ModeOption _findMode(_RouteMode mode) {
    for (final opt in _modeOptions) {
      if (opt.mode == mode) return opt;
    }
    return _modeOptions[1];
  }

  String get _cityShort {
    final trimmed = widget.destination.split(',').first.trim();
    return trimmed.isEmpty ? 'Bali' : trimmed;
  }

  String get _originShort {
    final trimmed = widget.originShortName.trim();
    if (trimmed.isNotEmpty) return trimmed;
    final fromFull = widget.originFullLabel.split(',').first.trim();
    return fromFull.isEmpty ? 'Jakarta' : fromFull;
  }

  String get _tripTitle {
    final trimmed = widget.tripName.trim();
    return trimmed.isEmpty ? 'My First $_cityShort Escape' : trimmed;
  }

  String get _dateRangeLabel {
    DateTime start = widget.startDate ?? DateTime(2026, 11, 14);
    DateTime end = widget.endDate ?? DateTime(2026, 11, 17);
    if (_isFlexDates) {
      start = start.add(const Duration(days: 1));
      end = end.add(const Duration(days: 1));
    }
    final sMonth = _monthsShort[start.month - 1];
    final eMonth = _monthsShort[end.month - 1];
    if (sMonth == eMonth) {
      return start.day == end.day
          ? '${start.day} $sMonth'
          : '${start.day}–${end.day} $sMonth';
    }
    return '${start.day} $sMonth–${end.day} $eMonth';
  }

  List<_RouteStopData> _stopsForDay(int day, _TravelByOption travelBy) {
    switch (day) {
      case 2:
        return const [
          _RouteStopData(
            number: '1',
            time: '08:30 AM',
            duration: '1h 30m',
            title: 'Ulun Danu Beratan Temple',
            subtitle: 'Culture & Lake · Bedugul',
            imageUrl: _imgTemple,
          ),
          _RouteStopData(
            number: '2',
            time: '10:45 AM',
            duration: '1h 45m',
            title: 'Jatiluwih Rice Terraces',
            subtitle: 'Nature & UNESCO · Tabanan',
            imageUrl: _imgRiceTerrace,
          ),
          _RouteStopData(
            number: '3',
            time: '12:45 PM',
            duration: '1h 15m',
            title: 'Gong Jatiluwih Terrace',
            subtitle: 'Culinary & Views · Valley Lunch',
            icon: Icons.restaurant_rounded,
            isLoopReturnAfter: true,
          ),
        ];
      case 3:
        return const [
          _RouteStopData(
            number: '1',
            time: '09:30 AM',
            duration: '1h 15m',
            title: 'Crate Cafe · Canggu',
            subtitle: 'Food & Coffee · Morning Brunch',
            icon: Icons.local_cafe_rounded,
          ),
          _RouteStopData(
            number: '2',
            time: '11:30 AM',
            duration: '2h',
            title: 'Seminyak Beach & Boutiques',
            subtitle: 'Shopping & Coast · Seminyak',
            imageUrl: _imgBeach,
          ),
          _RouteStopData(
            number: '3',
            time: '04:30 PM',
            duration: '2h',
            title: 'Tanah Lot Sunset Temple',
            subtitle: 'Culture & Sunset · Tabanan',
            imageUrl: _imgTemple,
            isLoopReturnAfter: true,
          ),
        ];
      case 4:
        return [
          const _RouteStopData(
            number: '1',
            time: '07:30 AM',
            duration: '1h 30m',
            title: 'Sanur Sunrise Beach Walk',
            subtitle: 'Nature & Morning · Sanur',
            imageUrl: _imgBeach,
          ),
          const _RouteStopData(
            number: '2',
            time: '09:15 AM',
            duration: '1h',
            title: 'Pasar Sindhu Morning Market',
            subtitle: 'Food & Souvenirs · Sanur',
            icon: Icons.storefront_rounded,
          ),
          _RouteStopData(
            number: '3',
            time: '11:00 AM',
            duration: 'Departure',
            title: '$_cityShort → $_originShort ${travelBy.departVerb}',
            subtitle: travelBy.departSub,
            icon: travelBy.departIcon,
            isDeparture: true,
          ),
        ];
      case 1:
      default:
        return const [
          _RouteStopData(
            number: '1',
            time: '09:00 AM',
            duration: '1h 30m',
            title: 'Tegallalang Rice Terrace',
            subtitle: 'Nature & Morning Walk · Ubud',
            imageUrl: _imgRiceTerrace,
          ),
          _RouteStopData(
            number: '2',
            time: '11:00 AM',
            duration: '1h 45m',
            title: 'Tirta Empul Temple',
            subtitle: 'Culture & Heritage · Tampaksiring',
            imageUrl: _imgTemple,
          ),
          _RouteStopData(
            number: '3',
            time: '01:30 PM',
            duration: '1h 15m',
            title: 'Clear Cafe · Ubud Center',
            subtitle: 'Culinary & Cafes · Lunch Break',
            icon: Icons.restaurant_rounded,
          ),
          _RouteStopData(
            number: '4',
            time: '04:45 PM',
            duration: '2h',
            title: 'Melasti Beach Sunset',
            subtitle: 'Beaches & Nature · Ungasan',
            imageUrl: _imgBeach,
            isLoopReturnAfter: true,
          ),
        ];
    }
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          duration: const Duration(milliseconds: 2400),
        ),
      );
  }

  void _handleBack() {
    if (widget.onBack != null) {
      widget.onBack!();
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final travelBy = _findTravelBy(_travelById);
    final modeCfg = _findMode(_currentMode);
    final baseMap = _dayMapSpecs[_currentDay] ?? _dayMapSpecs[1]!;
    final mapLabel = _currentDay == 4
        ? 'Day 4 Loop · Sanur → ${travelBy.day4MapArea} · 16.9 km'
        : baseMap.label;
    final stops = _stopsForDay(_currentDay, travelBy);
    final legs = modeCfg.days[_currentDay] ?? const <String>[];
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: FuntaColors.surface,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildSummaryCard(travelBy),
                    const SizedBox(height: 20),
                    _buildMapPreviewCard(baseMap, mapLabel),
                    const SizedBox(height: 20),
                    _buildTransportModeSection(modeCfg),
                    const SizedBox(height: 20),
                    _buildDaySelectorTabs(),
                    const SizedBox(height: 16),
                    _buildTimeline(stops, legs, modeCfg),
                  ],
                ),
              ),
            ),
            _buildStickyFooter(bottomInset),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: FuntaColors.surface.withValues(alpha: 0.95),
        border: Border(
          bottom: BorderSide(
            color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: _handleBack,
            icon: const Icon(Icons.arrow_back_rounded, size: 22),
            color: FuntaColors.onSurface,
            tooltip: 'Go back',
            style: IconButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(40, 40),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
          const Text(
            'Smart Route Preview',
            style: TextStyle(
              fontSize: 16,
              height: 1.375,
              fontWeight: FontWeight.w700,
              color: FuntaColors.onSurface,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: FuntaColors.primaryFixed,
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text(
              'Step 2 of 2',
              style: TextStyle(
                fontSize: 11,
                height: 1.27,
                letterSpacing: 0.2,
                fontWeight: FontWeight.w600,
                color: FuntaColors.onPrimaryFixedVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(_TravelByOption travelBy) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F202033),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: FuntaColors.primaryFixed,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.alt_route_rounded,
                            size: 14,
                            color: FuntaColors.onPrimaryFixedVariant,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Everyday Smart Loop',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: FuntaColors.onPrimaryFixedVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _tripTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 20,
                        height: 1.35,
                        letterSpacing: -0.2,
                        fontWeight: FontWeight.w800,
                        color: FuntaColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$_cityShort, Indonesia · $_dateRangeLabel · ${widget.companion}',
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.38,
                        fontWeight: FontWeight.w500,
                        color: FuntaColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: () =>
                              setState(() => _isFlexDates = !_isFlexDates),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: _isFlexDates
                                  ? FuntaColors.tertiaryFixed
                                  : FuntaColors.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: _isFlexDates
                                    ? FuntaColors.tertiaryFixedDim
                                    : FuntaColors.outlineVariant
                                        .withValues(alpha: 0.4),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.date_range_rounded,
                                  size: 14,
                                  color: FuntaColors.primary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  _isFlexDates
                                      ? '±3d Flex: On'
                                      : '±3d Flex: Off',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: _isFlexDates
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                                    color: _isFlexDates
                                        ? FuntaColors.onTertiaryFixed
                                        : FuntaColors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (_isFlexDates)
                          const Text(
                            'Best fares & lighter crowds',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: FuntaColors.primary,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: FuntaColors.surfaceContainerLow,
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: _handleBack,
                  customBorder: const CircleBorder(),
                  child: const SizedBox(
                    width: 36,
                    height: 36,
                    child: Icon(
                      Icons.edit_outlined,
                      size: 18,
                      color: FuntaColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: FuntaColors.surfaceContainerLow.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(
                        travelBy.originIcon,
                        size: 16,
                        color: FuntaColors.primary,
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'From',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: FuntaColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          widget.originFullLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: FuntaColors.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Origin only',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: FuntaColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Travel by',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: FuntaColors.onSurfaceVariant,
                ),
              ),
              Text(
                travelBy.hint,
                style: const TextStyle(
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
              for (int i = 0; i < _travelByOptions.length; i++) ...[
                Expanded(child: _buildTravelByChip(_travelByOptions[i])),
                if (i < _travelByOptions.length - 1) const SizedBox(width: 6),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Divider(
            height: 1,
            color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  value: '4 Loops',
                  label: 'Every Day',
                  bgColor: FuntaColors.surfaceContainerLow,
                  valueColor: FuntaColors.primary,
                  labelColor: FuntaColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  value: '13 Stops',
                  label: 'Zero Backtrack',
                  bgColor: FuntaColors.surfaceContainerLow,
                  valueColor: FuntaColors.onSurface,
                  labelColor: FuntaColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  value: '-1h 45m',
                  label: 'Travel Saved',
                  bgColor: FuntaColors.tertiaryFixed.withValues(alpha: 0.6),
                  valueColor: FuntaColors.onTertiaryFixed,
                  labelColor: const Color(0xFF633F00),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTravelByChip(_TravelByOption option) {
    final isActive = option.id == _travelById;
    return GestureDetector(
      onTap: () => setState(() => _travelById = option.id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: isActive
              ? FuntaColors.primary
              : FuntaColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive
                ? FuntaColors.primary
                : FuntaColors.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              option.buttonIcon,
              size: 14,
              color: isActive
                  ? FuntaColors.onPrimary
                  : FuntaColors.onSurfaceVariant,
            ),
            const SizedBox(width: 3),
            Flexible(
              child: Text(
                option.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isActive
                      ? FuntaColors.onPrimary
                      : FuntaColors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricTile({
    required String value,
    required String label,
    required Color bgColor,
    required Color valueColor,
    required Color labelColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: labelColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapPreviewCard(_DayMapSpec spec, String mapLabel) {
    return Container(
      height: 160,
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.4),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F202033),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _SmartLoopMapPainter(spec: spec),
            ),
          ),
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: FuntaColors.surfaceContainerLowest
                      .withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0F202033),
                      blurRadius: 16,
                      offset: Offset(0, 4),
                    ),
                  ],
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
                    Flexible(
                      child: Text(
                        mapLabel,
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
          Positioned(
            bottom: 12,
            right: 12,
            child: Material(
              color: FuntaColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(999),
              elevation: 3,
              shadowColor: const Color(0x14202033),
              child: InkWell(
                onTap: () =>
                    _showToast('Full interactive route map is coming soon.'),
                borderRadius: BorderRadius.circular(999),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.map_outlined,
                        size: 16,
                        color: FuntaColors.primary,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Full Map',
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
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransportModeSection(_ModeOption modeCfg) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Transport mode',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: FuntaColors.onSurface,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                modeCfg.note,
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
        Row(
          children: [
            for (int i = 0; i < _modeOptions.length; i++) ...[
              Expanded(child: _buildModeButton(_modeOptions[i])),
              if (i < _modeOptions.length - 1) const SizedBox(width: 8),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildModeButton(_ModeOption opt) {
    final isActive = opt.mode == _currentMode;
    return GestureDetector(
      onTap: () => setState(() => _currentMode = opt.mode),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: isActive
              ? FuntaColors.primaryFixed
              : FuntaColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isActive
                ? FuntaColors.primary.withValues(alpha: 0.25)
                : FuntaColors.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              opt.icon,
              size: 18,
              color: isActive
                  ? FuntaColors.onPrimaryFixedVariant
                  : FuntaColors.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Text(
              opt.label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive
                    ? FuntaColors.onPrimaryFixedVariant
                    : FuntaColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDaySelectorTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (int i = 0; i < _dayTabLabels.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            _buildDayTab(day: i + 1, label: _dayTabLabels[i]),
          ],
        ],
      ),
    );
  }

  Widget _buildDayTab({required int day, required String label}) {
    final isActive = _currentDay == day;
    return GestureDetector(
      onTap: () => setState(() => _currentDay = day),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? FuntaColors.primaryContainer
              : FuntaColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(999),
          border: isActive
              ? null
              : Border.all(
                  color: FuntaColors.outlineVariant.withValues(alpha: 0.5),
                ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
            color: isActive
                ? FuntaColors.onPrimaryContainer
                : FuntaColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Widget _buildTimeline(
    List<_RouteStopData> stops,
    List<String> legs,
    _ModeOption modeCfg,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < stops.length; i++) ...[
          _buildStopCard(stops[i]),
          if (i < legs.length)
            _buildLegConnector(
              text: legs[i],
              icon: stops[i].isLoopReturnAfter
                  ? Icons.loop_rounded
                  : modeCfg.icon,
              isLoopReturn: stops[i].isLoopReturnAfter,
            ),
        ],
      ],
    );
  }

  Widget _buildStopCard(_RouteStopData stop) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F202033),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 64,
              height: 64,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (stop.imageUrl != null)
                    Image.network(
                      stop.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: FuntaColors.surfaceContainerLow,
                        child: const Icon(
                          Icons.landscape_outlined,
                          color: FuntaColors.primary,
                        ),
                      ),
                    )
                  else
                    Container(
                      color: stop.isDeparture
                          ? FuntaColors.primaryFixed
                          : FuntaColors.tertiaryFixed.withValues(alpha: 0.5),
                      child: Icon(
                        stop.icon ?? Icons.place_outlined,
                        size: 24,
                        color: stop.isDeparture
                            ? FuntaColors.onPrimaryFixedVariant
                            : FuntaColors.onTertiaryFixed,
                      ),
                    ),
                  Positioned(
                    top: 4,
                    left: 4,
                    child: Container(
                      width: 20,
                      height: 20,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: FuntaColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        stop.number,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.onPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      stop.time,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: FuntaColors.primary,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6),
                      child: Text(
                        '·',
                        style: TextStyle(
                          fontSize: 11,
                          color: FuntaColors.outline,
                        ),
                      ),
                    ),
                    Text(
                      stop.duration,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: FuntaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  stop.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onSurface,
                  ),
                ),
                Text(
                  stop.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: FuntaColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (stop.isDeparture)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: FuntaColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(999),
              ),
              child: const Text(
                'On Time',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: FuntaColors.primary,
                ),
              ),
            )
          else
            IconButton(
              onPressed: () =>
                  _showToast('Swap options for "${stop.title}" are coming soon.'),
              icon: const Icon(Icons.swap_horiz_rounded, size: 18),
              color: FuntaColors.outline,
              tooltip: 'Swap stop',
              style: IconButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(32, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLegConnector({
    required String text,
    required IconData icon,
    required bool isLoopReturn,
  }) {
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 6, 0, isLoopReturn ? 2 : 6),
      child: Row(
        children: [
          Container(
            width: 2,
            height: 20,
            decoration: BoxDecoration(
              color: FuntaColors.primary.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: isLoopReturn ? 12 : 10,
                vertical: isLoopReturn ? 5 : 3,
              ),
              decoration: BoxDecoration(
                color: isLoopReturn
                    ? FuntaColors.primaryFixed.withValues(alpha: 0.6)
                    : FuntaColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 14, color: FuntaColors.primary),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isLoopReturn
                            ? FuntaColors.onPrimaryFixedVariant
                            : FuntaColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStickyFooter(double bottomInset) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, 14, 20, 14 + bottomInset),
      decoration: BoxDecoration(
        color: FuntaColors.surface.withValues(alpha: 0.95),
        border: Border(
          top: BorderSide(
            color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
          ),
        ),
      ),
      child: Row(
        children: [
          Material(
            color: FuntaColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              onTap: () {
                setState(() => _regenTurns += 1.0);
                _showToast('Refreshed smart loop suggestions.');
              },
              borderRadius: BorderRadius.circular(999),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedRotation(
                      turns: _regenTurns,
                      duration: const Duration(milliseconds: 450),
                      child: const Icon(
                        Icons.refresh_rounded,
                        size: 18,
                        color: FuntaColors.onSurface,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Regenerate',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: FuntaColors.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Material(
              color: FuntaColors.primaryContainer,
              borderRadius: BorderRadius.circular(999),
              elevation: 6,
              shadowColor: const Color(0x28202033),
              child: InkWell(
                onTap: () => _showToast(
                  'Saved "$_tripTitle". Active trip view is coming soon.',
                ),
                borderRadius: BorderRadius.circular(999),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.check_circle_outline_rounded,
                        size: 20,
                        color: FuntaColors.onPrimaryContainer,
                      ),
                      SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Save Trip & Start',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: FuntaColors.onPrimaryContainer,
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
}

class _SmartLoopMapPainter extends CustomPainter {
  final _DayMapSpec spec;

  const _SmartLoopMapPainter({required this.spec});

  void _drawDashedPath(
    Canvas canvas,
    Path path,
    Paint paint,
    double dashLength,
    double gapLength,
  ) {
    final metrics = path.computeMetrics();
    for (final metric in metrics) {
      double distance = 0;
      while (distance < metric.length) {
        final next = (distance + dashLength).clamp(0.0, metric.length);
        final segment = metric.extractPath(distance, next);
        canvas.drawPath(segment, paint);
        distance += dashLength + gapLength;
      }
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 390.0, size.height / 160.0);

    // Subtle map grid
    final gridPaint = Paint()
      ..color = const Color(0xFFE2E0FA)
      ..strokeWidth = 1;
    for (final y in const [40.0, 80.0, 120.0]) {
      canvas.drawLine(Offset(0, y), Offset(390, y), gridPaint);
    }
    for (final x in const [78.0, 156.0, 234.0, 312.0]) {
      canvas.drawLine(Offset(x, 0), Offset(x, 160), gridPaint);
    }

    // Island coastline hint
    final coastPath = Path()
      ..moveTo(-10, 132)
      ..cubicTo(60, 108, 120, 140, 190, 124)
      ..cubicTo(260, 108, 320, 136, 400, 118)
      ..lineTo(400, 160)
      ..lineTo(-10, 160)
      ..close();
    final coastPaint = Paint()..color = const Color(0xFFE8E5FF);
    canvas.drawPath(coastPath, coastPaint);

    final pts = spec.mainPoints;
    if (pts.length >= 7) {
      // Closed loop return dashed arc
      final returnPath = Path()
        ..moveTo(pts.last.dx, pts.last.dy)
        ..cubicTo(
          spec.returnCtrl1.dx,
          spec.returnCtrl1.dy,
          spec.returnCtrl2.dx,
          spec.returnCtrl2.dy,
          pts.first.dx,
          pts.first.dy,
        );
      final returnPaint = Paint()
        ..color = const Color(0xFF625BFF).withValues(alpha: 0.35)
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      _drawDashedPath(canvas, returnPath, returnPaint, 4, 5);

      // Main forward loop dashed arc
      final mainPath = Path()
        ..moveTo(pts[0].dx, pts[0].dy)
        ..cubicTo(
          pts[1].dx,
          pts[1].dy,
          pts[2].dx,
          pts[2].dy,
          pts[3].dx,
          pts[3].dy,
        )
        ..cubicTo(
          pts[4].dx,
          pts[4].dy,
          pts[5].dx,
          pts[5].dy,
          pts[6].dx,
          pts[6].dy,
        );
      final mainPaint = Paint()
        ..color = const Color(0xFF483EE5)
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      _drawDashedPath(canvas, mainPath, mainPaint, 6, 6);
    }

    // Stop pins
    for (final pin in spec.pins) {
      final center = Offset(pin.x, pin.y);
      canvas.drawCircle(center, 12, Paint()..color = pin.fill);
      final tp = TextPainter(
        text: TextSpan(
          text: pin.number,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(pin.x - tp.width / 2, pin.y - tp.height / 2));
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SmartLoopMapPainter oldDelegate) {
    return oldDelegate.spec.label != spec.label;
  }
}
