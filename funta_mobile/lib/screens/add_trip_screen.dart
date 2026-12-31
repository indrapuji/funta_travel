import 'package:material_ui/material_ui.dart';
import '../models/user_trip_models.dart';
import '../repositories/auth_trip_repository.dart';
import '../services/active_trip_progress_service.dart';
import '../theme/funta_theme.dart';

class AddTripScreen extends StatefulWidget {
  final String? authToken;
  final bool isGuest;
  final String? initialCity;
  final ValueChanged<TripModel>? onSave;
  final AuthTripRepository? repository;

  const AddTripScreen({
    super.key,
    this.authToken,
    this.isGuest = false,
    this.initialCity,
    this.onSave,
    this.repository,
  });

  @override
  State<AddTripScreen> createState() => _AddTripScreenState();
}

class _AddTripScreenState extends State<AddTripScreen> {
  static const List<String> _cityOptions = [
    'Jakarta, Indonesia',
    'Denpasar, Indonesia',
    'Yogyakarta, Indonesia',
    'Bandung, Indonesia',
    'Surabaya, Indonesia',
  ];

  static const List<String> _statusOptions = [
    'Upcoming',
    'Optimized',
    'Draft',
  ];

  static const List<String> _months = [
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

  late final TextEditingController _titleCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _dateRangeCtrl;
  late final TextEditingController _distanceCtrl;
  int _destinationCount = 4;
  String _selectedStatus = 'Upcoming';
  String? _errorText;
  bool _isSaving = false;
  bool _redirectedGuest = false;

  AuthTripRepository get _repository =>
      widget.repository ?? AuthTripRepository.instance;

  @override
  void initState() {
    super.initState();
    final initialCity =
        (widget.initialCity != null && widget.initialCity!.trim().isNotEmpty)
            ? widget.initialCity!.trim()
            : _cityOptions.first;
    _titleCtrl = TextEditingController();
    _cityCtrl = TextEditingController(text: initialCity);
    _dateRangeCtrl = TextEditingController(text: '15 – 17 Mar 2027');
    _distanceCtrl = TextEditingController(text: '18.5');

    if (widget.isGuest) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _redirectedGuest) return;
        _redirectedGuest = true;
        Navigator.of(context).pushReplacementNamed('/login');
      });
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _cityCtrl.dispose();
    _dateRangeCtrl.dispose();
    _distanceCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final defaultStart = now.add(const Duration(days: 7));
    final start = await showDatePicker(
      context: context,
      initialDate: defaultStart,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 2, 12, 31),
      helpText: 'Select Start Date',
    );
    if (start == null || !mounted) return;
    final end = await showDatePicker(
      context: context,
      initialDate: start.add(const Duration(days: 2)),
      firstDate: start,
      lastDate: DateTime(now.year + 2, 12, 31),
      helpText: 'Select End Date',
    );
    if (!mounted) return;
    final effectiveEnd = end ?? start;
    String formatted;
    if (start.year == effectiveEnd.year && start.month == effectiveEnd.month) {
      final d1 = start.day.toString().padLeft(2, '0');
      final d2 = effectiveEnd.day.toString().padLeft(2, '0');
      final m = _months[effectiveEnd.month - 1];
      formatted = start.day == effectiveEnd.day
          ? '$d1 $m ${effectiveEnd.year}'
          : '$d1 – $d2 $m ${effectiveEnd.year}';
    } else {
      final d1 =
          '${start.day.toString().padLeft(2, '0')} ${_months[start.month - 1]}';
      final d2 =
          '${effectiveEnd.day.toString().padLeft(2, '0')} ${_months[effectiveEnd.month - 1]}';
      formatted = '$d1 – $d2 ${effectiveEnd.year}';
    }
    setState(() {
      _dateRangeCtrl.text = formatted;
    });
  }

  void _adjustStopCount(int delta) {
    setState(() {
      _destinationCount = (_destinationCount + delta).clamp(1, 12);
    });
  }

  Future<void> _submit() async {
    if (_isSaving) return;
    final title = _titleCtrl.text.trim();
    final city = _cityCtrl.text.trim();
    final dateRange = _dateRangeCtrl.text.trim();
    final parsedKm =
        double.tryParse(_distanceCtrl.text.trim().replaceAll(',', '.')) ?? 18.5;

    if (title.isEmpty) {
      setState(() => _errorText = 'Trip title cannot be empty.');
      return;
    }
    if (city.isEmpty) {
      setState(() => _errorText = 'Destination city cannot be empty.');
      return;
    }

    final draft = TripModel(
      id: 'trip_local_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      city: city,
      dateRange: dateRange.isEmpty ? '15 – 17 Mar 2027' : dateRange,
      destinationCount: _destinationCount,
      totalDistanceKm: parsedKm < 0 ? 0.0 : parsedKm,
      status: _selectedStatus,
    );

    final token = widget.authToken;
    if (token != null && token.isNotEmpty) {
      setState(() {
        _isSaving = true;
        _errorText = null;
      });
      try {
        final created = await _repository.createTrip(
          token: token,
          trip: draft,
        );
        if (!mounted) return;
        widget.onSave?.call(created);
        Navigator.of(context).pop(created);
      } on AuthTripApiException catch (e) {
        if (e.statusCode >= 500) {
          await ActiveTripProgressService.instance.queueCreateTrip(
            draft,
            token: token,
          );
          if (!mounted) return;
          widget.onSave?.call(draft);
          Navigator.of(context).pop(draft);
          return;
        }
        if (!mounted) return;
        setState(() {
          _errorText = e.message;
          _isSaving = false;
        });
      } catch (_) {
        await ActiveTripProgressService.instance.queueCreateTrip(
          draft,
          token: token,
        );
        if (!mounted) return;
        widget.onSave?.call(draft);
        Navigator.of(context).pop(draft);
      }
      return;
    }

    setState(() => _errorText = null);
    widget.onSave?.call(draft);
    Navigator.of(context).pop(draft);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    if (widget.isGuest) {
      return const Scaffold(
        backgroundColor: FuntaColors.surfaceSnow,
        body: Center(
          child: CircularProgressIndicator(color: FuntaColors.primaryContainer),
        ),
      );
    }

    return Scaffold(
      backgroundColor: FuntaColors.surfaceSnow,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Row(
                children: [
                  _CircleBackButton(
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const Expanded(
                    child: Text(
                      'Add Trip',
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
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                child: Column(
                  children: [
                    if (_errorText != null) ...[
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF1F2),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFFECDD3)),
                        ),
                        child: Text(
                          _errorText!,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFFBE123C),
                          ),
                        ),
                      ),
                    ],
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: FuntaColors.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: FuntaColors.surfaceTintHigh),
                        boxShadow: [
                          BoxShadow(
                            color:
                                FuntaColors.onSurface.withValues(alpha: 0.04),
                            blurRadius: 20,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Trip Details',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: FuntaColors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _TripInputField(
                            label: 'Trip Title',
                            hintText: 'e.g. Jakarta Weekend Loop',
                            controller: _titleCtrl,
                            prefixIcon: Icons.luggage_outlined,
                          ),
                          const SizedBox(height: 14),
                          _TripInputField(
                            label: 'Destination City',
                            hintText: 'e.g. Jakarta, Indonesia',
                            controller: _cityCtrl,
                            prefixIcon: Icons.location_on_outlined,
                            onChanged: (_) => setState(() {}),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: _cityOptions.map((city) {
                              final shortName = city.split(',').first.trim();
                              final selected = _cityCtrl.text.trim() == city;
                              return InkWell(
                                onTap: () =>
                                    setState(() => _cityCtrl.text = city),
                                borderRadius: BorderRadius.circular(999),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 11,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? FuntaColors.surfaceContainer
                                        : const Color(0xFFF8F7FF),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: selected
                                          ? FuntaColors.primaryBorderSoft
                                          : FuntaColors.surfaceBorder,
                                    ),
                                  ),
                                  child: Text(
                                    shortName,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: selected
                                          ? FuntaColors.primaryContainer
                                          : FuntaColors.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 14),
                          _TripInputField(
                            label: 'Date Range',
                            hintText: 'e.g. 15 – 17 Mar 2027',
                            controller: _dateRangeCtrl,
                            prefixIcon: Icons.calendar_today_outlined,
                            suffixIcon: IconButton(
                              onPressed: _pickDateRange,
                              tooltip: 'Pick date range',
                              icon: const Icon(
                                Icons.date_range_rounded,
                                size: 19,
                                color: FuntaColors.primaryContainer,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Total Stops',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: FuntaColors.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Container(
                                      height: 48,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: FuntaColors.surfaceSoft,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: FuntaColors.surfaceBorder,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          _StepperButton(
                                            icon: Icons.remove_rounded,
                                            enabled: _destinationCount > 1,
                                            onTap: () => _adjustStopCount(-1),
                                          ),
                                          Text(
                                            '$_destinationCount Stops',
                                            style: const TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w700,
                                              color: FuntaColors.onSurface,
                                            ),
                                          ),
                                          _StepperButton(
                                            icon: Icons.add_rounded,
                                            enabled: _destinationCount < 12,
                                            onTap: () => _adjustStopCount(1),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _TripInputField(
                                  label: 'Est. Distance (km)',
                                  hintText: '18.5',
                                  controller: _distanceCtrl,
                                  prefixIcon: Icons.route_outlined,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: FuntaColors.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: FuntaColors.surfaceTintHigh),
                        boxShadow: [
                          BoxShadow(
                            color:
                                FuntaColors.onSurface.withValues(alpha: 0.04),
                            blurRadius: 20,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Trip Status',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: FuntaColors.onSurface,
                                ),
                              ),
                              Text(
                                'Tap to select',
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
                            children: _statusOptions.map((status) {
                              final active = _selectedStatus == status;
                              return InkWell(
                                onTap: () =>
                                    setState(() => _selectedStatus = status),
                                borderRadius: BorderRadius.circular(999),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: active
                                        ? FuntaColors.surfaceContainer
                                        : const Color(0xFFF8F7FF),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: active
                                          ? FuntaColors.primaryBorderSoft
                                          : FuntaColors.surfaceBorder,
                                    ),
                                  ),
                                  child: Text(
                                    status,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: active
                                          ? FuntaColors.primaryContainer
                                          : FuntaColors.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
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
                border: Border(top: BorderSide(color: FuntaColors.surfaceTintHigh)),
              ),
              child: Row(
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(96, 48),
                      backgroundColor: FuntaColors.surfaceSoft,
                      side: const BorderSide(color: FuntaColors.surfaceBorder),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _isSaving ? null : _submit,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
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
                                Icon(
                                  Icons.check_circle_outline_rounded,
                                  size: 18,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Add Trip',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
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
}

class _CircleBackButton extends StatelessWidget {
  final VoidCallback onTap;

  const _CircleBackButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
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
    );
  }
}

class _StepperButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _StepperButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: enabled ? FuntaColors.primaryFixed : Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 16,
          color: enabled
              ? FuntaColors.onPrimaryFixedVariant
              : FuntaColors.outlineVariant,
        ),
      ),
    );
  }
}

class _TripInputField extends StatelessWidget {
  final String label;
  final String? hintText;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final ValueChanged<String>? onChanged;

  const _TripInputField({
    required this.label,
    this.hintText,
    required this.controller,
    this.keyboardType,
    this.prefixIcon,
    this.suffixIcon,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: FuntaColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          onChanged: onChanged,
          style: const TextStyle(
            fontSize: 14,
            color: FuntaColors.onSurface,
          ),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: const TextStyle(
              fontSize: 13.5,
              color: FuntaColors.outline,
            ),
            filled: true,
            fillColor: FuntaColors.surfaceSoft,
            prefixIcon: prefixIcon != null
                ? Icon(prefixIcon,
                    size: 18, color: FuntaColors.onSurfaceVariant)
                : null,
            suffixIcon: suffixIcon,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 13,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: FuntaColors.surfaceBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: FuntaColors.primaryContainer,
                width: 1.4,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
