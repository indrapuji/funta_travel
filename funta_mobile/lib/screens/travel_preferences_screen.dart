import 'package:material_ui/material_ui.dart';
import '../data/destinations_data.dart';
import '../models/user_profile_models.dart';
import '../repositories/profile_favorite_repository.dart';
import '../theme/funta_theme.dart';
import 'main_shell_screen.dart';

class TravelPreferencesScreen extends StatefulWidget {
  final TravelPreferencesData preferences;
  final String? authToken;
  final bool isGuest;
  final ValueChanged<TravelPreferencesData> onSave;
  final ProfileFavoriteRepository? repository;

  const TravelPreferencesScreen({
    super.key,
    required this.preferences,
    this.authToken,
    this.isGuest = false,
    required this.onSave,
    this.repository,
  });

  @override
  State<TravelPreferencesScreen> createState() =>
      _TravelPreferencesScreenState();
}

class _TravelPreferencesScreenState extends State<TravelPreferencesScreen> {
  static const Map<String, IconData> _interestIcons = {
    'Nature': Icons.forest_outlined,
    'Culture': Icons.account_balance_outlined,
    'Food': Icons.restaurant_outlined,
    'Shopping': Icons.shopping_bag_outlined,
    'Entertainment': Icons.attractions_outlined,
    'Family': Icons.family_restroom_outlined,
    'Wellness': Icons.spa_outlined,
    'Nightlife': Icons.nightlife_outlined,
  };

  static final List<_InterestOption> _interestOptions = funtaDefaultCategories
      .where((c) => c != 'All')
      .map(
        (label) => _InterestOption(
          label: label,
          icon: _interestIcons[label] ?? Icons.explore_outlined,
        ),
      )
      .toList(growable: false);

  late TravelPreferencesData _draft;
  bool _isSaving = false;
  bool _redirectedGuest = false;

  ProfileFavoriteRepository get _repository =>
      widget.repository ?? ProfileFavoriteRepository.instance;

  @override
  void initState() {
    super.initState();
    _draft = widget.preferences;

    if (widget.isGuest) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _redirectedGuest) return;
        _redirectedGuest = true;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => const MainShellScreen(
              userName: 'Guest',
              isGuest: true,
            ),
          ),
        );
      });
    }
  }

  String get _paceStopsLabel {
    switch (_draft.dailyPace) {
      case TravelDailyPace.relaxed:
        return '2–3 stops / day';
      case TravelDailyPace.balanced:
        return '3–4 stops / day';
      case TravelDailyPace.fast:
        return '5–6 stops / day';
    }
  }

  String get _paceDescription {
    switch (_draft.dailyPace) {
      case TravelDailyPace.relaxed:
        return 'Slow mornings, scenic pauses, and plenty of room for spontaneous stops.';
      case TravelDailyPace.balanced:
        return 'A comfortable mix of key landmarks and unhurried café breaks.';
      case TravelDailyPace.fast:
        return 'Maximize every hour with compact routes and packed highlights.';
    }
  }

  void _toggleInterest(String label) {
    final next = List<String>.from(_draft.interests);
    if (next.contains(label)) {
      next.remove(label);
    } else {
      next.add(label);
    }
    setState(() => _draft = _draft.copyWith(interests: next));
  }

  Future<void> _savePreferences() async {
    if (_isSaving) return;
    final token = widget.authToken;
    if (token != null && token.isNotEmpty) {
      setState(() => _isSaving = true);
      try {
        final updated = await _repository.updatePreferences(
          token: token,
          preferences: _draft,
        );
        if (!mounted) return;
        widget.onSave(updated);
        Navigator.of(context).pop();
      } on ProfileApiException catch (e) {
        if (!mounted) return;
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(e.message),
              behavior: SnackBarBehavior.floating,
            ),
          );
      } catch (_) {
        if (!mounted) return;
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('Failed to save preferences. Please try again.'),
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
      return;
    }

    widget.onSave(_draft);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    if (widget.isGuest) {
      return const Scaffold(
        backgroundColor: Color(0xFFFBFAFF),
        body: Center(
          child: CircularProgressIndicator(color: FuntaColors.primaryContainer),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFBFAFF),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF3F1FF),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        size: 20,
                        color: FuntaColors.onSurface,
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Travel Preferences',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: FuntaColors.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: Column(
                  children: [
                    _SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Daily Pace',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: FuntaColors.onSurface,
                                ),
                              ),
                              Text(
                                _paceStopsLabel,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: FuntaColors.primaryContainer,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          _SegmentedRow<TravelDailyPace>(
                            selected: _draft.dailyPace,
                            items: const [
                              _SegmentItem(TravelDailyPace.relaxed, 'Relaxed'),
                              _SegmentItem(
                                  TravelDailyPace.balanced, 'Balanced'),
                              _SegmentItem(TravelDailyPace.fast, 'Fast-Paced'),
                            ],
                            onChanged: (pace) => setState(() =>
                                _draft = _draft.copyWith(dailyPace: pace)),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _paceDescription,
                            style: const TextStyle(
                              fontSize: 12.5,
                              height: 1.45,
                              color: FuntaColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Interests',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: FuntaColors.onSurface,
                                ),
                              ),
                              Text(
                                'Used for smart routes',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: FuntaColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _interestOptions.map((item) {
                              final active =
                                  _draft.interests.contains(item.label);
                              return InkWell(
                                onTap: () => _toggleInterest(item.label),
                                borderRadius: BorderRadius.circular(999),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 13,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: active
                                        ? const Color(0xFFEFECFF)
                                        : const Color(0xFFF8F7FF),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: active
                                          ? const Color(0xFFC8C2FF)
                                          : const Color(0xFFEBE8FF),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        item.icon,
                                        size: 16,
                                        color: active
                                            ? FuntaColors.primaryContainer
                                            : FuntaColors.onSurfaceVariant,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        item.label,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: active
                                              ? FuntaColors.primaryContainer
                                              : FuntaColors.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Preferred Transport',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: FuntaColors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Column(
                            children: [
                              Row(
                                children: [
                                  _TransportTile(
                                    icon: Icons.directions_car_outlined,
                                    label: 'Driving',
                                    active: _draft.transport ==
                                        TravelTransportMode.car,
                                    onTap: () => setState(
                                      () => _draft = _draft.copyWith(
                                        transport: TravelTransportMode.car,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  _TransportTile(
                                    icon: Icons.directions_transit_outlined,
                                    label: 'Transit',
                                    active: _draft.transport ==
                                        TravelTransportMode.transit,
                                    onTap: () => setState(
                                      () => _draft = _draft.copyWith(
                                        transport: TravelTransportMode.transit,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  _TransportTile(
                                    icon: Icons.directions_bike_rounded,
                                    label: 'Cycling',
                                    active: _draft.transport ==
                                        TravelTransportMode.cycling,
                                    onTap: () => setState(
                                      () => _draft = _draft.copyWith(
                                        transport: TravelTransportMode.cycling,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  _TransportTile(
                                    icon: Icons.directions_walk_rounded,
                                    label: 'Walking',
                                    active: _draft.transport ==
                                        TravelTransportMode.walking,
                                    onTap: () => setState(
                                      () => _draft = _draft.copyWith(
                                        transport: TravelTransportMode.walking,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Budget & Route Rules',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: FuntaColors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 14),
                          _SegmentedRow<TravelBudgetTier>(
                            selected: _draft.budget,
                            items: const [
                              _SegmentItem(TravelBudgetTier.budget, 'Budget'),
                              _SegmentItem(TravelBudgetTier.mid, 'Mid-Range'),
                              _SegmentItem(TravelBudgetTier.luxury, 'Luxury'),
                            ],
                            onChanged: (budget) => setState(
                                () => _draft = _draft.copyWith(budget: budget)),
                          ),
                          const SizedBox(height: 14),
                          _ToggleRow(
                            title: 'Early Morning Starts',
                            subtitle: 'Prioritize sunrise spots & beat crowds',
                            value: _draft.earlyMorningStarts,
                            onChanged: (val) => setState(
                              () => _draft =
                                  _draft.copyWith(earlyMorningStarts: val),
                            ),
                          ),
                          const SizedBox(height: 10),
                          _ToggleRow(
                            title: 'Avoid Toll Roads',
                            subtitle:
                                'Prefer scenic local routes when possible',
                            value: _draft.avoidTollRoads,
                            onChanged: (val) => setState(
                              () =>
                                  _draft = _draft.copyWith(avoidTollRoads: val),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 14 + bottomInset),
              decoration: const BoxDecoration(
                color: FuntaColors.surfaceContainerLowest,
                border: Border(top: BorderSide(color: Color(0xFFF0EDFF))),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: _isSaving ? null : _savePreferences,
                  style: FilledButton.styleFrom(
                    backgroundColor: FuntaColors.primaryContainer,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.white,
                          ),
                        )
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.check_rounded, size: 18),
                            SizedBox(width: 8),
                            Text(
                              'Save Preferences',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final Widget child;

  const _SectionCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF0EDFF)),
        boxShadow: [
          BoxShadow(
            color: FuntaColors.onSurface.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _SegmentItem<T> {
  final T value;
  final String label;

  const _SegmentItem(this.value, this.label);
}

class _SegmentedRow<T> extends StatelessWidget {
  final T selected;
  final List<_SegmentItem<T>> items;
  final ValueChanged<T> onChanged;

  const _SegmentedRow({
    required this.selected,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F3FF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: items.map((item) {
          final active = item.value == selected;
          return Expanded(
            child: InkWell(
              onTap: () => onChanged(item.value),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                decoration: BoxDecoration(
                  color: active ? const Color(0xFFEFECFF) : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: active
                      ? Border.all(color: const Color(0xFFC8C2FF))
                      : null,
                ),
                child: Text(
                  item.label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                    color: active
                        ? FuntaColors.primaryContainer
                        : FuntaColors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _InterestOption {
  final String label;
  final IconData icon;

  const _InterestOption({required this.label, required this.icon});
}

class _TransportTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _TransportTile({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: active ? const Color(0xFFEFECFF) : const Color(0xFFFAF9FF),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: active ? const Color(0xFFC8C2FF) : const Color(0xFFEBE8FF),
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 22,
                color: active
                    ? FuntaColors.primaryContainer
                    : FuntaColors.onSurface,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: active
                      ? FuntaColors.primaryContainer
                      : FuntaColors.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: FuntaColors.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: FuntaColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Switch.adaptive(
          value: value,
          activeTrackColor: FuntaColors.primaryContainer,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
