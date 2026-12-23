import 'package:material_ui/material_ui.dart';
import '../theme/funta_theme.dart';

class MultiStopSmartRouteScreen extends StatefulWidget {
  final String tripName;
  final List<String> destinations;
  final String originFullLabel;
  final String originShortName;
  final String initialTravelBy;
  final bool isFlexible;
  final String companion;
  final VoidCallback? onBack;

  const MultiStopSmartRouteScreen({
    super.key,
    this.tripName = 'Yogyakarta Cultural Escape',
    this.destinations = const ['Yogyakarta', 'Bali'],
    this.originFullLabel = 'Jakarta, Indonesia',
    this.originShortName = 'Jakarta',
    this.initialTravelBy = 'auto',
    this.isFlexible = false,
    this.companion = 'Couple',
    this.onBack,
  });

  @override
  State<MultiStopSmartRouteScreen> createState() =>
      _MultiStopSmartRouteScreenState();
}

class _TravelModeSpec {
  final String id;
  final String label;
  final IconData buttonIcon;
  final IconData originIcon;
  final String hint;
  final IconData legIcon;
  final String legDuration;
  final String saved;
  final String day3Heading;
  final String day3Sub;
  final String day3StopVerb;
  final String day3StopCat;
  final String day3Transit;
  final String day6StopVerb;
  final String day6StopCat;

  const _TravelModeSpec({
    required this.id,
    required this.label,
    required this.buttonIcon,
    required this.originIcon,
    required this.hint,
    required this.legIcon,
    required this.legDuration,
    required this.saved,
    required this.day3Heading,
    required this.day3Sub,
    required this.day3StopVerb,
    required this.day3StopCat,
    required this.day3Transit,
    required this.day6StopVerb,
    required this.day6StopCat,
  });
}

class _MultiStopItem {
  final String time;
  final String title;
  final String category;
  final String imageUrl;
  final String? transit;

  const _MultiStopItem({
    required this.time,
    required this.title,
    required this.category,
    required this.imageUrl,
    this.transit,
  });

  _MultiStopItem copyWith({
    String? time,
    String? title,
    String? category,
    String? imageUrl,
    String? transit,
    bool keepTransit = true,
  }) {
    return _MultiStopItem(
      time: time ?? this.time,
      title: title ?? this.title,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      transit: keepTransit ? (transit ?? this.transit) : transit,
    );
  }
}

class _DayItineraryData {
  final String heading;
  final String subheading;
  final String city;
  final List<_MultiStopItem> stops;

  const _DayItineraryData({
    required this.heading,
    required this.subheading,
    required this.city,
    required this.stops,
  });

  _DayItineraryData copyWith({
    String? heading,
    String? subheading,
    String? city,
    List<_MultiStopItem>? stops,
  }) {
    return _DayItineraryData(
      heading: heading ?? this.heading,
      subheading: subheading ?? this.subheading,
      city: city ?? this.city,
      stops: stops ?? this.stops,
    );
  }
}

class _AltStopOption {
  final String title;
  final String category;
  final String imageUrl;

  const _AltStopOption({
    required this.title,
    required this.category,
    required this.imageUrl,
  });
}

const String _imgBorobudur =
    'https://lh3.googleusercontent.com/aida/ALJJyrCwVA9ZQtCGYAE2vnSeSer1Kno1BcUmAUGUx0R06zrf2d1TfWr4ukOEEj2S43MVUBEKWkvt1Dxi5gRFRoJYYQ0SrWZWeDYCRgo6_4QB9VzaT3XFeYI0CQ9ywu2nPQ4EFHDDqVEEESvNZypI_lYSMDjZosPnQVe91DbAKRGGETbtH7J5Cbi_jHVLa7PdlT0pezGuw3K9xYVM_bhgFE1kCe7JfXTbmzvKIvv2HFpk9yEwVf78VA';

const String _imgTemple =
    'https://lh3.googleusercontent.com/aida/ALJJyrA5NYuUBpNT4uBD5KWacdcYdJqICFjQ3fVWgWDPpEy_CvCWgwiHjeAJW5JFCTgnNJmNLLBm3cSZ21zr6WPFUn9Eyroy1IQ-Ml1uhkCfv2JjAMVtstcbEmS3ljsOm2QoTrRTFuSUYihF9fsciumSewNgw2hzBFo3E65G6BQ1sYAblypLQBIdvIwXGUJ0UZnAtLa2v2J4kmZnvZW7lrYZ75C_AJ3zcmM6UF_sz4nVoUpkD-3jSA';

const String _imgMalioboro =
    'https://lh3.googleusercontent.com/aida/ALJJyrBq7xaglrdGalyZusfFRYHZeN-PiVbqnDYPN-tEQZk-F48V9DXHYNWBoesM07Rd9u4nE2rreqnIvTQp1oHeFoEEBCoeOEV4i5rbN-LfwLmfuUc-06fzUVbTnO5DkiwqXC2WhvotfErefTCUCX7H6pYZVFWnQu3HNcHlFVRT0nTpQkybhEslV_RaQSzmcnJ2bNUs1-UjX8T-9xVYkjz3uGGcbx225oAaPH0OzGuWnl2AXKAKHw';

const String _imgRiceNature =
    'https://lh3.googleusercontent.com/aida/ALJJyrA92VMaGbssins4WDa9_H4S_zZthp-H1GF2egMUSxD9B0qowCIvmqli5DXpJJpHvzpPMyYdkf-4x1L-_Bn_cbl_R4087KI68voN_dOHQhpVYjuHWh-o4AvFylp_7IcDjoV5LaAcCh3yRAuoKptVE4Y3e9baKVZtRJVBSxaqFwZHNXocz9a-ar5L2KmnLwWXNKsAdOaXxFadyBOhvaaCLzHkhn5zXFpBjfRRbZqriz2ExKMarQ';

const String _imgBeachUbud =
    'https://lh3.googleusercontent.com/aida/ALJJyrDxEWuLBz0G2bZJER8kf0gX7fzrOJgL_9OChrZsDhAVG8dO4kV6XlDRGQe1UfrstsN8wFfLfe1SpzTFiYGXyfES1zHLZOEzwPGz_Sr2pWtH8jtKyCDoDzcuBgypYlYr6A0ep-h2o8QydOuD5sO_HljoB4B7SqHitbMILuroqi9kYs9ozaCAf6KD1akFoTLVmGeQ2raKE6rcjRSLb0EnYOpNKj0yDCIw9XxmKutTotT9b3yn';

const List<_TravelModeSpec> _travelModes = [
  _TravelModeSpec(
    id: 'auto',
    label: 'Auto',
    buttonIcon: Icons.auto_awesome_rounded,
    originIcon: Icons.auto_awesome_rounded,
    hint: 'Smart mix · Train + Flight',
    legIcon: Icons.flight_rounded,
    legDuration: '1h 15m',
    saved: '2h 40m saved',
    day3Heading: 'Fly to Bali & Ubud Arrival',
    day3Sub: '2 stops · 1h 55m total transit',
    day3StopVerb: 'Flight',
    day3StopCat: 'Flight · 1h 15m',
    day3Transit: '40 min drive · 34.0 km to Ubud',
    day6StopVerb: 'Return Flight',
    day6StopCat: 'Return Flight',
  ),
  _TravelModeSpec(
    id: 'plane',
    label: 'Plane',
    buttonIcon: Icons.flight_rounded,
    originIcon: Icons.flight_takeoff_rounded,
    hint: 'Fastest air hops · 2 flights',
    legIcon: Icons.flight_rounded,
    legDuration: '1h 15m',
    saved: '3h 15m saved',
    day3Heading: 'Fly to Bali & Ubud Arrival',
    day3Sub: '2 stops · 1h 55m total transit',
    day3StopVerb: 'Flight',
    day3StopCat: 'Flight · 1h 15m',
    day3Transit: '40 min drive · 34.0 km to Ubud',
    day6StopVerb: 'Return Flight',
    day6StopCat: 'Return Flight',
  ),
  _TravelModeSpec(
    id: 'car',
    label: 'Car',
    buttonIcon: Icons.directions_car_rounded,
    originIcon: Icons.directions_car_rounded,
    hint: 'Java–Bali road trip + ferry',
    legIcon: Icons.directions_car_rounded,
    legDuration: '11h 45m',
    saved: '1h 20m saved',
    day3Heading: 'Road Trip & Bali Strait Ferry',
    day3Sub: '2 stops · Scenic coastal drive',
    day3StopVerb: 'Drive & Ferry',
    day3StopCat: 'Toll Road + Ferry · 11h 45m',
    day3Transit: '1h 15m drive · Gilimanuk to Ubud',
    day6StopVerb: 'Return Drive',
    day6StopCat: 'Highway + Ferry',
  ),
  _TravelModeSpec(
    id: 'train',
    label: 'Train',
    buttonIcon: Icons.train_rounded,
    originIcon: Icons.train_rounded,
    hint: 'Scenic rail + Ketapang ferry',
    legIcon: Icons.train_rounded,
    legDuration: '7h 20m',
    saved: '1h 50m saved',
    day3Heading: 'Scenic Rail & Ferry to Bali',
    day3Sub: '2 stops · Argo & ferry transfer',
    day3StopVerb: 'Rail & Ferry',
    day3StopCat: 'Executive Train + Ferry · 7h 20m',
    day3Transit: '55 min transfer to Ubud',
    day6StopVerb: 'Return Rail',
    day6StopCat: 'Ferry + Night Train',
  ),
];

const List<String> _dayTabLabels = [
  'Day 1 · Oct 18',
  'Day 2 · Oct 19',
  'Day 3 · Oct 20',
  'Day 4 · Oct 21',
  'Day 5 · Oct 22',
  'Day 6 · Oct 23',
];

const Map<String, List<_AltStopOption>> _alternativesByCity = {
  'Yogyakarta': [
    _AltStopOption(
      title: 'Ullen Sentalu Museum',
      category: 'Culture · 1h 30m',
      imageUrl: _imgBorobudur,
    ),
    _AltStopOption(
      title: 'Pantai Parangtritis',
      category: 'Beach · 2h',
      imageUrl: _imgBeachUbud,
    ),
    _AltStopOption(
      title: 'Alun-Alun Kidul Night Walk',
      category: 'Food & Local · 1h 30m',
      imageUrl: _imgMalioboro,
    ),
  ],
  'Ubud, Bali': [
    _AltStopOption(
      title: 'Tegenungan Waterfall',
      category: 'Nature · 1h 30m',
      imageUrl: _imgRiceNature,
    ),
    _AltStopOption(
      title: 'Saraswati Lotus Temple',
      category: 'Culture · 1h',
      imageUrl: _imgTemple,
    ),
    _AltStopOption(
      title: 'Ubud Art Market',
      category: 'Shopping · 1h 30m',
      imageUrl: _imgBeachUbud,
    ),
  ],
};

class _MultiStopSmartRouteScreenState extends State<MultiStopSmartRouteScreen> {
  late String _city1;
  late String _rawCity2;
  late String _city2Label;
  late String _originShort;
  late Map<int, _DayItineraryData> _itinerary;

  int _activeDay = 1;
  int _selectedPinIdx = 0;
  bool _isMapExpanded = false;
  late String _activeTravelModeId;
  late bool _isFlexDates;
  bool _isOptimizing = false;
  bool _optimizedToggle = false;

  @override
  void initState() {
    super.initState();
    _city1 = widget.destinations.isNotEmpty
        ? widget.destinations.first.split(',').first.trim()
        : 'Yogyakarta';
    if (_city1.isEmpty) _city1 = 'Yogyakarta';

    _rawCity2 = widget.destinations.length > 1
        ? widget.destinations[1].split(',').first.trim()
        : 'Bali';
    if (_rawCity2.isEmpty) _rawCity2 = 'Bali';
    _city2Label = _rawCity2.toLowerCase() == 'bali' ? 'Ubud, Bali' : _rawCity2;

    final orig = widget.originShortName.trim();
    _originShort = orig.isNotEmpty
        ? orig
        : (widget.originFullLabel.split(',').first.trim().isNotEmpty
            ? widget.originFullLabel.split(',').first.trim()
            : 'Jakarta');

    _activeTravelModeId = _findMode(widget.initialTravelBy.toLowerCase()).id;
    _isFlexDates = widget.isFlexible;
    _itinerary = _buildInitialItinerary();
  }

  _TravelModeSpec _findMode(String id) {
    for (final m in _travelModes) {
      if (m.id == id) return m;
    }
    return _travelModes.first;
  }

  Map<int, _DayItineraryData> _buildInitialItinerary() {
    return {
      1: _DayItineraryData(
        heading: '$_city1 Heritage & Dawn',
        subheading: '3 stops · 42 min total transit',
        city: _city1,
        stops: const [
          _MultiStopItem(
            time: '06:00',
            title: 'Borobudur Sunrise Viewpoint',
            category: 'Landmark · 2h',
            imageUrl: _imgBorobudur,
            transit: '28 min drive · 16.4 km',
          ),
          _MultiStopItem(
            time: '10:30',
            title: 'Taman Sari Water Castle',
            category: 'Culture · 1h 30m',
            imageUrl: _imgTemple,
            transit: '14 min drive · 3.8 km',
          ),
          _MultiStopItem(
            time: '14:00',
            title: 'Malioboro Artisan Walk',
            category: 'Food & Craft · 2h',
            imageUrl: _imgMalioboro,
          ),
        ],
      ),
      2: _DayItineraryData(
        heading: 'Prambanan & Merapi Foothills',
        subheading: '2 stops · 35 min total transit',
        city: _city1,
        stops: const [
          _MultiStopItem(
            time: '08:30',
            title: 'Prambanan Temple Complex',
            category: 'Landmark · 2h 30m',
            imageUrl: _imgBorobudur,
            transit: '35 min drive · 18.2 km',
          ),
          _MultiStopItem(
            time: '13:30',
            title: 'Kopi Klothok Kaliurang',
            category: 'Culinary · 1h 30m',
            imageUrl: _imgRiceNature,
          ),
        ],
      ),
      3: _DayItineraryData(
        heading: 'Fly to Bali & Ubud Arrival',
        subheading: '2 stops · 1h 55m total transit',
        city: _city2Label,
        stops: [
          _MultiStopItem(
            time: '09:30',
            title: '$_city1 → $_rawCity2 Flight',
            category: 'Flight · 1h 15m',
            imageUrl: _imgBorobudur,
            transit: '40 min drive · 34.0 km to Ubud',
          ),
          const _MultiStopItem(
            time: '14:00',
            title: 'Campuhan Ridge Sunset Walk',
            category: 'Nature · 2h',
            imageUrl: _imgRiceNature,
          ),
        ],
      ),
      4: _DayItineraryData(
        heading: 'Tegallalang & Sacred Springs',
        subheading: '3 stops · 48 min total transit',
        city: _city2Label,
        stops: const [
          _MultiStopItem(
            time: '07:30',
            title: 'Tegallalang Rice Terraces',
            category: 'Scenic · 2h',
            imageUrl: _imgRiceNature,
            transit: '22 min drive · 11.4 km',
          ),
          _MultiStopItem(
            time: '11:00',
            title: 'Tirta Empul Water Temple',
            category: 'Culture · 1h 30m',
            imageUrl: _imgTemple,
            transit: '26 min drive · 14.8 km',
          ),
          _MultiStopItem(
            time: '18:00',
            title: 'Ubud Palace & Night Market',
            category: 'Food & Craft · 2h',
            imageUrl: _imgBeachUbud,
          ),
        ],
      ),
      5: _DayItineraryData(
        heading: 'Waterfalls & Uluwatu Cliffside',
        subheading: '2 stops · 1h 10m total transit',
        city: _city2Label,
        stops: const [
          _MultiStopItem(
            time: '09:00',
            title: 'Tegenungan Waterfall',
            category: 'Nature · 1h 30m',
            imageUrl: _imgRiceNature,
            transit: '55 min drive · 38.6 km',
          ),
          _MultiStopItem(
            time: '17:00',
            title: 'Uluwatu Kecak Fire Dance',
            category: 'Culture · 2h',
            imageUrl: _imgBeachUbud,
          ),
        ],
      ),
      6: _DayItineraryData(
        heading: 'Seminyak Morning & Return to $_originShort',
        subheading: '2 stops · 35 min total transit',
        city: _city2Label,
        stops: [
          const _MultiStopItem(
            time: '09:00',
            title: 'Seminyak Beachfront Brunch',
            category: 'Culinary · 1h 30m',
            imageUrl: _imgBeachUbud,
            transit: '35 min drive · 12.4 km',
          ),
          _MultiStopItem(
            time: '14:30',
            title: '$_rawCity2 → $_originShort Return Flight',
            category: 'Return Flight',
            imageUrl: _imgMalioboro,
          ),
        ],
      ),
    };
  }

  String _mapLegLabel(int day) {
    switch (day) {
      case 1:
        return '$_city1 · 20.2 km';
      case 2:
        return '$_city1 · 18.2 km';
      case 3:
        return '$_city1 → $_rawCity2 · 34.0 km';
      case 4:
        return '$_city2Label · 26.2 km';
      case 5:
        return '$_rawCity2 · 38.6 km';
      case 6:
        return '$_rawCity2 → $_originShort · 12.4 km';
      default:
        return _city1;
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

  void _applyTravelMode(String modeId) {
    final cfg = _findMode(modeId);
    setState(() {
      _activeTravelModeId = cfg.id;
      _optimizedToggle = false;
      final d3 = _itinerary[3]!;
      final d6 = _itinerary[6]!;
      _itinerary[3] = d3.copyWith(
        heading: cfg.day3Heading,
        subheading: cfg.day3Sub,
        stops: [
          d3.stops[0].copyWith(
            title: '$_city1 → $_rawCity2 ${cfg.day3StopVerb}',
            category: cfg.day3StopCat,
            transit: cfg.day3Transit,
          ),
          d3.stops[1],
        ],
      );
      _itinerary[6] = d6.copyWith(
        stops: [
          d6.stops[0],
          d6.stops[1].copyWith(
            title: '$_rawCity2 → $_originShort ${cfg.day6StopVerb}',
            category: cfg.day6StopCat,
          ),
        ],
      );
    });
  }

  void _handleReoptimize() {
    if (_isOptimizing) return;
    setState(() => _isOptimizing = true);
    Future<void>.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      setState(() {
        _optimizedToggle = !_optimizedToggle;
        final current = _itinerary[_activeDay]!;
        if (current.stops.length >= 2) {
          final first = current.stops[0];
          final second = current.stops[1];
          final updated = List<_MultiStopItem>.from(current.stops);
          updated[0] = second.copyWith(
            time: first.time,
            transit: first.transit,
            keepTransit: false,
          );
          updated[1] = first.copyWith(
            time: second.time,
            transit: second.transit,
            keepTransit: false,
          );
          _itinerary[_activeDay] = current.copyWith(stops: updated);
        }
        _isOptimizing = false;
      });
      _showToast('Re-routed Day $_activeDay to minimize backtrack.');
    });
  }

  void _openSwapSheet(int stopIdx) {
    final dayData = _itinerary[_activeDay]!;
    final currentStop = dayData.stops[stopIdx];
    final alts = _alternativesByCity[dayData.city] ??
        _alternativesByCity[_activeDay <= 2 ? 'Yogyakarta' : 'Ubud, Bali']!;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: FuntaColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: FuntaColors.outlineVariant,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Swap Stop',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Replacing ${currentStop.title} (${currentStop.time})',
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
                    IconButton(
                      onPressed: () => Navigator.of(sheetCtx).pop(),
                      icon: const Icon(Icons.close_rounded, size: 20),
                      color: FuntaColors.onSurface,
                      style: IconButton.styleFrom(
                        backgroundColor: FuntaColors.surfaceContainerLow,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                for (int i = 0; i < alts.length; i++) ...[
                  if (i > 0) const SizedBox(height: 10),
                  _buildAltOptionTile(sheetCtx, stopIdx, alts[i]),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAltOptionTile(
    BuildContext sheetCtx,
    int stopIdx,
    _AltStopOption alt,
  ) {
    return Material(
      color: FuntaColors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () {
          setState(() {
            final current = _itinerary[_activeDay]!;
            final updated = List<_MultiStopItem>.from(current.stops);
            updated[stopIdx] = updated[stopIdx].copyWith(
              title: alt.title,
              category: alt.category,
              imageUrl: alt.imageUrl,
            );
            _itinerary[_activeDay] = current.copyWith(stops: updated);
          });
          Navigator.of(sheetCtx).pop();
          _showToast('Swapped stop to "${alt.title}".');
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: FuntaColors.outlineVariant.withValues(alpha: 0.4),
            ),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  alt.imageUrl,
                  width: 48,
                  height: 48,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 48,
                    height: 48,
                    color: FuntaColors.surfaceContainer,
                    child: const Icon(
                      Icons.place_outlined,
                      color: FuntaColors.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alt.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.onSurface,
                      ),
                    ),
                    Text(
                      alt.category,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: FuntaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.swap_horiz_rounded,
                size: 20,
                color: FuntaColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String get _tripTitle {
    final trimmed = widget.tripName.trim();
    return trimmed.isEmpty ? '$_city1 → $_rawCity2 Escape' : trimmed;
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
    final modeCfg = _findMode(_activeTravelModeId);
    final dayData = _itinerary[_activeDay]!;
    final stops = dayData.stops;
    final safePinIdx = _selectedPinIdx >= stops.length ? 0 : _selectedPinIdx;
    final savedLabel = _optimizedToggle ? '3h 05m saved' : modeCfg.saved;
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
                    _buildSummaryCard(modeCfg, savedLabel),
                    const SizedBox(height: 20),
                    _buildDaySelectorTabs(),
                    const SizedBox(height: 16),
                    _buildDayHeader(dayData),
                    const SizedBox(height: 14),
                    _buildInteractiveMapCard(stops, safePinIdx),
                    const SizedBox(height: 16),
                    _buildTimeline(stops),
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
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Column(
                children: [
                  const Text(
                    'Smart Route',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: FuntaColors.onSurface,
                    ),
                  ),
                  Text(
                    _tripTitle,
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
          ),
          Material(
            color: FuntaColors.primaryFixed,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              onTap: _handleReoptimize,
              borderRadius: BorderRadius.circular(999),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.auto_awesome_rounded,
                      size: 15,
                      color: FuntaColors.onPrimaryFixedVariant,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _isOptimizing ? 'Optimizing...' : 'Re-route',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: FuntaColors.onPrimaryFixedVariant,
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

  Widget _buildSummaryCard(_TravelModeSpec modeCfg, String savedLabel) {
    final durationLabel = _isFlexDates ? '6 days · ±3d' : '6 days';
    final datesLabel =
        '${_isFlexDates ? 'Oct 19 – 24' : 'Oct 18 – 23'} · ${widget.companion}';

    return Container(
      padding: const EdgeInsets.all(16),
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
              Expanded(
                child: Row(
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
                      child: Text(
                        durationLabel,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: FuntaColors.onPrimaryFixedVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        datesLabel,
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
              ),
              const SizedBox(width: 8),
              Text(
                savedLabel,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: FuntaColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              GestureDetector(
                onTap: () => setState(() => _isFlexDates = !_isFlexDates),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: _isFlexDates
                        ? FuntaColors.tertiaryFixed
                        : FuntaColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: _isFlexDates
                          ? FuntaColors.tertiaryFixedDim
                          : FuntaColors.outlineVariant.withValues(alpha: 0.4),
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
                        _isFlexDates ? '±3d Flex: On' : '±3d Flex: Off',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              _isFlexDates ? FontWeight.w700 : FontWeight.w600,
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
                  'Shifted +1d for lower fares & lighter crowds',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: FuntaColors.primary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: FuntaColors.surfaceContainerLowest.withValues(alpha: 0.8),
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
                        modeCfg.originIcon,
                        size: 16,
                        color: FuntaColors.primary,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Starting from',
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
                modeCfg.hint,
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
              for (int i = 0; i < _travelModes.length; i++) ...[
                Expanded(child: _buildTravelModeChip(_travelModes[i])),
                if (i < _travelModes.length - 1) const SizedBox(width: 6),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: FuntaColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: FuntaColors.outlineVariant.withValues(alpha: 0.4),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Days 1–2',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: FuntaColors.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        _city1,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: FuntaColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        modeCfg.legIcon,
                        size: 15,
                        color: FuntaColors.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        modeCfg.legDuration,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: FuntaColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'Days 3–6',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: FuntaColors.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        _city2Label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTravelModeChip(_TravelModeSpec spec) {
    final isActive = spec.id == _activeTravelModeId;
    return GestureDetector(
      onTap: () => _applyTravelMode(spec.id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: isActive
              ? FuntaColors.primary
              : FuntaColors.surfaceContainerLowest,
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
              spec.buttonIcon,
              size: 14,
              color: isActive
                  ? FuntaColors.onPrimary
                  : FuntaColors.onSurfaceVariant,
            ),
            const SizedBox(width: 3),
            Flexible(
              child: Text(
                spec.label,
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

  Widget _buildDaySelectorTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (int i = 0; i < _dayTabLabels.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            _buildDayTab(i + 1, _dayTabLabels[i]),
          ],
        ],
      ),
    );
  }

  Widget _buildDayTab(int day, String label) {
    final isActive = _activeDay == day;
    return GestureDetector(
      onTap: () => setState(() {
        _activeDay = day;
        _selectedPinIdx = 0;
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? FuntaColors.primary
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
                ? FuntaColors.onPrimary
                : FuntaColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Widget _buildDayHeader(_DayItineraryData data) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data.heading,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: FuntaColors.onSurface,
                ),
              ),
              Text(
                data.subheading,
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
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: FuntaColors.tertiaryFixed,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            data.city,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: FuntaColors.onTertiaryFixed,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInteractiveMapCard(
    List<_MultiStopItem> stops,
    int safePinIdx,
  ) {
    final mapHeight = _isMapExpanded ? 320.0 : 192.0;
    final activeStop = stops[safePinIdx];
    final pinCoords = stops.length >= 3
        ? const [Offset(0.18, 0.58), Offset(0.52, 0.42), Offset(0.82, 0.36)]
        : const [Offset(0.24, 0.56), Offset(0.76, 0.38)];

    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      height: mapHeight,
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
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
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;
          return Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _MultiStopMapPainter(
                    hasThreeStops: stops.length >= 3,
                  ),
                ),
              ),
              Positioned(
                top: 12,
                left: 12,
                right: 12,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: FuntaColors.surfaceContainerLowest
                              .withValues(alpha: 0.95),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: FuntaColors.outlineVariant
                                .withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.route_rounded,
                              size: 14,
                              color: FuntaColors.primary,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                _mapLegLabel(_activeDay),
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
                    const SizedBox(width: 8),
                    Material(
                      color: FuntaColors.surfaceContainerLowest
                          .withValues(alpha: 0.95),
                      shape: CircleBorder(
                        side: BorderSide(
                          color:
                              FuntaColors.outlineVariant.withValues(alpha: 0.4),
                        ),
                      ),
                      child: InkWell(
                        onTap: () =>
                            setState(() => _isMapExpanded = !_isMapExpanded),
                        customBorder: const CircleBorder(),
                        child: SizedBox(
                          width: 32,
                          height: 32,
                          child: Icon(
                            _isMapExpanded
                                ? Icons.close_fullscreen_rounded
                                : Icons.open_in_full_rounded,
                            size: 17,
                            color: FuntaColors.onSurface,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              for (int i = 0; i < stops.length; i++)
                Positioned(
                  left: (pinCoords[i < pinCoords.length ? i : pinCoords.length - 1].dx * w) - 14,
                  top: (pinCoords[i < pinCoords.length ? i : pinCoords.length - 1].dy * h) - 14,
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedPinIdx = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: i == safePinIdx
                            ? FuntaColors.primary
                            : FuntaColors.surfaceContainerLowest,
                        shape: BoxShape.circle,
                        border: i == safePinIdx
                            ? Border.all(
                                color: FuntaColors.primary
                                    .withValues(alpha: 0.25),
                                width: 4,
                              )
                            : Border.all(
                                color: FuntaColors.primary,
                                width: 2,
                              ),
                      ),
                      child: Text(
                        '${i + 1}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: i == safePinIdx
                              ? FuntaColors.onPrimary
                              : FuntaColors.primary,
                        ),
                      ),
                    ),
                  ),
                ),
              Positioned(
                bottom: 10,
                left: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: FuntaColors.surfaceContainerLowest
                        .withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: FuntaColors.outlineVariant.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: FuntaColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${safePinIdx + 1}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: FuntaColors.onPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          activeStop.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: FuntaColors.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        activeStop.time,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: FuntaColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTimeline(List<_MultiStopItem> stops) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < stops.length; i++) ...[
          _buildStopCard(stops[i], i),
          if (stops[i].transit != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 6, 0, 6),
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
                  const Icon(
                    Icons.directions_car_rounded,
                    size: 15,
                    color: FuntaColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      stops[i].transit!,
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
            )
          else if (i < stops.length - 1)
            const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildStopCard(_MultiStopItem stop, int idx) {
    return Container(
      padding: const EdgeInsets.all(12),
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
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              stop.imageUrl,
              width: 64,
              height: 64,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 64,
                height: 64,
                color: FuntaColors.surfaceContainerLow,
                child: const Icon(
                  Icons.landscape_outlined,
                  color: FuntaColors.primary,
                ),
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
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: FuntaColors.primaryFixed,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        stop.time,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: FuntaColors.onPrimaryFixedVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        stop.category,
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
                const SizedBox(height: 4),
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
              ],
            ),
          ),
          IconButton(
            onPressed: () => _openSwapSheet(idx),
            icon: const Icon(Icons.swap_vert_rounded, size: 18),
            color: FuntaColors.onSurfaceVariant,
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
            shape: CircleBorder(
              side: BorderSide(
                color: FuntaColors.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
            child: InkWell(
              onTap: () =>
                  _showToast('Full interactive route map is coming soon.'),
              customBorder: const CircleBorder(),
              child: const SizedBox(
                width: 48,
                height: 48,
                child: Icon(
                  Icons.map_outlined,
                  size: 22,
                  color: FuntaColors.onSurface,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Material(
              color: FuntaColors.primary,
              borderRadius: BorderRadius.circular(999),
              elevation: 6,
              shadowColor: const Color(0x28202033),
              child: InkWell(
                onTap: () => _showToast(
                  'Saved "$_tripTitle". Active trip view is coming soon.',
                ),
                borderRadius: BorderRadius.circular(999),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.check_circle_outline_rounded,
                        size: 20,
                        color: FuntaColors.onPrimary,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Save & Start Trip',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.onPrimary,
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

class _MultiStopMapPainter extends CustomPainter {
  final bool hasThreeStops;

  const _MultiStopMapPainter({required this.hasThreeStops});

  void _drawDashedPath(
    Canvas canvas,
    Path path,
    Paint paint,
    double dashLength,
    double gapLength,
  ) {
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = (distance + dashLength).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashLength + gapLength;
      }
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 360.0, size.height / 220.0);

    // Repeating grid (36x36)
    final gridPaint = Paint()
      ..color = const Color(0xFFE2E0FA)
      ..strokeWidth = 1;
    for (double x = 0; x <= 360; x += 36) {
      canvas.drawLine(Offset(x, 0), Offset(x, 220), gridPaint);
    }
    for (double y = 0; y <= 220; y += 36) {
      canvas.drawLine(Offset(0, y), Offset(360, y), gridPaint);
    }

    // Coastline hint
    final coastPath = Path()
      ..moveTo(-10, 175)
      ..quadraticBezierTo(90, 145, 185, 170)
      ..quadraticBezierTo(280, 195, 370, 155)
      ..lineTo(370, 225)
      ..lineTo(-10, 225)
      ..close();
    canvas.drawPath(
      coastPath,
      Paint()..color = const Color(0xFFE8E5FF).withValues(alpha: 0.65),
    );

    // White road lines
    final roadPaint1 = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke;
    canvas.drawPath(
      Path()
        ..moveTo(40, 0)
        ..quadraticBezierTo(65, 90, 30, 220),
      roadPaint1,
    );

    final roadPaint2 = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;
    canvas.drawPath(
      Path()
        ..moveTo(0, 105)
        ..quadraticBezierTo(170, 80, 360, 120),
      roadPaint2,
    );

    // Dashed route curve
    final routePath = Path();
    if (hasThreeStops) {
      routePath
        ..moveTo(65, 128)
        ..quadraticBezierTo(145, 55, 188, 92)
        ..quadraticBezierTo(231, 129, 295, 79);
    } else {
      routePath
        ..moveTo(86, 123)
        ..quadraticBezierTo(180, 62, 274, 84);
    }

    final routePaint = Paint()
      ..color = const Color(0xFF483EE5)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    _drawDashedPath(canvas, routePath, routePaint, 6, 5);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MultiStopMapPainter oldDelegate) {
    return oldDelegate.hasThreeStops != hasThreeStops;
  }
}
