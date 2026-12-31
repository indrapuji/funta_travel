import 'dart:async';
import 'dart:convert';
import 'dart:ui';

import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/festivals_data.dart';
import '../repositories/destination_repository.dart';
import '../repositories/funta_api_repository.dart';
import '../theme/funta_theme.dart';
import '../widgets/common/funta_card.dart';
import '../widgets/common/funta_toast.dart';
import '../widgets/funta_smart_image.dart';
import '../widgets/trip/destination_detail_modal.dart';
import 'destination_details_screen.dart';
import 'explore_destinations_screen.dart';
import 'festival_details_screen.dart';
import 'picked_for_you_screen.dart';

class _RecentSearchEntry {
  final String query;
  final String title;
  final String subtitle;

  const _RecentSearchEntry({
    required this.query,
    required this.title,
    required this.subtitle,
  });

  factory _RecentSearchEntry.fromJson(Map<String, dynamic> json) {
    return _RecentSearchEntry(
      query: (json['query'] as String? ?? '').trim(),
      title: (json['title'] as String? ?? '').trim(),
      subtitle: (json['subtitle'] as String? ?? '').trim(),
    );
  }

  Map<String, dynamic> toJson() => {
        'query': query,
        'title': title,
        'subtitle': subtitle,
      };
}

enum _QuickResultType { flight, hotel, trip }

enum _SearchResultFilter { all, places, trips, festivals }

class _QuickSearchEntry {
  final String title;
  final String subtitle;
  final String category;
  final String typeLabel;
  final IconData icon;
  final _QuickResultType type;
  final String destinationLocation;
  final String hotel;
  final int totalDays;

  const _QuickSearchEntry({
    required this.title,
    required this.subtitle,
    required this.category,
    required this.typeLabel,
    required this.icon,
    required this.type,
    this.destinationLocation = 'Jakarta, Indonesia',
    this.hotel = 'Thamrin Skyline Hotel, Jakarta',
    this.totalDays = 1,
  });
}

class _TrendingPillSpec {
  final String label;
  final String query;
  final bool highlighted;

  const _TrendingPillSpec({
    required this.label,
    required this.query,
    this.highlighted = false,
  });
}

class GlobalSearchScreen extends StatefulWidget {
  final List<FuntaDestinationItem> initialDestinations;
  final String initialLocation;
  final String initialQuery;
  final bool isGuest;
  final Set<String>? favoriteIds;
  final Set<String>? bookmarkedIds;
  final Set<String>? tripIds;
  final ValueChanged<String>? onToggleFavorite;
  final ValueChanged<String>? onToggleBookmark;
  final ValueChanged<String>? onToggleTrip;
  final ValueChanged<FuntaDestinationItem>? onOpenDestination;
  final VoidCallback? onExploreAll;
  final String? heroTag;

  const GlobalSearchScreen({
    super.key,
    this.initialDestinations = const [],
    this.initialLocation = 'Jakarta, Indonesia',
    this.initialQuery = '',
    this.isGuest = false,
    this.favoriteIds,
    this.bookmarkedIds,
    this.tripIds,
    this.onToggleFavorite,
    this.onToggleBookmark,
    this.onToggleTrip,
    this.onOpenDestination,
    this.onExploreAll,
    this.heroTag = 'funta_global_search_bar',
  });

  static Route<void> route({
    List<FuntaDestinationItem> initialDestinations = const [],
    String initialLocation = 'Jakarta, Indonesia',
    String initialQuery = '',
    bool isGuest = false,
    Set<String>? favoriteIds,
    Set<String>? bookmarkedIds,
    Set<String>? tripIds,
    ValueChanged<String>? onToggleFavorite,
    ValueChanged<String>? onToggleBookmark,
    ValueChanged<String>? onToggleTrip,
    ValueChanged<FuntaDestinationItem>? onOpenDestination,
    VoidCallback? onExploreAll,
    String? heroTag = 'funta_global_search_bar',
  }) {
    return PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 260),
      reverseTransitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (_, __, ___) => GlobalSearchScreen(
        initialDestinations: initialDestinations,
        initialLocation: initialLocation,
        initialQuery: initialQuery,
        isGuest: isGuest,
        favoriteIds: favoriteIds,
        bookmarkedIds: bookmarkedIds,
        tripIds: tripIds,
        onToggleFavorite: onToggleFavorite,
        onToggleBookmark: onToggleBookmark,
        onToggleTrip: onToggleTrip,
        onOpenDestination: onOpenDestination,
        onExploreAll: onExploreAll,
        heroTag: heroTag,
      ),
      transitionsBuilder: (_, animation, __, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.03),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  @override
  State<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends State<GlobalSearchScreen> {
  static const String _kRecentPrefsKey = 'funta_global_search_recent_v1';
  static const String _kRecentSeededKey =
      'funta_global_search_recent_seeded_v1';
  static const int _kMaxRecentEntries = 6;

  static const List<String> _kCategoryShortcuts = [
    'Nature',
    'Culture',
    'Food',
    'Shopping',
    'Entertainment',
    'Family',
    'Wellness',
    'Nightlife',
  ];

  static const List<_RecentSearchEntry> _kDefaultRecentEntries = [
    _RecentSearchEntry(
      query: 'Monas',
      title: 'Monas National Monument',
      subtitle: 'Central Jakarta · Culture',
    ),
    _RecentSearchEntry(
      query: 'Kota Tua',
      title: 'Kota Tua Heritage',
      subtitle: 'West Jakarta · Culture',
    ),
    _RecentSearchEntry(
      query: 'Taman Mini',
      title: 'Taman Mini Indonesia Indah',
      subtitle: 'East Jakarta · Family',
    ),
  ];

  static const List<_TrendingPillSpec> _kTrendingPills = [
    _TrendingPillSpec(
      label: 'Monas Jakarta',
      query: 'Monas',
      highlighted: true,
    ),
    _TrendingPillSpec(label: 'Bandung', query: 'Bandung'),
    _TrendingPillSpec(label: 'Yogyakarta', query: 'Yogyakarta'),
    _TrendingPillSpec(label: 'Surabaya', query: 'Surabaya'),
    _TrendingPillSpec(label: 'Bali', query: 'Bali'),
  ];

  static const List<String> _kCityFilters = [
    'All Cities',
    'Jakarta',
    'Bandung',
    'Yogyakarta',
    'Surabaya',
    'Bali',
  ];

  static const List<_QuickSearchEntry> _kQuickEntries = [
    _QuickSearchEntry(
      title: 'Jakarta Heritage Day Trip',
      subtitle: '3 Stops · Monas, Istiqlal & Kota Tua',
      category: 'Culture',
      typeLabel: 'Trip',
      icon: Icons.route_rounded,
      type: _QuickResultType.trip,
      destinationLocation: 'Jakarta, Indonesia',
      hotel: 'Thamrin Skyline Hotel, Jakarta',
      totalDays: 1,
    ),
    _QuickSearchEntry(
      title: 'Bandung Highlands & Heritage Trip',
      subtitle: '2 Days · Lembang, Braga & Gedung Sate',
      category: 'Nature',
      typeLabel: 'Trip',
      icon: Icons.route_rounded,
      type: _QuickResultType.trip,
      destinationLocation: 'Bandung, Indonesia',
      hotel: 'Dago Heritage Boutique Hotel, Bandung',
      totalDays: 2,
    ),
    _QuickSearchEntry(
      title: 'Yogyakarta Royal & Temple Loop',
      subtitle: '2 Days · Kraton, Malioboro & Prambanan',
      category: 'Culture',
      typeLabel: 'Trip',
      icon: Icons.route_rounded,
      type: _QuickResultType.trip,
      destinationLocation: 'Yogyakarta, Indonesia',
      hotel: 'Malioboro Heritage Inn, Yogyakarta',
      totalDays: 2,
    ),
    _QuickSearchEntry(
      title: 'Surabaya Waterfront & Old Town',
      subtitle: '1 Day · Tugu Pahlawan, Kenjeran & Ciputra',
      category: 'Culture',
      typeLabel: 'Trip',
      icon: Icons.route_rounded,
      type: _QuickResultType.trip,
      destinationLocation: 'Surabaya, Indonesia',
      hotel: 'Tunjungan Plaza Suites, Surabaya',
      totalDays: 1,
    ),
    _QuickSearchEntry(
      title: 'Bali Ubud & Coastal Highlights',
      subtitle: '3 Days · Ubud, Tanah Lot & Uluwatu',
      category: 'Nature',
      typeLabel: 'Trip',
      icon: Icons.route_rounded,
      type: _QuickResultType.trip,
      destinationLocation: 'Denpasar, Indonesia',
      hotel: 'Seminyak Breeze Resort, Bali',
      totalDays: 3,
    ),
    _QuickSearchEntry(
      title: 'Jakarta → Bali Flights',
      subtitle: 'CGK to DPS · Direct 1h 50m',
      category: 'Flights',
      typeLabel: 'Flight',
      icon: Icons.flight_rounded,
      type: _QuickResultType.flight,
    ),
    _QuickSearchEntry(
      title: 'Menteng Boutique Hotels',
      subtitle: 'Central Jakarta · From Rp 650.000/night',
      category: 'Wellness',
      typeLabel: 'Hotel',
      icon: Icons.hotel_rounded,
      type: _QuickResultType.hotel,
    ),
  ];

  late final TextEditingController _searchCtrl;
  final FocusNode _searchFocusNode = FocusNode();
  Timer? _searchDebounce;

  String _query = '';
  bool _isSearchFocused = true;
  bool _isSearchingRemote = false;
  bool _remoteError = false;
  _SearchResultFilter _resultFilter = _SearchResultFilter.all;
  String _selectedCityFilter = 'All Cities';
  int _remoteSeq = 0;

  List<_RecentSearchEntry> _recentSearches = const [];
  List<FuntaDestinationItem> _catalogDestinations = const [];
  List<FuntaFestivalItem> _festivals = const [];
  List<FuntaDestinationItem> _remoteResults = const [];

  @override
  void initState() {
    super.initState();
    _query = widget.initialQuery;
    _searchCtrl = TextEditingController(text: widget.initialQuery);
    _catalogDestinations = List<FuntaDestinationItem>.of(
      widget.initialDestinations,
    );
    _searchFocusNode.addListener(_onFocusChanged);
    _loadRecentSearches();
    _warmCatalog();
    if (_query.trim().isNotEmpty) {
      _runRemoteSearch(_query.trim());
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchFocusNode.removeListener(_onFocusChanged);
    _searchFocusNode.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (!mounted) return;
    setState(() => _isSearchFocused = _searchFocusNode.hasFocus);
  }

  Future<void> _loadRecentSearches() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final wasSeeded = prefs.getBool(_kRecentSeededKey) ?? false;
      final raw = prefs.getString(_kRecentPrefsKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          final parsed = decoded
              .whereType<Map<String, dynamic>>()
              .map(_RecentSearchEntry.fromJson)
              .where(
                  (entry) => entry.title.isNotEmpty && entry.query.isNotEmpty)
              .take(_kMaxRecentEntries)
              .toList();
          if (!mounted) return;
          setState(() => _recentSearches = parsed);
          return;
        }
      }
      if (!wasSeeded) {
        await prefs.setBool(_kRecentSeededKey, true);
        await _persistRecentSearches(_kDefaultRecentEntries);
        if (!mounted) return;
        setState(() => _recentSearches = _kDefaultRecentEntries);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _recentSearches = _kDefaultRecentEntries);
    }
  }

  Future<void> _persistRecentSearches(List<_RecentSearchEntry> entries) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kRecentSeededKey, true);
      final encoded = jsonEncode(entries.map((e) => e.toJson()).toList());
      await prefs.setString(_kRecentPrefsKey, encoded);
    } catch (_) {
      // Ignore storage persistence errors silently.
    }
  }

  Future<void> _recordRecentSearch({
    required String query,
    required String title,
    required String subtitle,
  }) async {
    final cleanQuery = query.trim();
    final cleanTitle = title.trim();
    if (cleanQuery.isEmpty || cleanTitle.isEmpty) return;

    final next = <_RecentSearchEntry>[
      _RecentSearchEntry(
        query: cleanQuery,
        title: cleanTitle,
        subtitle: subtitle.trim(),
      ),
      ..._recentSearches.where(
        (entry) => entry.title.toLowerCase() != cleanTitle.toLowerCase(),
      ),
    ].take(_kMaxRecentEntries).toList();

    if (mounted) {
      setState(() => _recentSearches = next);
    }
    await _persistRecentSearches(next);
  }

  Future<void> _removeRecentEntry(int index) async {
    if (index < 0 || index >= _recentSearches.length) return;
    final next = List<_RecentSearchEntry>.of(_recentSearches)..removeAt(index);
    setState(() => _recentSearches = next);
    await _persistRecentSearches(next);
  }

  Future<void> _clearAllRecent() async {
    setState(() => _recentSearches = const []);
    await _persistRecentSearches(const []);
  }

  Future<void> _warmCatalog() async {
    await preloadFuntaFestivalsFromAsset();
    if (mounted && funtaFestivals2026.isNotEmpty && _festivals.isEmpty) {
      setState(() => _festivals = funtaFestivals2026);
    }

    try {
      final rawDb =
          await rootBundle.loadString('assets/mock/destinations_db.json');
      final decoded = jsonDecode(rawDb);
      final rawList =
          decoded is Map<String, dynamic> ? decoded['destinations'] : decoded;
      if (rawList is List) {
        final bundled = rawList
            .whereType<Map<String, dynamic>>()
            .map((e) => DestinationModel.fromJson(e).toFuntaDestinationItem())
            .toList();
        if (mounted && bundled.isNotEmpty) {
          setState(() {
            _catalogDestinations =
                _mergeDestinations(_catalogDestinations, bundled);
          });
        }
      }
    } catch (_) {
      // Proceed to REST catalog if mock asset is unavailable.
    }

    try {
      final results = await Future.wait([
        DestinationRepository.instance.fetchDestinations(
          city: 'All',
          category: 'All',
          page: 1,
          limit: 200,
        ),
        FuntaApiRepository.instance.fetchFestivals(),
      ]);
      if (!mounted) return;
      final destResponse = results[0] as PaginatedDestinationsResponse;
      final festivalList = (results[1] as List<Map<String, dynamic>>)
          .map(FuntaFestivalItem.fromJson)
          .toList();
      final fetched = destResponse.destinations
          .map((d) => d.toFuntaDestinationItem())
          .toList();
      setState(() {
        _catalogDestinations =
            _mergeDestinations(_catalogDestinations, fetched);
        if (festivalList.isNotEmpty) {
          _festivals = festivalList;
        }
      });
    } catch (_) {
      // Keep bundled/initial destinations if offline.
    }
  }

  void _onQueryChanged(String value) {
    setState(() => _query = value);
    _searchDebounce?.cancel();
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      _remoteSeq++;
      setState(() {
        _isSearchingRemote = false;
        _remoteError = false;
        _resultFilter = _SearchResultFilter.all;
        _remoteResults = const [];
      });
      return;
    }
    _searchDebounce = Timer(const Duration(milliseconds: 280), () {
      _runRemoteSearch(trimmed);
    });
  }

  void _applyQuery(String value) {
    _searchDebounce?.cancel();
    _searchCtrl.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
    setState(() => _query = value);
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      _remoteSeq++;
      setState(() {
        _isSearchingRemote = false;
        _remoteError = false;
        _resultFilter = _SearchResultFilter.all;
        _remoteResults = const [];
      });
      _searchFocusNode.requestFocus();
      return;
    }
    _runRemoteSearch(trimmed);
  }

  void _clearQuery() {
    _searchDebounce?.cancel();
    _remoteSeq++;
    _searchCtrl.clear();
    setState(() {
      _query = '';
      _isSearchingRemote = false;
      _remoteError = false;
      _resultFilter = _SearchResultFilter.all;
      _remoteResults = const [];
    });
    _searchFocusNode.requestFocus();
  }

  void _submitQuery(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return;
    _recordRecentSearch(
      query: trimmed,
      title: trimmed,
      subtitle: 'Search query',
    );
    _runRemoteSearch(trimmed);
  }

  Future<void> _runRemoteSearch(String query) async {
    final seq = ++_remoteSeq;
    setState(() {
      _isSearchingRemote = true;
      _remoteError = false;
    });
    try {
      final response = await DestinationRepository.instance.fetchDestinations(
        city: 'All',
        category: 'All',
        search: query,
        page: 1,
        limit: 20,
      );
      if (!mounted || seq != _remoteSeq) return;
      final fetched =
          response.destinations.map((d) => d.toFuntaDestinationItem()).toList();
      setState(() {
        _remoteResults = fetched;
        _catalogDestinations =
            _mergeDestinations(_catalogDestinations, fetched);
        _isSearchingRemote = false;
        _remoteError = false;
      });
    } catch (_) {
      if (!mounted || seq != _remoteSeq) return;
      setState(() {
        _isSearchingRemote = false;
        _remoteError = true;
      });
    }
  }

  List<FuntaDestinationItem> _mergeDestinations(
    List<FuntaDestinationItem> primary,
    List<FuntaDestinationItem> secondary,
  ) {
    final seen = <String>{};
    final result = <FuntaDestinationItem>[];
    for (final item in [...primary, ...secondary]) {
      final key = item.id.isNotEmpty ? item.id : item.title.toLowerCase();
      if (seen.add(key)) {
        result.add(item);
      }
    }
    return result;
  }

  String _formatDestinationSubtitle(FuntaDestinationItem dest) {
    final city = dest.location.split(',').first.trim();
    final area = dest.address.trim().isNotEmpty
        ? dest.address.split(',').first.trim()
        : city;
    final parts = <String>[dest.categoryLabel];
    if (area.isNotEmpty) {
      parts.add(area);
    }
    final dist = dest.distance.trim();
    if (dist.isNotEmpty && dist.toLowerCase() != area.toLowerCase()) {
      parts.add(dist);
    }
    return parts.join(' · ');
  }

  String _formatRecentSubtitle(FuntaDestinationItem dest) {
    final area = dest.address.trim().isNotEmpty
        ? dest.address.split(',').first.trim()
        : dest.location.split(',').first.trim();
    if (area.isEmpty) return dest.categoryLabel;
    return '$area · ${dest.categoryLabel}';
  }

  List<FuntaDestinationItem> _popularNearYou() {
    final selectedCity =
        widget.initialLocation.split(',').first.trim().toLowerCase();
    final cityMatches = _catalogDestinations
        .where((d) => d.location.toLowerCase().contains(selectedCity))
        .toList();
    final source = cityMatches.isNotEmpty ? cityMatches : _catalogDestinations;
    return source.take(3).toList();
  }

  bool _matchesCityFilter(String haystack) {
    if (_selectedCityFilter == 'All Cities') return true;
    final lower = haystack.toLowerCase();
    final filter = _selectedCityFilter.toLowerCase();
    if (filter == 'bali') {
      return lower.contains('bali') || lower.contains('denpasar');
    }
    return lower.contains(filter);
  }

  List<Object> _matchedResults() {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return const [];

    final localMatches = _catalogDestinations.where((dest) {
      final hay = [
        dest.title,
        dest.categoryLabel,
        dest.location,
        dest.address,
        ...dest.categories,
        ...dest.tags,
      ].join(' ').toLowerCase();
      return hay.contains(q);
    }).toList();

    final mergedDestinations = _mergeDestinations(_remoteResults, localMatches)
        .where(
          (dest) => _matchesCityFilter(
            '${dest.location} ${dest.address} ${dest.tags.join(' ')}',
          ),
        )
        .toList();
    final quickMatches = _kQuickEntries.where((item) {
      final queryMatch = item.title.toLowerCase().contains(q) ||
          item.subtitle.toLowerCase().contains(q) ||
          item.category.toLowerCase().contains(q) ||
          item.typeLabel.toLowerCase().contains(q) ||
          item.destinationLocation.toLowerCase().contains(q);
      if (!queryMatch) return false;
      return _matchesCityFilter(
        '${item.destinationLocation} ${item.title} ${item.subtitle}',
      );
    }).toList();
    final festivalMatches = _festivals.where((item) {
      final queryMatch = item.title.toLowerCase().contains(q) ||
          item.city.toLowerCase().contains(q) ||
          item.venue.toLowerCase().contains(q) ||
          item.summary.toLowerCase().contains(q) ||
          item.dateLabel.toLowerCase().contains(q) ||
          'festival'.contains(q) ||
          'event'.contains(q);
      if (!queryMatch) return false;
      return _matchesCityFilter('${item.city} ${item.venue} ${item.title}');
    }).toList();

    switch (_resultFilter) {
      case _SearchResultFilter.all:
        return <Object>[
          ...mergedDestinations,
          ...festivalMatches,
          ...quickMatches,
        ];
      case _SearchResultFilter.places:
        return <Object>[...mergedDestinations];
      case _SearchResultFilter.trips:
        return <Object>[...quickMatches];
      case _SearchResultFilter.festivals:
        return <Object>[...festivalMatches];
    }
  }

  Widget _buildHighlightedText(
    String text, {
    required TextStyle baseStyle,
  }) {
    final q = _query.trim();
    if (q.isEmpty) {
      return Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: baseStyle,
      );
    }
    final lowerText = text.toLowerCase();
    final lowerQuery = q.toLowerCase();
    final spans = <TextSpan>[];
    var start = 0;
    while (true) {
      final idx = lowerText.indexOf(lowerQuery, start);
      if (idx < 0) {
        if (start < text.length) {
          spans.add(TextSpan(text: text.substring(start), style: baseStyle));
        }
        break;
      }
      if (idx > start) {
        spans.add(TextSpan(text: text.substring(start, idx), style: baseStyle));
      }
      spans.add(
        TextSpan(
          text: text.substring(idx, idx + lowerQuery.length),
          style: baseStyle.copyWith(
            color: FuntaColors.primary,
            backgroundColor: FuntaColors.primaryFixed.withValues(alpha: 0.45),
          ),
        ),
      );
      start = idx + lowerQuery.length;
    }
    return Text.rich(
      TextSpan(children: spans),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  void _handleOpenDestination(FuntaDestinationItem dest) {
    _recordRecentSearch(
      query: dest.title,
      title: dest.title,
      subtitle: _formatRecentSubtitle(dest),
    );
    if (widget.onOpenDestination != null) {
      widget.onOpenDestination!(dest);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DestinationDetailsScreen(
          destination: dest,
          initialIsFavorite: widget.favoriteIds?.contains(dest.id) ?? false,
          initialIsBookmarked: widget.bookmarkedIds?.contains(dest.id) ?? false,
          initialIsAddedToTrip: widget.tripIds?.contains(dest.id) ?? false,
          onToggleFavorite: widget.onToggleFavorite != null
              ? () => widget.onToggleFavorite!(dest.id)
              : null,
          onToggleBookmark: widget.onToggleBookmark != null
              ? () => widget.onToggleBookmark!(dest.id)
              : null,
          onToggleAddToTrip: widget.onToggleTrip != null
              ? () => widget.onToggleTrip!(dest.id)
              : null,
        ),
      ),
    );
  }

  void _handleExploreAll() {
    if (widget.onExploreAll != null) {
      Navigator.of(context).pop();
      widget.onExploreAll!();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ExploreDestinationsScreen(
          initialLocation: widget.initialLocation,
          initialCategory: 'All',
          isGuest: widget.isGuest,
          favoriteIds: widget.favoriteIds,
          bookmarkedIds: widget.bookmarkedIds,
          tripIds: widget.tripIds,
          onToggleFavorite: widget.onToggleFavorite,
          onToggleBookmark: widget.onToggleBookmark,
          onToggleTrip: widget.onToggleTrip,
        ),
      ),
    );
  }

  void _handleOpenQuickEntry(_QuickSearchEntry entry) {
    _recordRecentSearch(
      query: entry.title,
      title: entry.title,
      subtitle: entry.subtitle,
    );
    switch (entry.type) {
      case _QuickResultType.trip:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => PickedForYouScreen(
              isMulti: entry.totalDays > 1,
              totalDays: entry.totalDays,
              tripName: entry.title,
              destination: entry.destinationLocation,
              hotel: entry.hotel,
            ),
          ),
        );
      case _QuickResultType.flight:
        showFuntaToast(context, 'Flight search is coming soon to Funta.');
      case _QuickResultType.hotel:
        showFuntaToast(context, 'Hotel search is coming soon to Funta.');
    }
  }

  void _handleOpenFestival(FuntaFestivalItem festival) {
    _recordRecentSearch(
      query: festival.title,
      title: festival.title,
      subtitle: '${festival.city} · ${festival.dateLabel}',
    );
    final localMatch = _catalogDestinations
        .where((d) => d.id == festival.destinationId)
        .cast<FuntaDestinationItem?>()
        .firstWhere((_) => true, orElse: () => null);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FestivalDetailsScreen(
          festival: festival,
          initialDestination: localMatch,
          initialIsAddedToTrip:
              widget.tripIds?.contains(festival.destinationId) ?? false,
          onToggleAddToTrip: widget.onToggleTrip != null
              ? () => widget.onToggleTrip!(festival.destinationId)
              : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final isShowingResults = _query.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: FuntaColors.surfaceContainerLowest,
      body: Column(
        children: [
          _buildStickySearchHeader(topInset),
          Expanded(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(20, 20, 20, 40 + bottomInset),
              child: isShowingResults
                  ? _buildResultsView()
                  : _buildDiscoveryView(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStickySearchHeader(double topInset) {
    final normalizedQuery = _query.trim().toLowerCase();

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(20, topInset + 12, 20, 12),
          decoration: BoxDecoration(
            color: FuntaColors.surfaceContainerLowest.withValues(alpha: 0.95),
            border: Border(
              bottom: BorderSide(
                color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
              ),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Material(
                    color: FuntaColors.surfaceContainerLow,
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: () => Navigator.of(context).pop(),
                      customBorder: const CircleBorder(),
                      child: const SizedBox(
                        width: 40,
                        height: 40,
                        child: Icon(
                          Icons.arrow_back_rounded,
                          size: 20,
                          color: FuntaColors.onSurface,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _wrapHero(
                      Material(
                        type: MaterialType.transparency,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _isSearchFocused
                                ? FuntaColors.surfaceContainerLowest
                                : FuntaColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: _isSearchFocused
                                  ? FuntaColors.primary
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.search_rounded,
                                size: 20,
                                color: FuntaColors.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: _searchCtrl,
                                  focusNode: _searchFocusNode,
                                  autofocus: true,
                                  textInputAction: TextInputAction.search,
                                  onChanged: _onQueryChanged,
                                  onSubmitted: _submitQuery,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w400,
                                    color: FuntaColors.onSurface,
                                  ),
                                  decoration: const InputDecoration(
                                    isDense: true,
                                    border: InputBorder.none,
                                    contentPadding:
                                        EdgeInsets.symmetric(vertical: 8),
                                    hintText:
                                        'Search places, trips, flights...',
                                    hintStyle: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w400,
                                      color: FuntaColors.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ),
                              if (_query.isNotEmpty) ...[
                                const SizedBox(width: 6),
                                Material(
                                  color: FuntaColors.surfaceVariant,
                                  shape: const CircleBorder(),
                                  child: InkWell(
                                    onTap: _clearQuery,
                                    customBorder: const CircleBorder(),
                                    child: const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: Icon(
                                        Icons.close_rounded,
                                        size: 15,
                                        color: FuntaColors.onSurfaceVariant,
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
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(bottom: 2),
                child: Row(
                  children: [
                    for (int i = 0; i < _kCategoryShortcuts.length; i++) ...[
                      _buildCategoryChip(
                        label: _kCategoryShortcuts[i],
                        isActive: normalizedQuery ==
                            _kCategoryShortcuts[i].toLowerCase(),
                      ),
                      if (i < _kCategoryShortcuts.length - 1)
                        const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _wrapHero(Widget child) {
    final tag = widget.heroTag;
    if (tag == null || tag.isEmpty) return child;
    return Hero(tag: tag, child: child);
  }

  Widget _buildCategoryChip({
    required String label,
    required bool isActive,
  }) {
    return Material(
      color:
          isActive ? FuntaColors.primaryFixed : FuntaColors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: () => _applyQuery(label),
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              color: isActive
                  ? FuntaColors.onPrimaryFixedVariant
                  : FuntaColors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDiscoveryView() {
    final popular = _popularNearYou();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_recentSearches.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Searches',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: FuntaColors.onSurface,
                ),
              ),
              GestureDetector(
                onTap: _clearAllRecent,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Text(
                    'Clear all',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: FuntaColors.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Column(
            children: [
              for (int i = 0; i < _recentSearches.length; i++) ...[
                _buildRecentRow(_recentSearches[i], i),
                if (i < _recentSearches.length - 1)
                  Divider(
                    height: 1,
                    color: FuntaColors.outlineVariant.withValues(alpha: 0.3),
                  ),
              ],
            ],
          ),
          const SizedBox(height: 24),
        ],
        const Row(
          children: [
            Icon(
              Icons.trending_up_rounded,
              size: 18,
              color: FuntaColors.primary,
            ),
            SizedBox(width: 6),
            Text(
              'Trending in Indonesia',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: FuntaColors.onSurface,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final pill in _kTrendingPills) _buildTrendingPill(pill),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Popular Near You',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: FuntaColors.onSurface,
              ),
            ),
            GestureDetector(
              onTap: _handleExploreAll,
              child: const Text(
                'Explore All',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: FuntaColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (popular.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: FuntaColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Text(
              'Popular destinations will appear here as soon as the catalog loads.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: FuntaColors.onSurfaceVariant,
              ),
            ),
          )
        else
          Column(
            children: [
              for (int i = 0; i < popular.length; i++) ...[
                _buildDestinationCard(popular[i], imageSize: 64),
                if (i < popular.length - 1) const SizedBox(height: 12),
              ],
            ],
          ),
      ],
    );
  }

  Widget _buildRecentRow(_RecentSearchEntry entry, int index) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () => _applyQuery(entry.query),
              borderRadius: BorderRadius.circular(10),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: FuntaColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.history_rounded,
                      size: 18,
                      color: FuntaColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: FuntaColors.onSurface,
                          ),
                        ),
                        if (entry.subtitle.isNotEmpty) ...[
                          const SizedBox(height: 1),
                          Text(
                            entry.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: FuntaColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: () => _removeRecentEntry(index),
            borderRadius: BorderRadius.circular(999),
            child: const SizedBox(
              width: 32,
              height: 32,
              child: Icon(
                Icons.close_rounded,
                size: 16,
                color: FuntaColors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrendingPill(_TrendingPillSpec pill) {
    final bgColor = pill.highlighted
        ? FuntaColors.primaryFixed.withValues(alpha: 0.6)
        : FuntaColors.surfaceContainerLow;
    final textColor = pill.highlighted
        ? FuntaColors.onPrimaryFixedVariant
        : FuntaColors.onSurface;

    return Material(
      color: bgColor,
      shape: StadiumBorder(
        side: pill.highlighted
            ? BorderSide(color: FuntaColors.primary.withValues(alpha: 0.15))
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: () => _applyQuery(pill.query),
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            pill.label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: pill.highlighted ? FontWeight.w600 : FontWeight.w500,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResultsView() {
    final matches = _matchedResults();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Search Results',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: FuntaColors.onSurface,
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_isSearchingRemote) ...[
                  const SizedBox(
                    width: 12,
                    height: 12,
                    child: CircularProgressIndicator(
                      strokeWidth: 1.8,
                      color: FuntaColors.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Text(
                  '${matches.length} found',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: FuntaColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildResultFilterChip('All', _SearchResultFilter.all),
              const SizedBox(width: 8),
              _buildResultFilterChip('Places', _SearchResultFilter.places),
              const SizedBox(width: 8),
              _buildResultFilterChip('Trips', _SearchResultFilter.trips),
              const SizedBox(width: 8),
              _buildResultFilterChip(
                'Festivals',
                _SearchResultFilter.festivals,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (int i = 0; i < _kCityFilters.length; i++) ...[
                _buildCityFilterChip(_kCityFilters[i]),
                if (i < _kCityFilters.length - 1) const SizedBox(width: 6),
              ],
            ],
          ),
        ),
        if (_remoteError) ...[
          const SizedBox(height: 12),
          _buildOfflineRetryBanner(),
        ],
        const SizedBox(height: 14),
        if (matches.isEmpty && !_isSearchingRemote)
          _buildEmptyResultsCard()
        else if (matches.isEmpty && _isSearchingRemote)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: FuntaColors.primaryContainer,
              ),
            ),
          )
        else
          Column(
            children: [
              for (int i = 0; i < matches.length; i++) ...[
                if (matches[i] is FuntaDestinationItem)
                  _buildDestinationCard(
                    matches[i] as FuntaDestinationItem,
                    imageSize: 56,
                    highlightQuery: true,
                  )
                else if (matches[i] is FuntaFestivalItem)
                  _buildFestivalCard(matches[i] as FuntaFestivalItem)
                else
                  _buildQuickEntryCard(matches[i] as _QuickSearchEntry),
                if (i < matches.length - 1) const SizedBox(height: 12),
              ],
            ],
          ),
      ],
    );
  }

  Widget _buildCityFilterChip(String city) {
    final active = _selectedCityFilter == city;
    return Material(
      color: active
          ? FuntaColors.primaryFixed
          : FuntaColors.surfaceContainerLowest,
      shape: StadiumBorder(
        side: BorderSide(
          color: active
              ? FuntaColors.primary.withValues(alpha: 0.35)
              : FuntaColors.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: InkWell(
        onTap: () => setState(() => _selectedCityFilter = city),
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
          child: Text(
            city,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              color: active
                  ? FuntaColors.onPrimaryFixedVariant
                  : FuntaColors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResultFilterChip(String label, _SearchResultFilter filter) {
    final active = _resultFilter == filter;
    return Material(
      color: active ? FuntaColors.primary : FuntaColors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: () => setState(() => _resultFilter = filter),
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              color:
                  active ? FuntaColors.onPrimary : FuntaColors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOfflineRetryBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.wifi_off_rounded,
            size: 16,
            color: FuntaColors.onSurfaceVariant,
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Showing saved results. Check your connection.',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: FuntaColors.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () {
              final q = _query.trim();
              if (q.isNotEmpty) _runRemoteSearch(q);
            },
            child: const Text(
              'Retry',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: FuntaColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDestinationCard(
    FuntaDestinationItem dest, {
    required double imageSize,
    bool highlightQuery = false,
  }) {
    final rating = dest.rating?.trim();
    const titleStyle = TextStyle(
      fontSize: 15.5,
      fontWeight: FontWeight.w700,
      color: FuntaColors.onSurface,
    );
    return FuntaCard(
      padding: const EdgeInsets.all(12),
      borderRadius: 16,
      borderAlpha: 0.4,
      boxShadow: FuntaShadows.soft,
      onTap: () => _handleOpenDestination(dest),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: imageSize,
              height: imageSize,
              child: FuntaSmartImage(
                dest.imageAsset,
                width: imageSize,
                height: imageSize,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    const FuntaDestinationImageFallback(),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: highlightQuery
                          ? _buildHighlightedText(
                              dest.title,
                              baseStyle: titleStyle,
                            )
                          : Text(
                              dest.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: titleStyle,
                            ),
                    ),
                    if (rating != null && rating.isNotEmpty) ...[
                      const SizedBox(width: 8),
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
                            rating,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  _formatDestinationSubtitle(dest),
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
        ],
      ),
    );
  }

  Widget _buildFestivalCard(FuntaFestivalItem festival) {
    return FuntaCard(
      padding: const EdgeInsets.all(12),
      borderRadius: 16,
      borderAlpha: 0.4,
      boxShadow: FuntaShadows.soft,
      onTap: () => _handleOpenFestival(festival),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 56,
              height: 56,
              child: FuntaSmartImage(
                festival.imageAsset,
                width: 56,
                height: 56,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: FuntaColors.primaryFixed,
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.celebration_rounded,
                    size: 22,
                    color: FuntaColors.onPrimaryFixedVariant,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildHighlightedText(
                        festival.title,
                        baseStyle: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: FuntaColors.primaryFixed,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        'Festival',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.onPrimaryFixedVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  '${festival.city} · ${festival.dateLabel}',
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
        ],
      ),
    );
  }

  Widget _buildQuickEntryCard(_QuickSearchEntry entry) {
    return FuntaCard(
      padding: const EdgeInsets.all(12),
      borderRadius: 16,
      borderAlpha: 0.4,
      boxShadow: FuntaShadows.soft,
      onTap: () => _handleOpenQuickEntry(entry),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: FuntaColors.primaryFixed,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              entry.icon,
              size: 24,
              color: FuntaColors.onPrimaryFixedVariant,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildHighlightedText(
                        entry.title,
                        baseStyle: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: FuntaColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        entry.typeLabel,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: FuntaColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  entry.subtitle,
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
        ],
      ),
    );
  }

  Widget _buildEmptyResultsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: FuntaColors.primaryFixed,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.search_off_rounded,
              size: 24,
              color: FuntaColors.onPrimaryFixedVariant,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'No matching results',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: FuntaColors.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Try searching for Monas, Kota Tua, Ancol, Flights, or a category.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: FuntaColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
