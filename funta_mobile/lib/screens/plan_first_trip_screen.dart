import 'package:material_ui/material_ui.dart';
import '../theme/funta_theme.dart';
import 'multi_stop_smart_route_screen.dart';
import 'smart_route_preview_screen.dart';

class PlanFirstTripScreen extends StatefulWidget {
  final String initialDestination;
  final String initialTripName;
  final VoidCallback? onBack;

  const PlanFirstTripScreen({
    super.key,
    this.initialDestination = 'Bali, Indonesia',
    this.initialTripName = 'My First Bali Escape',
    this.onBack,
  });

  @override
  State<PlanFirstTripScreen> createState() => _PlanFirstTripScreenState();
}

enum _TripMode { single, multi }

enum _OriginMode { gps, stay, city }

const List<String> _stayQuickChips = [
  'Padma Resort Ubud',
  'Kuta Beach Hotel',
  'Canggu Villa Stay',
];

class _OriginOption {
  final String shortName;
  final String fullLabel;

  const _OriginOption({required this.shortName, required this.fullLabel});
}

class _TransportOption {
  final String label;
  final IconData icon;
  final String hint;

  const _TransportOption({
    required this.label,
    required this.icon,
    required this.hint,
  });
}

class _CatalogDest {
  final String city;
  final String region;

  const _CatalogDest({required this.city, required this.region});
}

class _PopularDest {
  final String id;
  final String name;
  final String fullLabel;
  final String subtitle;
  final String imageUrl;

  const _PopularDest({
    required this.id,
    required this.name,
    required this.fullLabel,
    required this.subtitle,
    required this.imageUrl,
  });
}

class _CompanionOption {
  final String label;
  final IconData icon;

  const _CompanionOption({required this.label, required this.icon});
}

class _TripFocusOption {
  final String id;
  final String label;
  final IconData icon;

  const _TripFocusOption({
    required this.id,
    required this.label,
    required this.icon,
  });
}

const List<_OriginOption> _originOptions = [
  _OriginOption(shortName: 'Jakarta', fullLabel: 'Jakarta, Indonesia'),
  _OriginOption(shortName: 'Surabaya', fullLabel: 'Surabaya, Indonesia'),
  _OriginOption(shortName: 'Bandung', fullLabel: 'Bandung, Indonesia'),
  _OriginOption(shortName: 'Medan', fullLabel: 'Medan, Indonesia'),
];

const List<_TransportOption> _transportOptions = [
  _TransportOption(
    label: 'Auto',
    icon: Icons.auto_awesome_rounded,
    hint: 'Recommended mix',
  ),
  _TransportOption(
    label: 'Plane',
    icon: Icons.flight_rounded,
    hint: 'Fastest for islands',
  ),
  _TransportOption(
    label: 'Car',
    icon: Icons.directions_car_rounded,
    hint: 'Flexible road trip',
  ),
  _TransportOption(
    label: 'Train',
    icon: Icons.train_rounded,
    hint: 'Scenic Java rail',
  ),
];

const List<_CatalogDest> _destCatalog = [
  _CatalogDest(city: 'Bali', region: 'Bali · Beaches & Culture'),
  _CatalogDest(
    city: 'Yogyakarta',
    region: 'DI Yogyakarta · Temples & Heritage',
  ),
  _CatalogDest(city: 'Lombok', region: 'West Nusa Tenggara · Islands'),
  _CatalogDest(city: 'Bandung', region: 'West Java · Highlands & Cafes'),
  _CatalogDest(
    city: 'Surabaya',
    region: 'East Java · City & Bromo Gateway',
  ),
  _CatalogDest(city: 'Malang', region: 'East Java · Cool Highlands'),
  _CatalogDest(city: 'Labuan Bajo', region: 'East Nusa Tenggara · Komodo'),
  _CatalogDest(city: 'Raja Ampat', region: 'West Papua · Diving & Islands'),
  _CatalogDest(city: 'Medan', region: 'North Sumatra · Lake Toba'),
  _CatalogDest(
    city: 'Belitung',
    region: 'Bangka Belitung · Granite Beaches',
  ),
  _CatalogDest(city: 'Semarang', region: 'Central Java · Kota Lama'),
  _CatalogDest(city: 'Jakarta', region: 'DKI Jakarta · Capital'),
];

const List<_PopularDest> _popularDestinations = [
  _PopularDest(
    id: 'bali',
    name: 'Bali',
    fullLabel: 'Bali, Indonesia',
    subtitle: 'Beaches',
    imageUrl:
        'https://lh3.googleusercontent.com/aida/ALJJyrA8Q5eJh0B_SDmGGnDAX_DgpVm-Kbhot_FqobHwoeg2Wuq6Ge7i44f2ib9zfRJ7qkAJIakd1S24__GGJiu0gM4cltPLuQ3gqr__-TkEJYfkzb2Cucp7TcvtZ4dzuPhEknJJyAsbXGvtvLEi9gt1SIfQcTBpTVOS-BzHRlp01mBr9tO-iLPhowvA1S5NbfpK9qOB3djb7qben4GpsFyTbG68pSFqk30prRETRfg37l0PYYdiGQ',
  ),
  _PopularDest(
    id: 'yogyakarta',
    name: 'Yogyakarta',
    fullLabel: 'Yogyakarta, Indonesia',
    subtitle: 'Temples',
    imageUrl:
        'https://lh3.googleusercontent.com/aida/ALJJyrDPeH5u0FejTCe1n5M1ZS7EE4hZk1DJu-kX1c2r8BwNzmPvf9o6vZ7uCogE0bY_ZicoBM5wSLFYjmj7mo7hxk0qzqyRvuNLkujSdo8WfvZekJCEO16Q_3HVlScRKgR2a5ZNnwqMM0AYtp148MeURcK3QJ5eNNFCAiNdnQtkXpJyslH-oSMStu0Ql_XdQ_j25s4vSnik9nF072SQKl7PdhbEoHhBH-niAJtYaP_ILgC7N9WJCA',
  ),
  _PopularDest(
    id: 'lombok',
    name: 'Lombok',
    fullLabel: 'Lombok, Indonesia',
    subtitle: 'Islands',
    imageUrl:
        'https://lh3.googleusercontent.com/aida/ALJJyrAhxMgynOBwGF7KTShaOOQQYc3KXpvVom4URzDi-NLPDtpznby9hdNZk1WCglVlAe2M-IrRqqK2W-WaXjoAW69Fr83CaTrmXqT6WnDufy-YGHmR09JATnOh79GTx3ejEnFsLLC_RzHRE-q5QaqSPeS4l83KeQiHFHG7UCWAIn1UZ80Dhd0nN2JOvvaUQedxVCbHkOzkINdydS48CQdp5kd5YD8dq8Ty79iKa_XbEUwzWvUl',
  ),
];

const List<_CompanionOption> _companionOptions = [
  _CompanionOption(label: 'Solo', icon: Icons.person_outline_rounded),
  _CompanionOption(label: 'Couple', icon: Icons.favorite_outline_rounded),
  _CompanionOption(label: 'Friends', icon: Icons.group_outlined),
  _CompanionOption(label: 'Family', icon: Icons.family_restroom_rounded),
];

const List<_TripFocusOption> _tripFocusOptions = [
  _TripFocusOption(
    id: 'beaches',
    label: 'Beaches & Nature',
    icon: Icons.beach_access_outlined,
  ),
  _TripFocusOption(
    id: 'culinary',
    label: 'Culinary & Cafes',
    icon: Icons.restaurant_outlined,
  ),
  _TripFocusOption(
    id: 'culture',
    label: 'Culture & Heritage',
    icon: Icons.temple_hindu_outlined,
  ),
  _TripFocusOption(
    id: 'hidden-gems',
    label: 'Hidden Gems',
    icon: Icons.explore_outlined,
  ),
  _TripFocusOption(
    id: 'relaxed',
    label: 'Relaxed Pace',
    icon: Icons.spa_outlined,
  ),
];

const List<String> _weekdays = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun'
];
const List<String> _months = [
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

class _PlanFirstTripScreenState extends State<PlanFirstTripScreen> {
  final TextEditingController _destController = TextEditingController();
  final TextEditingController _stayController = TextEditingController();
  late final TextEditingController _tripNameController;
  final FocusNode _destFocusNode = FocusNode();
  final FocusNode _stayFocusNode = FocusNode();

  _OriginMode _originMode = _OriginMode.city;
  _OriginOption _origin = _originOptions.first;
  bool _isOriginMenuOpen = false;
  _TransportOption _transport = _transportOptions.first;

  _TripMode _tripMode = _TripMode.single;
  late List<String> _selectedDests;
  bool _isDropdownOpen = false;

  DateTime _startDate = DateTime(2026, 11, 14);
  DateTime _endDate = DateTime(2026, 11, 17);
  bool _isFlexible = false;
  String _selectedCompanion = 'Couple';
  final Set<String> _selectedFocuses = {'beaches', 'culinary'};

  @override
  void initState() {
    super.initState();
    final initialShort = widget.initialDestination.split(',').first.trim();
    _selectedDests = [initialShort.isEmpty ? 'Bali' : initialShort];
    _tripNameController = TextEditingController(text: widget.initialTripName);
    _destFocusNode.addListener(_onSearchFocusChanged);
  }

  @override
  void dispose() {
    _destFocusNode.removeListener(_onSearchFocusChanged);
    _destController.dispose();
    _stayController.dispose();
    _tripNameController.dispose();
    _destFocusNode.dispose();
    _stayFocusNode.dispose();
    super.dispose();
  }

  bool get _hideDestPicker =>
      _tripMode == _TripMode.single &&
      (_originMode == _OriginMode.gps || _originMode == _OriginMode.stay);

  bool get _showIntercityTravel =>
      _originMode != _OriginMode.city && !_hideDestPicker;

  String get _activeStayName {
    final trimmed = _stayController.text.trim();
    return trimmed.isEmpty ? 'Padma Resort Ubud' : trimmed;
  }

  String get _currentOriginShort {
    switch (_originMode) {
      case _OriginMode.gps:
        return 'Current Location';
      case _OriginMode.stay:
        return _activeStayName;
      case _OriginMode.city:
        return _origin.shortName;
    }
  }

  String get _currentOriginFull {
    switch (_originMode) {
      case _OriginMode.gps:
        return 'Current Location · South Jakarta';
      case _OriginMode.stay:
        return _activeStayName;
      case _OriginMode.city:
        return _origin.fullLabel;
    }
  }

  IconData get _originActiveIcon {
    switch (_originMode) {
      case _OriginMode.gps:
        return Icons.my_location_rounded;
      case _OriginMode.stay:
        return Icons.hotel_outlined;
      case _OriginMode.city:
        return Icons.location_city_rounded;
    }
  }

  String get _originSubLabel {
    switch (_originMode) {
      case _OriginMode.gps:
        return _hideDestPicker
            ? 'Already at destination · Continue to Dates & Group'
            : 'Detected via GPS · Route starts here';
      case _OriginMode.stay:
        return _hideDestPicker
            ? 'Your stay · Continue to Dates & Group'
            : 'Your stay · Daily loop starts here';
      case _OriginMode.city:
        return 'Departure only · Not a stop';
    }
  }

  void _onSearchFocusChanged() {
    if (_destFocusNode.hasFocus) {
      setState(() => _isDropdownOpen = true);
    }
  }

  int get _nights {
    final start = DateTime(_startDate.year, _startDate.month, _startDate.day);
    final end = DateTime(_endDate.year, _endDate.month, _endDate.day);
    final diff = end.difference(start).inDays;
    return diff < 0 ? 0 : diff;
  }

  int get _days => _nights + 1;

  String get _cleanedQuery => _destController.text
      .replaceAll(RegExp(r', Indonesia$', caseSensitive: false), '')
      .trim();

  List<_CatalogDest> get _dropdownMatches {
    final q = _cleanedQuery.toLowerCase();
    final originLower = _currentOriginShort.toLowerCase();
    final matches = <_CatalogDest>[];
    for (final item in _destCatalog) {
      if (item.city.toLowerCase() == originLower) continue;
      if (q.isEmpty ||
          item.city.toLowerCase().contains(q) ||
          item.region.toLowerCase().contains(q)) {
        matches.add(item);
        if (matches.length >= 5) break;
      }
    }
    return matches;
  }

  bool _hasExactMatch(List<_CatalogDest> matches, String query) {
    final lower = query.toLowerCase();
    for (final item in matches) {
      if (item.city.toLowerCase() == lower) return true;
    }
    return false;
  }

  String get _destRouteText => _selectedDests.join(' → ');

  String get _transportSummarySuffix => (_transport.label == 'Auto' ||
          _hideDestPicker ||
          _originMode == _OriginMode.city)
      ? ''
      : ' by ${_transport.label}';

  String get _flexSummarySuffix => _isFlexible ? ' (±3d)' : '';

  String _formatDateLabel(DateTime dt) {
    final weekday = _weekdays[dt.weekday - 1];
    final month = _months[dt.month - 1];
    return '$weekday, ${dt.day} $month';
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          duration: const Duration(milliseconds: 2400),
        ),
      );
  }

  void _setTripMode(_TripMode mode) {
    if (_tripMode == mode) return;
    setState(() {
      _tripMode = mode;
      if (mode == _TripMode.multi) {
        if (_selectedDests.length == 1 &&
            !_selectedDests.contains('Yogyakarta')) {
          _selectedDests = ['Yogyakarta', _selectedDests.first];
        }
      } else {
        final keep = _selectedDests.isNotEmpty ? _selectedDests.last : 'Bali';
        _selectedDests = [keep];
      }
      _destController.clear();
      _isDropdownOpen = false;
    });
    _destFocusNode.unfocus();
  }

  void _addDestination(String cityName) {
    final clean = cityName.trim();
    if (clean.isEmpty) return;
    setState(() {
      if (_tripMode == _TripMode.single) {
        _selectedDests = [clean];
      } else {
        final exists =
            _selectedDests.any((d) => d.toLowerCase() == clean.toLowerCase());
        if (!exists) {
          _selectedDests.add(clean);
        }
      }
      _destController.clear();
      _isDropdownOpen = false;
    });
    _destFocusNode.unfocus();
  }

  void _removeDestination(String cityName) {
    if (_selectedDests.length <= 1) return;
    setState(() {
      _selectedDests.removeWhere((d) => d == cityName);
    });
  }

  void _onTapPopularDest(_PopularDest dest) {
    setState(() {
      if (_tripMode == _TripMode.single) {
        _selectedDests = [dest.name];
      } else {
        if (_selectedDests.contains(dest.name)) {
          if (_selectedDests.length > 1) {
            _selectedDests.remove(dest.name);
          }
        } else {
          _selectedDests.add(dest.name);
        }
      }
      _destController.clear();
      _isDropdownOpen = false;
    });
    _destFocusNode.unfocus();
  }

  void _onSearchSubmitted(String _) {
    final matches = _dropdownMatches;
    if (matches.isNotEmpty) {
      _addDestination(matches.first.city);
    } else if (_cleanedQuery.isNotEmpty) {
      _addDestination(_cleanedQuery);
    }
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2025, 1, 1),
      lastDate: DateTime(2032, 12, 31),
    );
    if (picked == null) return;
    setState(() {
      _startDate = picked;
      if (_endDate.isBefore(picked)) {
        _endDate = picked.add(const Duration(days: 1));
      }
    });
  }

  Future<void> _pickEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate.isBefore(_startDate) ? _startDate : _endDate,
      firstDate: _startDate,
      lastDate: DateTime(2032, 12, 31),
    );
    if (picked == null) return;
    setState(() => _endDate = picked);
  }

  void _toggleFocus(String id) {
    setState(() {
      if (_selectedFocuses.contains(id)) {
        _selectedFocuses.remove(id);
      } else if (_selectedFocuses.length >= 3) {
        _showToast('You can select up to 3 trip focuses.');
      } else {
        _selectedFocuses.add(id);
      }
    });
  }

  void _handleBuildRoute() {
    if (!_hideDestPicker && _selectedDests.isEmpty) {
      _showToast('Please select a destination first.');
      _destFocusNode.requestFocus();
      return;
    }
    final effectiveDest =
        _selectedDests.isNotEmpty ? _selectedDests.first : 'Bali';
    final name = _tripNameController.text.trim().isEmpty
        ? '${_hideDestPicker ? effectiveDest : _destRouteText} Trip'
        : _tripNameController.text.trim();
    if (_tripMode == _TripMode.single) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => SmartRoutePreviewScreen(
            tripName: name,
            destination: effectiveDest,
            originFullLabel: _currentOriginFull,
            originShortName: _currentOriginShort,
            initialTravelBy: _transport.label.toLowerCase(),
            startDate: _startDate,
            endDate: _endDate,
            isFlexible: _isFlexible,
            companion: _selectedCompanion,
          ),
        ),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MultiStopSmartRouteScreen(
          tripName: name,
          destinations: List<String>.from(_selectedDests),
          originFullLabel: _currentOriginFull,
          originShortName: _currentOriginShort,
          initialTravelBy: _transport.label.toLowerCase(),
          isFlexible: _isFlexible,
          companion: _selectedCompanion,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return GestureDetector(
      onTap: () {
        if (_isDropdownOpen) {
          setState(() => _isDropdownOpen = false);
        }
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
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
                      _buildHeroCard(),
                      const SizedBox(height: 24),
                      _buildOriginAndDestinationSection(),
                      const SizedBox(height: 24),
                      _buildDatesAndGroupSection(),
                      const SizedBox(height: 24),
                      _buildTripFocusSection(),
                      const SizedBox(height: 24),
                      _buildTripNameSection(),
                    ],
                  ),
                ),
              ),
              _buildStickyFooter(bottomInset),
            ],
          ),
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
            color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: widget.onBack ?? () => Navigator.of(context).pop(),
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
            'Plan Your First Trip',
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
              'Step 1 of 2',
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

  Widget _buildHeroCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: FuntaColors.primary,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14202033),
            blurRadius: 32,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: FuntaColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.auto_awesome_rounded,
                  size: 14,
                  color: FuntaColors.primary,
                ),
                SizedBox(width: 6),
                Text(
                  'Smart Route Builder',
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.27,
                    letterSpacing: 0.2,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Build your first itinerary in seconds',
            style: TextStyle(
              fontSize: 20,
              height: 1.3,
              letterSpacing: -0.2,
              fontWeight: FontWeight.w800,
              color: FuntaColors.onPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Pick a city, dates, and what you want to see. FUNTA arranges your stops in the fastest order.',
            style: TextStyle(
              fontSize: 13,
              height: 1.46,
              fontWeight: FontWeight.w500,
              color: FuntaColors.onPrimary.withValues(alpha: 0.95),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepBadge(String step) {
    return Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: FuntaColors.primaryFixed,
        shape: BoxShape.circle,
      ),
      child: Text(
        step,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: FuntaColors.onPrimaryFixedVariant,
        ),
      ),
    );
  }

  Widget _buildOriginSourceTab({
    required _OriginMode mode,
    required IconData icon,
    required String label,
  }) {
    final isSelected = _originMode == mode;
    return GestureDetector(
      onTap: () => setState(() {
        _originMode = mode;
        _isOriginMenuOpen = false;
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? FuntaColors.surfaceContainerLowest
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: isSelected
              ? const [
                  BoxShadow(
                    color: Color(0x0F202033),
                    blurRadius: 12,
                    offset: Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 14,
              color: isSelected
                  ? FuntaColors.primary
                  : FuntaColors.onSurfaceVariant,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected
                      ? FuntaColors.primary
                      : FuntaColors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStartingPointCard() {
    final badgeText = _hideDestPicker ? 'In destination' : 'Departure only';
    final trailingIcon = _originMode == _OriginMode.city
        ? (_isOriginMenuOpen
            ? Icons.expand_less_rounded
            : Icons.expand_more_rounded)
        : (_originMode == _OriginMode.gps
            ? Icons.refresh_rounded
            : Icons.edit_outlined);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: FuntaColors.surfaceContainer),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.trip_origin_rounded,
                    size: 18,
                    color: FuntaColors.primary,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Starting point',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: FuntaColors.onSurface,
                    ),
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                decoration: BoxDecoration(
                  color: FuntaColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  badgeText,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: FuntaColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: FuntaColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildOriginSourceTab(
                    mode: _OriginMode.gps,
                    icon: Icons.my_location_rounded,
                    label: 'Use GPS',
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: _buildOriginSourceTab(
                    mode: _OriginMode.stay,
                    icon: Icons.hotel_outlined,
                    label: 'My Stay',
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: _buildOriginSourceTab(
                    mode: _OriginMode.city,
                    icon: Icons.location_city_rounded,
                    label: 'City',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Material(
            color: FuntaColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              onTap: () {
                if (_originMode == _OriginMode.city) {
                  setState(() => _isOriginMenuOpen = !_isOriginMenuOpen);
                } else if (_originMode == _OriginMode.gps) {
                  _showToast('Updated GPS starting location.');
                } else {
                  _stayFocusNode.requestFocus();
                }
              },
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Icon(
                            _originActiveIcon,
                            size: 18,
                            color: FuntaColors.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _currentOriginFull,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: FuntaColors.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _originSubLabel,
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
                    const SizedBox(width: 8),
                    Icon(trailingIcon, size: 20, color: FuntaColors.outline),
                  ],
                ),
              ),
            ),
          ),
          if (_originMode == _OriginMode.stay) ...[
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: FuntaColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: FuntaColors.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
              child: TextField(
                controller: _stayController,
                focusNode: _stayFocusNode,
                onChanged: (_) => setState(() {}),
                style: const TextStyle(
                  fontSize: 13,
                  color: FuntaColors.onSurface,
                ),
                decoration: const InputDecoration(
                  hintText: 'Enter hotel, villa, or stay address...',
                  hintStyle: TextStyle(color: FuntaColors.outline),
                  border: InputBorder.none,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  prefixIcon: Icon(
                    Icons.hotel_outlined,
                    size: 18,
                    color: FuntaColors.outline,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final stay in _stayQuickChips)
                  GestureDetector(
                    onTap: () => setState(() => _stayController.text = stay),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: FuntaColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        stay,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: FuntaColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
          if (_originMode == _OriginMode.city && _isOriginMenuOpen) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _buildOriginOptionTile(_originOptions[0])),
                const SizedBox(width: 8),
                Expanded(child: _buildOriginOptionTile(_originOptions[1])),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: _buildOriginOptionTile(_originOptions[2])),
                const SizedBox(width: 8),
                Expanded(child: _buildOriginOptionTile(_originOptions[3])),
              ],
            ),
          ],
          if (_showIntercityTravel) ...[
            const SizedBox(height: 12),
            const Divider(height: 1, color: FuntaColors.surfaceContainer),
            const SizedBox(height: 10),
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
                  _transport.hint,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: FuntaColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (int i = 0; i < _transportOptions.length; i++) ...[
                  Expanded(child: _buildTransportChip(_transportOptions[i])),
                  if (i < _transportOptions.length - 1)
                    const SizedBox(width: 6),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOriginOptionTile(_OriginOption option) {
    final isSelected = _origin.shortName == option.shortName;
    return GestureDetector(
      onTap: () => setState(() {
        _origin = option;
        _isOriginMenuOpen = false;
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? FuntaColors.primaryFixed
              : FuntaColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? FuntaColors.primary : Colors.transparent,
          ),
        ),
        child: Text(
          option.shortName,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            color: isSelected
                ? FuntaColors.onPrimaryFixedVariant
                : FuntaColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Widget _buildTransportChip(_TransportOption option) {
    final isSelected = _transport.label == option.label;
    return GestureDetector(
      onTap: () => setState(() => _transport = option),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: isSelected
              ? FuntaColors.primaryFixed
              : FuntaColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? FuntaColors.primary : Colors.transparent,
          ),
        ),
        child: Column(
          children: [
            Icon(
              option.icon,
              size: 18,
              color: isSelected
                  ? FuntaColors.onPrimaryFixedVariant
                  : FuntaColors.onSurfaceVariant,
            ),
            const SizedBox(height: 2),
            Text(
              option.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                color: isSelected
                    ? FuntaColors.onPrimaryFixedVariant
                    : FuntaColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModeSegmentedControl() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildModeTab(
              mode: _TripMode.single,
              icon: Icons.location_city_rounded,
              label: 'Single City',
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _buildModeTab(
              mode: _TripMode.multi,
              icon: Icons.alt_route_rounded,
              label: 'Multi-Stop',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeTab({
    required _TripMode mode,
    required IconData icon,
    required String label,
  }) {
    final isSelected = _tripMode == mode;
    return GestureDetector(
      onTap: () => _setTripMode(mode),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? FuntaColors.surfaceContainerLowest
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected
              ? const [
                  BoxShadow(
                    color: Color(0x0F202033),
                    blurRadius: 16,
                    offset: Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected
                  ? FuntaColors.primary
                  : FuntaColors.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? FuntaColors.primary
                    : FuntaColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedDestinationsCard() {
    final isMulti = _tripMode == _TripMode.multi;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isMulti
                    ? 'Route (${_selectedDests.length} ${_selectedDests.length == 1 ? 'stop' : 'stops'})'
                    : 'Selected destination',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: FuntaColors.onSurfaceVariant,
                ),
              ),
              Text(
                isMulti ? 'Add more below or search' : 'Pick below or search',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: FuntaColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: isMulti
                ? [
                    for (int i = 0; i < _selectedDests.length; i++) ...[
                      if (i > 0)
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 16,
                          color: FuntaColors.outline,
                        ),
                      _buildMultiStopChip(_selectedDests[i], i + 1),
                    ],
                  ]
                : [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: FuntaColors.primaryFixed,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 15,
                            color: FuntaColors.onPrimaryFixedVariant,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _selectedDests.isNotEmpty
                                ? _selectedDests.first
                                : 'Bali',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: FuntaColors.onPrimaryFixedVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
          ),
        ],
      ),
    );
  }

  Widget _buildMultiStopChip(String city, int order) {
    final canRemove = _selectedDests.length > 1;
    return Container(
      padding: EdgeInsets.fromLTRB(10, 4, canRemove ? 6 : 10, 4),
      decoration: BoxDecoration(
        color: FuntaColors.primaryFixed,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 16,
            height: 16,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: FuntaColors.primary,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$order',
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: FuntaColors.onPrimary,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            city,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: FuntaColors.onPrimaryFixedVariant,
            ),
          ),
          if (canRemove) ...[
            const SizedBox(width: 4),
            GestureDetector(
              onTap: () => _removeDestination(city),
              child: const SizedBox(
                width: 20,
                height: 20,
                child: Icon(
                  Icons.close_rounded,
                  size: 14,
                  color: FuntaColors.onPrimaryFixedVariant,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSearchDropdown() {
    final matches = _dropdownMatches;
    final query = _cleanedQuery;
    final showCustom = query.isNotEmpty && !_hasExactMatch(matches, query);

    if (!_isDropdownOpen || (matches.isEmpty && !showCustom)) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.6),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1E202033),
            blurRadius: 32,
            offset: Offset(0, 12),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < matches.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
              ),
            _buildCatalogRow(matches[i]),
          ],
          if (showCustom) ...[
            if (matches.isNotEmpty)
              Divider(
                height: 1,
                color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
              ),
            _buildCustomAddRow(query),
          ],
        ],
      ),
    );
  }

  Widget _buildCatalogRow(_CatalogDest item) {
    final alreadyAdded =
        _selectedDests.any((d) => d.toLowerCase() == item.city.toLowerCase());
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _addDestination(item.city),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: FuntaColors.primaryFixed,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.location_on_outlined,
                  size: 18,
                  color: FuntaColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.city,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.onSurface,
                      ),
                    ),
                    Text(
                      item.region,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: FuntaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                alreadyAdded ? Icons.check_rounded : Icons.add_rounded,
                size: 18,
                color: FuntaColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCustomAddRow(String query) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _addDestination(query),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: FuntaColors.tertiaryFixed,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.add_location_alt_outlined,
                  size: 18,
                  color: FuntaColors.onTertiaryFixed,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Add "$query"',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.onSurface,
                      ),
                    ),
                    const Text(
                      'Custom destination',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: FuntaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.add_rounded,
                size: 18,
                color: FuntaColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOriginAndDestinationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                _buildStepBadge('1'),
                const SizedBox(width: 8),
                const Text(
                  'Where are you going?',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onSurface,
                  ),
                ),
              ],
            ),
            const Text(
              'Required',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: FuntaColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _buildModeSegmentedControl(),
        const SizedBox(height: 16),
        _buildStartingPointCard(),
        if (!_hideDestPicker) ...[
          const SizedBox(height: 16),
          _buildSelectedDestinationsCard(),
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
              color: FuntaColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: FuntaColors.outlineVariant.withValues(alpha: 0.5),
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0F202033),
                  blurRadius: 24,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: TextField(
              controller: _destController,
              focusNode: _destFocusNode,
              onTap: () => setState(() => _isDropdownOpen = true),
              onChanged: (_) => setState(() => _isDropdownOpen = true),
              onSubmitted: _onSearchSubmitted,
              textInputAction: TextInputAction.done,
              style: const TextStyle(
                fontSize: 15,
                color: FuntaColors.onSurface,
              ),
              decoration: InputDecoration(
                hintText: _tripMode == _TripMode.multi
                    ? 'Search city to add as next stop...'
                    : 'Search any city (e.g. Bandung)...',
                hintStyle: const TextStyle(color: FuntaColors.outline),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  size: 20,
                  color: FuntaColors.outline,
                ),
                suffixIcon: _destController.text.trim().isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          setState(() {
                            _destController.clear();
                            _isDropdownOpen = true;
                          });
                          _destFocusNode.requestFocus();
                        },
                        icon: const Icon(Icons.close_rounded, size: 18),
                        color: FuntaColors.outline,
                        tooltip: 'Clear search',
                      )
                    : null,
              ),
            ),
          ),
          _buildSearchDropdown(),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Popular picks',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: FuntaColors.onSurfaceVariant,
                  ),
                ),
                Text(
                  _tripMode == _TripMode.multi
                      ? 'Tap to add or remove'
                      : 'Tap to select',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: FuntaColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (int i = 0; i < _popularDestinations.length; i++) ...[
                Expanded(
                  child: _buildDestinationCard(
                    _popularDestinations[i],
                    _selectedDests.contains(_popularDestinations[i].name),
                  ),
                ),
                if (i < _popularDestinations.length - 1)
                  const SizedBox(width: 10),
              ],
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildDestinationCard(_PopularDest dest, bool isSelected) {
    return GestureDetector(
      onTap: () => _onTapPopularDest(dest),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: FuntaColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? FuntaColors.primary : Colors.transparent,
            width: 2,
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                height: 92,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      dest.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: FuntaColors.surfaceContainerLow,
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.landscape_outlined,
                          color: FuntaColors.outline,
                        ),
                      ),
                    ),
                    if (isSelected)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: const BoxDecoration(
                            color: FuntaColors.primary,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Color(0x33000000),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            size: 14,
                            color: FuntaColors.onPrimary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dest.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: FuntaColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    dest.subtitle,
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
  }

  Widget _buildDatesAndGroupSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                _buildStepBadge('2'),
                const SizedBox(width: 8),
                const Text(
                  'Dates & Group',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: FuntaColors.tertiaryFixed,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$_days ${_days == 1 ? 'Day' : 'Days'} · $_nights ${_nights == 1 ? 'Night' : 'Nights'}${_isFlexible ? ' · ±3d flex' : ''}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: FuntaColors.onTertiaryFixed,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: FuntaColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: FuntaColors.surfaceContainer),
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
                children: [
                  Expanded(
                    child: _buildDateTile(
                      label: 'START',
                      icon: Icons.calendar_today_outlined,
                      date: _startDate,
                      onTap: _pickStartDate,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildDateTile(
                      label: 'END',
                      icon: Icons.event_outlined,
                      date: _endDate,
                      onTap: _pickEndDate,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(height: 1, color: FuntaColors.surfaceContainer),
              const SizedBox(height: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.date_range_outlined,
                            size: 18,
                            color: FuntaColors.primary,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Flexible dates (±3 days)',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: FuntaColors.onSurface,
                            ),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () => setState(() => _isFlexible = !_isFlexible),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 44,
                          height: 24,
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: _isFlexible
                                ? FuntaColors.primaryContainer
                                : FuntaColors.outlineVariant,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: AnimatedAlign(
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeOutCubic,
                            alignment: _isFlexible
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Container(
                              width: 20,
                              height: 20,
                              decoration: const BoxDecoration(
                                color: FuntaColors.surfaceContainerLowest,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Color(0x26000000),
                                    blurRadius: 4,
                                    offset: Offset(0, 1),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_isFlexible) ...[
                    const SizedBox(height: 6),
                    const Padding(
                      padding: EdgeInsets.only(left: 26),
                      child: Text(
                        'Searching ±3 days for best fares & lighter crowds',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: FuntaColors.primary,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1, color: FuntaColors.surfaceContainer),
              const SizedBox(height: 12),
              const Text(
                "Who's traveling?",
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: FuntaColors.onSurface,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (int i = 0; i < _companionOptions.length; i++) ...[
                    Expanded(
                      child: _buildCompanionChip(_companionOptions[i]),
                    ),
                    if (i < _companionOptions.length - 1)
                      const SizedBox(width: 8),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDateTile({
    required String label,
    required IconData icon,
    required DateTime date,
    required VoidCallback onTap,
  }) {
    return Material(
      color: FuntaColors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 15, color: FuntaColors.primary),
                  const SizedBox(width: 5),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 11,
                      letterSpacing: 0.5,
                      fontWeight: FontWeight.w600,
                      color: FuntaColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                _formatDateLabel(date),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: FuntaColors.onSurface,
                ),
              ),
              Text(
                '${date.year}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: FuntaColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompanionChip(_CompanionOption option) {
    final isSelected = _selectedCompanion == option.label;
    return GestureDetector(
      onTap: () => setState(() => _selectedCompanion = option.label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          color: isSelected
              ? FuntaColors.primaryFixed
              : FuntaColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? FuntaColors.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Icon(
              option.icon,
              size: 20,
              color: isSelected
                  ? FuntaColors.onPrimaryFixedVariant
                  : FuntaColors.onSurfaceVariant,
            ),
            const SizedBox(height: 4),
            Text(
              option.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                color: isSelected
                    ? FuntaColors.onPrimaryFixedVariant
                    : FuntaColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTripFocusSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                _buildStepBadge('3'),
                const SizedBox(width: 8),
                const Text(
                  'Trip Focus',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onSurface,
                  ),
                ),
              ],
            ),
            const Text(
              'Optional · Up to 3',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: FuntaColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'Helps FUNTA pick the best stops for your route.',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: FuntaColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in _tripFocusOptions)
              _buildFocusChip(option, _selectedFocuses.contains(option.id)),
          ],
        ),
      ],
    );
  }

  Widget _buildFocusChip(_TripFocusOption option, bool isSelected) {
    return GestureDetector(
      onTap: () => _toggleFocus(option.id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? FuntaColors.primaryContainer
              : FuntaColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(999),
          border: isSelected
              ? null
              : Border.all(
                  color: FuntaColors.outlineVariant.withValues(alpha: 0.6),
                ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              option.icon,
              size: 16,
              color: isSelected
                  ? FuntaColors.onPrimaryContainer
                  : FuntaColors.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Text(
              option.label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isSelected
                    ? FuntaColors.onPrimaryContainer
                    : FuntaColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTripNameSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
              color: FuntaColors.outlineVariant.withValues(alpha: 0.5),
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0F202033),
                blurRadius: 24,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: TextField(
            controller: _tripNameController,
            style: const TextStyle(
              fontSize: 15,
              color: FuntaColors.onSurface,
            ),
            decoration: const InputDecoration(
              hintText: 'e.g. Weekend in Yogyakarta',
              hintStyle: TextStyle(color: FuntaColors.outline),
              border: InputBorder.none,
              contentPadding:
                  EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              prefixIcon: Icon(
                Icons.edit_outlined,
                size: 18,
                color: FuntaColors.outline,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStickyFooter(double bottomInset) {
    final ctaLabel = _tripMode == _TripMode.multi
        ? 'Build Multi-Stop Route'
        : 'Build Smart Route';

    return Container(
      padding: EdgeInsets.fromLTRB(20, 14, 20, 14 + bottomInset),
      decoration: BoxDecoration(
        color: FuntaColors.surface.withValues(alpha: 0.95),
        border: Border(
          top: BorderSide(
            color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    _hideDestPicker
                        ? 'From $_currentOriginShort · $_days ${_days == 1 ? 'Day' : 'Days'}$_flexSummarySuffix · $_selectedCompanion'
                        : 'From $_currentOriginShort$_transportSummarySuffix · $_destRouteText · $_days ${_days == 1 ? 'Day' : 'Days'}$_flexSummarySuffix · $_selectedCompanion',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: FuntaColors.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Auto-optimized route',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: FuntaColors.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: Material(
              color: FuntaColors.primaryContainer,
              borderRadius: BorderRadius.circular(999),
              elevation: 6,
              shadowColor: const Color(0x28202033),
              child: InkWell(
                onTap: _handleBuildRoute,
                borderRadius: BorderRadius.circular(999),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.route_rounded,
                        size: 20,
                        color: FuntaColors.onPrimaryContainer,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        ctaLabel,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: FuntaColors.onPrimaryContainer,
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
