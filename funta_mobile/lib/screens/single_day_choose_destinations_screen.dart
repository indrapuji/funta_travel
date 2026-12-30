import 'dart:math' as math;
import 'dart:ui' show FontFeature, ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../data/destinations_data.dart';
import '../repositories/destination_repository.dart';
import '../services/smart_loop_service.dart';
import '../theme/funta_theme.dart';
import 'single_day_create_trip_screen.dart';
import '../widgets/funta_smart_image.dart';
import 'single_day_optimize_route_screen.dart';

const Color _kInverseSurface = Color(0xFF2F2F42);
const Color _kInverseOnSurface = Color(0xFFF2EFFF);
const Color _kTertiary = Color(0xFF7E5200);

class SingleDayDestinationItem {
  final String id;
  final String name;
  final String address;
  final double rating;
  final int durationMin;
  final String hours;
  final String fee;
  final String cat;
  final String area;
  final String img;
  final String desc;

  const SingleDayDestinationItem({
    required this.id,
    required this.name,
    required this.address,
    required this.rating,
    required this.durationMin,
    required this.hours,
    required this.fee,
    required this.cat,
    required this.area,
    required this.img,
    required this.desc,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'address': address,
        'rating': rating,
        'duration_min': durationMin,
        'hours': hours,
        'fee': fee,
        'cat': cat,
        'area': area,
        'img': img,
        'desc': desc,
      };

  factory SingleDayDestinationItem.fromJson(Map<String, dynamic> json) {
    return SingleDayDestinationItem(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      address: (json['address'] as String?) ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 4.5,
      durationMin: (json['duration_min'] as num?)?.toInt() ?? 90,
      hours: (json['hours'] as String?) ?? '08:00 - 17:00',
      fee: (json['fee'] as String?) ?? 'Free',
      cat: (json['cat'] as String?) ?? 'Culture',
      area: (json['area'] as String?) ?? '',
      img: (json['img'] as String?) ?? '',
      desc: (json['desc'] as String?) ?? '',
    );
  }
}

class _CategoryChipData {
  final String cat;
  final String label;

  const _CategoryChipData({
    required this.cat,
    required this.label,
  });
}

const List<SingleDayDestinationItem> kSingleDayJakartaCatalog = [
  SingleDayDestinationItem(
    id: 'monas',
    name: 'Monas (National Monument)',
    address: 'Gambir, Central Jakarta',
    rating: 4.8,
    durationMin: 90,
    hours: '08:00–16:00',
    fee: 'Rp 20.000',
    cat: 'Culture',
    area: 'Central Jakarta',
    img: 'assets/images/dest_monas_jakarta_1797582601392.jpg',
    desc:
        'Iconic 132m obelisk symbolizing Indonesian independence, with a history museum and panoramic observation deck.',
  ),
  SingleDayDestinationItem(
    id: 'istiqlal',
    name: 'Istiqlal Mosque',
    address: 'Jl. Taman Wijaya Kusuma',
    rating: 4.9,
    durationMin: 60,
    hours: '04:00–22:00',
    fee: 'Free',
    cat: 'Culture',
    area: 'Central Jakarta',
    img: 'assets/images/dest_istiqlal_jakarta_1797642274470.jpg',
    desc:
        'The largest mosque in Southeast Asia, renowned for its modernist dome, grand marble prayer hall, and guided visitor tours.',
  ),
  SingleDayDestinationItem(
    id: 'cathedral',
    name: 'Jakarta Cathedral',
    address: 'Jl. Katedral No. 7B, Pasar Baru',
    rating: 4.8,
    durationMin: 45,
    hours: '06:00–18:00',
    fee: 'Free',
    cat: 'Culture',
    area: 'Central Jakarta',
    img: 'assets/images/dest_gereja_katedral_jakarta.jpg',
    desc:
        'Neo-Gothic 1901 landmark directly across from Istiqlal Mosque, featuring twin spires, stained glass, and a heritage museum.',
  ),
  SingleDayDestinationItem(
    id: 'grand-indo',
    name: 'Grand Indonesia',
    address: 'Jl. M.H. Thamrin No. 1',
    rating: 4.7,
    durationMin: 120,
    hours: '10:00–22:00',
    fee: 'Free Entry',
    cat: 'Shopping',
    area: 'Central Jakarta',
    img: 'assets/images/dest_shopping_jakarta_1797695996807.jpg',
    desc:
        'Premier lifestyle mall at Bundaran HI with Indonesian dining, Alun-Alun craft market, and air-conditioned skybridge.',
  ),
  SingleDayDestinationItem(
    id: 'kota-tua',
    name: 'Kota Tua (Old Town)',
    address: 'Pinangsia, West Jakarta',
    rating: 4.7,
    durationMin: 120,
    hours: '08:00–21:00',
    fee: 'Rp 10.000',
    cat: 'Culture',
    area: 'North & West',
    img: 'assets/images/dest_kota_tua_jakarta_1797582604860.jpg',
    desc:
        'Historic Dutch colonial square around Fatahillah Museum, classic cafés, street performers, and vintage bicycle rentals.',
  ),
  SingleDayDestinationItem(
    id: 'glodok',
    name: 'Glodok Chinatown',
    address: 'Pancoran, West Jakarta',
    rating: 4.6,
    durationMin: 90,
    hours: '09:00–21:00',
    fee: 'Free Entry',
    cat: 'Food',
    area: 'North & West',
    img: 'assets/images/dest_kuliner_blok_m_jakarta.jpg',
    desc:
        'Jakarta’s vibrant historic Chinatown famous for Petak Sembilan street food, traditional herbal shops, and temples.',
  ),
  SingleDayDestinationItem(
    id: 'museum-macan',
    name: 'Museum MACAN',
    address: 'Kebon Jeruk, West Jakarta',
    rating: 4.7,
    durationMin: 90,
    hours: '10:00–18:00',
    fee: 'Rp 70.000',
    cat: 'Culture',
    area: 'North & West',
    img: 'assets/images/dest_museum_macan_jakarta.jpg',
    desc:
        'Indonesia’s leading modern and contemporary art museum with rotating international exhibitions and infinity installations.',
  ),
  SingleDayDestinationItem(
    id: 'ancol',
    name: 'Ancol Dreamland',
    address: 'Pademangan, North Jakarta',
    rating: 4.6,
    durationMin: 150,
    hours: '06:00–22:00',
    fee: 'Rp 25.000',
    cat: 'Family',
    area: 'North & West',
    img: 'assets/images/dest_ancol_jakarta_1797642274818.jpg',
    desc:
        'Breezy waterfront recreation park with seaside boardwalks, sunset beaches, and ferry access to Thousand Islands.',
  ),
  SingleDayDestinationItem(
    id: 'taman-mini',
    name: 'Taman Mini Indonesia',
    address: 'Cipayung, East Jakarta',
    rating: 4.7,
    durationMin: 150,
    hours: '06:00–18:00',
    fee: 'Rp 35.000',
    cat: 'Family',
    area: 'South & East',
    img: 'assets/images/dest_tmii_jakarta_1797642276687.jpg',
    desc:
        'Expansive cultural park showcasing traditional architecture, regional pavilions, and heritage from across Indonesia.',
  ),
  SingleDayDestinationItem(
    id: 'ragunan',
    name: 'Ragunan Zoo & Park',
    address: 'Pasar Minggu, South Jakarta',
    rating: 4.6,
    durationMin: 120,
    hours: '07:00–16:00',
    fee: 'Rp 4.000',
    cat: 'Family',
    area: 'South & East',
    img: 'assets/images/dest_ragunan_jakarta_1797841266037.jpg',
    desc:
        'Lush 140-hectare tropical botanical and wildlife park home to Komodo dragons, Sumatran tigers, and shady walking paths.',
  ),
  SingleDayDestinationItem(
    id: 'gbk-senayan',
    name: 'Senayan & GBK Park',
    address: 'Jl. Asia Afrika, Senayan',
    rating: 4.7,
    durationMin: 90,
    hours: '06:00–22:00',
    fee: 'Free',
    cat: 'Nature',
    area: 'South & East',
    img: 'assets/images/dest_hutan_kota_plataran_jakarta.jpg',
    desc:
        'Green urban park surrounding Gelora Bung Karno Stadium, ideal for sunset walks, coffee stops, and city skyline views.',
  ),
  SingleDayDestinationItem(
    id: 'pik-cove',
    name: 'PIK Avenue & Cove',
    address: 'Pantai Indah Kapuk, North',
    rating: 4.7,
    durationMin: 90,
    hours: '10:00–22:00',
    fee: 'Free Entry',
    cat: 'Nightlife',
    area: 'South & East',
    img: 'assets/images/dest_cove_batavia_pik_jakarta.jpg',
    desc:
        'Open-air coastal promenade in North Jakarta lined with waterfront cafés, sunset decks, and dessert spots.',
  ),
];

const List<String> _kDefaultSelectedIds = [
  'monas',
  'istiqlal',
  'cathedral',
  'grand-indo',
];

String _fmtDur(int min) {
  final h = min ~/ 60;
  final m = min % 60;
  return m > 0 ? '${h}h ${m}m' : '${h}h 00m';
}

class SingleDayChooseDestinationsScreen extends StatefulWidget {
  final SingleDayTripDraft draft;
  final List<String>? initialSelectedIds;
  final VoidCallback? onBack;

  const SingleDayChooseDestinationsScreen({
    super.key,
    required this.draft,
    this.initialSelectedIds,
    this.onBack,
  });

  @override
  State<SingleDayChooseDestinationsScreen> createState() =>
      _SingleDayChooseDestinationsScreenState();
}

class _SingleDayChooseDestinationsScreenState
    extends State<SingleDayChooseDestinationsScreen> {
  final TextEditingController _searchController = TextEditingController();
  late List<SingleDayDestinationItem> _catalog;
  late List<String> _selectedIds;
  String _activeCat = 'All';
  bool _isLoadingCatalog = false;

  String get _cityShort {
    final first = widget.draft.city.split(',').first.trim();
    return first.isNotEmpty ? first : 'Jakarta';
  }

  bool get _isJakarta => _cityShort.toLowerCase().contains('jakarta');

  @override
  void initState() {
    super.initState();
    _catalog = _isJakarta
        ? List<SingleDayDestinationItem>.from(kSingleDayJakartaCatalog)
        : const [];
    final provided = widget.initialSelectedIds;
    if (provided != null && provided.isNotEmpty) {
      _selectedIds = List<String>.from(provided);
    } else if (_isJakarta) {
      _selectedIds = List<String>.from(_kDefaultSelectedIds);
    } else {
      _selectedIds = [];
    }
    _loadCityCatalog();
  }

  Future<void> _loadCityCatalog() async {
    setState(() => _isLoadingCatalog = true);
    try {
      final resp = await DestinationRepository.instance.fetchDestinations(
        city: _cityShort,
        limit: 50,
      );
      if (!mounted) return;
      final fetched = resp.destinations.map((m) {
        final fee = m.formattedTicketPrice;
        final hours = SmartLoopService.normalizeHoursLabel(m.openHours);
        return SingleDayDestinationItem(
          id: m.id,
          name: m.name,
          address: '${m.district}, ${m.city}',
          rating: m.rating,
          durationMin: m.estimatedVisitMins,
          hours: hours,
          fee: fee,
          cat: m.category,
          area: m.district.isNotEmpty ? m.district : m.city,
          img: m.imageUrl,
          desc: m.description,
        );
      }).toList();

      if (fetched.isNotEmpty) {
        // Only swap Jakarta's curated default catalog if the user didn't pass
        // specific legacy Jakarta IDs (monas/istiqlal/cathedral/grand-indo).
        final hasLegacyIds = _selectedIds.any(
          (id) => kSingleDayJakartaCatalog.any((k) => k.id == id),
        );
        if (!_isJakarta || !hasLegacyIds) {
          setState(() {
            _catalog = fetched;
            if (widget.initialSelectedIds == null ||
                widget.initialSelectedIds!.isEmpty) {
              _selectedIds = fetched.take(4).map((e) => e.id).toList();
            } else {
              final validIds = fetched.map((e) => e.id).toSet();
              _selectedIds =
                  _selectedIds.where((id) => validIds.contains(id)).toList();
              if (_selectedIds.isEmpty) {
                _selectedIds = fetched.take(4).map((e) => e.id).toList();
              }
            }
            _activeCat = 'All';
            _isLoadingCatalog = false;
          });
          return;
        }
      }
      setState(() => _isLoadingCatalog = false);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        if (_catalog.isEmpty && _isJakarta) {
          _catalog =
              List<SingleDayDestinationItem>.from(kSingleDayJakartaCatalog);
          _selectedIds = List<String>.from(_kDefaultSelectedIds);
        }
        _isLoadingCatalog = false;
      });
    }
  }

  List<_CategoryChipData> get _categoryChips {
    return [
      for (final c in funtaDefaultCategories)
        _CategoryChipData(
          cat: c,
          label: c == 'All' ? 'All (${_catalog.length})' : c,
        ),
    ];
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<SingleDayDestinationItem> get _filteredCatalog {
    final q = _searchController.text.trim().toLowerCase();
    return _catalog.where((item) {
      final matchCat = _activeCat == 'All' || item.cat == _activeCat;
      final matchQ = q.isEmpty ||
          item.name.toLowerCase().contains(q) ||
          item.address.toLowerCase().contains(q);
      return matchCat && matchQ;
    }).toList();
  }

  int get _totalVisitMin {
    final set = _selectedIds.toSet();
    int total = 0;
    for (final item in _catalog) {
      if (set.contains(item.id)) total += item.durationMin;
    }
    return total;
  }

  int get _windowMin {
    final startMins =
        widget.draft.departureTime.hour * 60 + widget.draft.departureTime.minute;
    final returnMins =
        widget.draft.returnTime.hour * 60 + widget.draft.returnTime.minute;
    return math.max(180, returnMins - startMins);
  }

  bool _fitsWindow(int totalMin, int selectedCount) {
    final estTotal = totalMin + selectedCount * 15;
    return estTotal <= _windowMin;
  }

  void _toggleSelection(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  void _handleOptimizeRoute() {
    final selectedSet = _selectedIds.toSet();
    final chosenStops = _selectedIds.isNotEmpty
        ? _catalog.where((item) => selectedSet.contains(item.id)).toList()
        : _catalog.take(3).toList();

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SingleDayOptimizeRouteScreen(
          draft: widget.draft,
          selectedStops: chosenStops,
        ),
      ),
    );
  }

  void _openDetailModal(SingleDayDestinationItem item) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: _kInverseSurface.withValues(alpha: 0.6),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Center(
            heightFactor: 1.0,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 448),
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
                clipBehavior: Clip.antiAlias,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: 176,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          FuntaSmartImage(
                            item.img,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _imageFallback(),
                          ),
                          Positioned(
                            top: 12,
                            right: 12,
                            child: Material(
                              color: FuntaColors.surfaceContainerLowest
                                  .withValues(alpha: 0.9),
                              shape: const CircleBorder(),
                              elevation: 2,
                              child: InkWell(
                                onTap: () => Navigator.of(sheetContext).pop(),
                                customBorder: const CircleBorder(),
                                child: const SizedBox(
                                  width: 36,
                                  height: 36,
                                  child: Icon(
                                    Icons.close_rounded,
                                    size: 20,
                                    color: FuntaColors.onSurface,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 12,
                            left: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _kInverseSurface.withValues(alpha: 0.8),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                item.area,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: _kInverseOnSurface,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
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
                                    Text(
                                      item.name,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        height: 1.33,
                                        fontWeight: FontWeight.w700,
                                        color: FuntaColors.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      item.address,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: FuntaColors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: FuntaColors.tertiaryFixed
                                      .withValues(alpha: 0.5),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.star_rounded,
                                      size: 14,
                                      color: FuntaColors.onTertiaryFixed,
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      item.rating.toStringAsFixed(1),
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: FuntaColors.onTertiaryFixed,
                                        fontFeatures: [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            item.desc,
                            style: const TextStyle(
                              fontSize: 13,
                              height: 1.45,
                              fontWeight: FontWeight.w500,
                              color: FuntaColors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: _detailMetricTile(
                                  label: 'Entry Fee',
                                  value: item.fee,
                                  valueColor: FuntaColors.primary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _detailMetricTile(
                                  label: 'Hours',
                                  value: item.hours,
                                  valueColor: FuntaColors.onSurface,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _detailMetricTile(
                                  label: 'Visit',
                                  value: _fmtDur(item.durationMin),
                                  valueColor: FuntaColors.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _detailMetricTile({
    required String label,
    required String value,
    required Color valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: FuntaColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: valueColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredCatalog;
    final selectedCount = _selectedIds.length;
    final totalMin = _totalVisitMin;
    final fits = _fitsWindow(totalMin, selectedCount);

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
                          color:
                              FuntaColors.outlineVariant.withValues(alpha: 0.25),
                        ),
                      ),
                    ),
                    child: SafeArea(
                      bottom: false,
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 448),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(24, 14, 24, 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    SizedBox(
                                      width: 40,
                                      height: 40,
                                      child: IconButton(
                                        padding: EdgeInsets.zero,
                                        onPressed: widget.onBack ??
                                            () => Navigator.of(context)
                                                .maybePop(),
                                        icon: const Icon(
                                          Icons.arrow_back_rounded,
                                          color: FuntaColors.onSurface,
                                          size: 22,
                                        ),
                                        tooltip: 'Back to Create Trip',
                                      ),
                                    ),
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                        ),
                                        child: Column(
                                          children: [
                                            const Text(
                                              'Choose Your Destinations',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                fontSize: 16,
                                                height: 1.375,
                                                fontWeight: FontWeight.w700,
                                                color: FuntaColors.onSurface,
                                              ),
                                            ),
                                            Text(
                                              '${widget.draft.tripName} · 1 Day',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                                color: FuntaColors
                                                    .onSurfaceVariant,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: FuntaColors.primaryFixed,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: const Text(
                                        '2 / 4',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color:
                                              FuntaColors.onPrimaryFixedVariant,
                                          fontFeatures: [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                _buildSearchField(),
                                const SizedBox(height: 12),
                                _buildCategoryChipRow(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Destination List
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 128),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 448),
                      child: filtered.isEmpty
                          ? _buildEmptyState()
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (int i = 0; i < filtered.length; i++) ...[
                                  if (i > 0) const SizedBox(height: 12),
                                  _buildDestinationCard(filtered[i]),
                                ],
                              ],
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Floating Bottom Selection Bar
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: SafeArea(
              top: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 448),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: _kInverseSurface,
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: [
                        BoxShadow(
                          color:
                              const Color(0xFF202033).withValues(alpha: 0.28),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: FuntaColors.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '$selectedCount',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onPrimary,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$selectedCount Destination${selectedCount == 1 ? '' : 's'} Selected',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  height: 1.2,
                                  fontWeight: FontWeight.w700,
                                  color: _kInverseOnSurface,
                                ),
                              ),
                              Text(
                                '${_fmtDur(totalMin)} · ${fits ? 'Fits 1-day window' : 'Exceeds window'}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: _kInverseOnSurface
                                      .withValues(alpha: 0.75),
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Material(
                          color: FuntaColors.primaryContainer,
                          borderRadius: BorderRadius.circular(999),
                          child: InkWell(
                            onTap: _handleOptimizeRoute,
                            borderRadius: BorderRadius.circular(999),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Optimize Route',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: FuntaColors.onPrimary,
                                    ),
                                  ),
                                  SizedBox(width: 6),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 16,
                                    color: FuntaColors.onPrimary,
                                  ),
                                ],
                              ),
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
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      onChanged: (_) => setState(() {}),
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: FuntaColors.onSurface,
      ),
      decoration: InputDecoration(
        hintText: 'Search $_cityShort landmarks, food, parks...',
        hintStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w400,
          color: FuntaColors.onSurfaceVariant.withValues(alpha: 0.7),
        ),
        filled: true,
        fillColor: FuntaColors.surfaceContainerLow,
        isDense: true,
        prefixIcon: const Icon(
          Icons.search_rounded,
          size: 18,
          color: FuntaColors.onSurfaceVariant,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 11,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: BorderSide(
            color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: const BorderSide(
            color: FuntaColors.primary,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChipRow() {
    final chips = _categoryChips;
    return SizedBox(
      height: 32,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: chips.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, index) {
          final chip = chips[index];
          final active = _activeCat == chip.cat;
          return Material(
            color: active
                ? FuntaColors.primary
                : FuntaColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              onTap: () => setState(() => _activeCat = chip.cat),
              borderRadius: BorderRadius.circular(999),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.center,
                child: Text(
                  chip.label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                    color: active
                        ? FuntaColors.onPrimary
                        : FuntaColors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(24),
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
        children: [
          Icon(
            _isLoadingCatalog
                ? Icons.explore_outlined
                : Icons.location_off_outlined,
            size: 32,
            color: FuntaColors.outline,
          ),
          const SizedBox(height: 8),
          Text(
            _isLoadingCatalog
                ? 'Loading $_cityShort destinations...'
                : 'No destinations match your search',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: FuntaColors.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _isLoadingCatalog
                ? 'Fetching top spots for your Smart Loop.'
                : 'Try a different keyword or switch back to All (${_catalog.length}).',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: FuntaColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDestinationCard(SingleDayDestinationItem item) {
    final isSelected = _selectedIds.contains(item.id);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isSelected
              ? FuntaColors.primary.withValues(alpha: 0.4)
              : FuntaColors.outlineVariant.withValues(alpha: 0.2),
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
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              width: 80,
              height: 80,
              child: FuntaSmartImage(
                item.img,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _imageFallback(),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          height: 1.25,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 14,
                          color: FuntaColors.tertiaryFixedDim,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          item.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: _kTertiary,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  item.address,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: FuntaColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: FuntaColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.schedule_rounded,
                            size: 13,
                            color: FuntaColors.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _fmtDur(item.durationMin),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: FuntaColors.onSurfaceVariant,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: FuntaColors.primaryFixed.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        item.fee,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: FuntaColors.onPrimaryFixedVariant,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    Material(
                      color: FuntaColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(999),
                      child: InkWell(
                        onTap: () => _openDetailModal(item),
                        borderRadius: BorderRadius.circular(999),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          child: Text(
                            'Detail',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Material(
            color:
                isSelected ? FuntaColors.primary : FuntaColors.primaryFixed,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: () => _toggleSelection(item.id),
              customBorder: const CircleBorder(),
              child: SizedBox(
                width: 40,
                height: 40,
                child: Icon(
                  isSelected ? Icons.check_rounded : Icons.add_rounded,
                  size: 20,
                  color: isSelected
                      ? FuntaColors.onPrimary
                      : FuntaColors.onPrimaryFixedVariant,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _imageFallback() {
    return Container(
      color: FuntaColors.surfaceContainer,
      child: const Icon(
        Icons.place_outlined,
        color: FuntaColors.primary,
      ),
    );
  }
}
