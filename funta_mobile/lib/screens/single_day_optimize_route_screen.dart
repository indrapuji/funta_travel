import 'dart:ui' show FontFeature, ImageFilter, PathMetric;

import 'package:material_ui/material_ui.dart';

import '../theme/funta_theme.dart';
import 'single_day_choose_destinations_screen.dart';
import 'single_day_create_trip_screen.dart';
import 'single_day_itinerary_result_screen.dart';

String _fmtDur(int min) {
  final h = min ~/ 60;
  final m = min % 60;
  return m > 0 ? '${h}h ${m}m' : '${h}h 00m';
}

class SingleDayOptimizeRouteScreen extends StatefulWidget {
  final SingleDayTripDraft draft;
  final List<SingleDayDestinationItem> selectedStops;
  final VoidCallback? onBack;
  final ValueChanged<List<SingleDayDestinationItem>>? onContinue;

  const SingleDayOptimizeRouteScreen({
    super.key,
    required this.draft,
    required this.selectedStops,
    this.onBack,
    this.onContinue,
  });

  @override
  State<SingleDayOptimizeRouteScreen> createState() =>
      _SingleDayOptimizeRouteScreenState();
}

class _SingleDayOptimizeRouteScreenState
    extends State<SingleDayOptimizeRouteScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _dashController;
  late final List<SingleDayDestinationItem> _stops;
  bool _optimized = true;
  bool _optimizePressed = false;

  String get _hotelShort {
    final part = widget.draft.hotel.split(',').first.trim();
    return part.isNotEmpty ? part : 'Thamrin Skyline Hotel';
  }

  @override
  void initState() {
    super.initState();
    _dashController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
    _stops = widget.selectedStops.isNotEmpty
        ? List<SingleDayDestinationItem>.from(widget.selectedStops)
        : kSingleDayJakartaCatalog.take(4).toList();
  }

  @override
  void dispose() {
    _dashController.dispose();
    super.dispose();
  }

  int get _stopCount => _stops.length;

  double get _distKm => 4.8 + _stopCount * 2.4;

  int get _transitMin => 18 + _stopCount * 7;

  int get _visitMin => _stopCount * 80;

  String get _returnTimeFormatted {
    final startMins = widget.draft.departureTime.hour * 60 +
        widget.draft.departureTime.minute;
    final endMins = (startMins + _transitMin + _visitMin) % (24 * 60);
    final hh = (endMins ~/ 60).toString().padLeft(2, '0');
    final mm = (endMins % 60).toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  void _handleOptimizePressed() {
    setState(() {
      _optimized = true;
      _optimizePressed = true;
    });
  }

  void _handleViewItinerary() {
    if (widget.onContinue != null) {
      widget.onContinue!.call(_stops);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SingleDayItineraryResultScreen(
          draft: widget.draft,
          selectedStops: _stops,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final optimizeLabel =
        _optimizePressed ? '1-Day Route Optimized!' : 'Optimize 1-Day Route';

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
                                SizedBox(
                                  width: 40,
                                  height: 40,
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    onPressed: widget.onBack ??
                                        () => Navigator.of(context).maybePop(),
                                    icon: const Icon(
                                      Icons.arrow_back_rounded,
                                      color: FuntaColors.onSurface,
                                      size: 22,
                                    ),
                                    tooltip: 'Back to Destinations',
                                  ),
                                ),
                                const Expanded(
                                  child: Column(
                                    children: [
                                      Text(
                                        'Optimize Your Route',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 16,
                                          height: 1.3,
                                          fontWeight: FontWeight.w700,
                                          color: FuntaColors.onSurface,
                                        ),
                                      ),
                                      Text(
                                        'Circular 1-Day Loop Engine',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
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
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: FuntaColors.primaryFixed,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: const Text(
                                    '3 / 4',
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

              // Main Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 128),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 448),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildRouteOptimizationCard(optimizeLabel),
                          const SizedBox(height: 16),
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
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 448),
                          child: SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: FilledButton(
                              onPressed: _handleViewItinerary,
                              style: FilledButton.styleFrom(
                                backgroundColor: FuntaColors.primary,
                                foregroundColor: FuntaColors.onPrimary,
                                elevation: 6,
                                shadowColor:
                                    FuntaColors.primary.withValues(alpha: 0.25),
                                shape: const StadiumBorder(),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'View 1-Day Itinerary',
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

  Widget _buildRouteOptimizationCard(String buttonLabel) {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: FuntaColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                SizedBox(
                  height: 112,
                  width: double.infinity,
                  child: AnimatedBuilder(
                    animation: _dashController,
                    builder: (_, __) => CustomPaint(
                      painter: _CircularSingleDayRoutePainter(
                        progress: _dashController.value,
                        stopCount: _stopCount,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Start: $_hotelShort',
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
                        'Zero Backtracking',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 48,
            child: FilledButton(
              onPressed: _handleOptimizePressed,
              style: FilledButton.styleFrom(
                backgroundColor: FuntaColors.primary,
                foregroundColor: FuntaColors.onPrimary,
                shape: const StadiumBorder(),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.bolt_rounded, size: 20),
                  const SizedBox(width: 6),
                  Text(
                    buttonLabel,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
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

  Widget _buildSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: _optimized
              ? FuntaColors.primary.withValues(alpha: 0.35)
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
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
                          child: const Text(
                            '1-Day Loop',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onPrimaryFixedVariant,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Central Jakarta Highlights',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '$_hotelShort → $_stopCount stop${_stopCount == 1 ? '' : 's'} → Hotel',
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
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: FuntaColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.verified_rounded,
                      size: 15,
                      color: FuntaColors.primary,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Optimized',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _metricTile(
                  label: 'Distance',
                  value: '${_distKm.toStringAsFixed(1)} km',
                  valueColor: FuntaColors.onSurface,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _metricTile(
                  label: 'Transit',
                  value: '${_transitMin}m',
                  valueColor: FuntaColors.onSurface,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _metricTile(
                  label: 'Visit',
                  value: _fmtDur(_visitMin),
                  valueColor: FuntaColors.onSurface,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _metricTile(
                  label: 'Return',
                  value: _returnTimeFormatted,
                  valueColor: FuntaColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metricTile({
    required String label,
    required String value,
    required Color valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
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
          const SizedBox(height: 2),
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
}

class _CircularSingleDayRoutePainter extends CustomPainter {
  final double progress;
  final int stopCount;

  const _CircularSingleDayRoutePainter({
    required this.progress,
    required this.stopCount,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 320.0;
    final sy = size.height / 120.0;
    final scale = sx < sy ? sx : sy;
    final dx = (size.width - 320.0 * scale) / 2.0;
    final dy = (size.height - 120.0 * scale) / 2.0;

    canvas.save();
    canvas.translate(dx, dy);
    canvas.scale(scale, scale);

    final path = Path()
      ..moveTo(54, 62)
      ..cubicTo(85, 18, 165, 18, 210, 38)
      ..cubicTo(258, 56, 262, 96, 178, 96)
      ..cubicTo(110, 96, 78, 88, 54, 62)
      ..close();

    final basePaint = Paint()
      ..color = FuntaColors.primaryFixedDim
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;
    canvas.drawPath(path, basePaint);

    final dashPaint = Paint()
      ..color = FuntaColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    const double dashLength = 6.0;
    const double gapLength = 6.0;
    const double period = dashLength + gapLength;
    final double offset = progress * 48.0;

    final metrics = path.computeMetrics().toList();
    for (final PathMetric metric in metrics) {
      double distance = -(offset % period);
      while (distance < metric.length) {
        final double start = distance < 0 ? 0 : distance;
        final double end =
            (distance + dashLength).clamp(0.0, metric.length).toDouble();
        if (end > start) {
          canvas.drawPath(metric.extractPath(start, end), dashPaint);
        }
        distance += period;
      }
    }

    _drawNode(canvas, const Offset(54, 62), 12, FuntaColors.primary, 'H', 11);

    if (stopCount == 4) {
      _drawNode(
        canvas,
        const Offset(122, 26),
        8,
        FuntaColors.primaryContainer,
        '1',
        9,
      );
      _drawNode(
        canvas,
        const Offset(212, 39),
        8,
        FuntaColors.primaryContainer,
        '2',
        9,
      );
      _drawNode(
        canvas,
        const Offset(238, 84),
        8,
        FuntaColors.primaryContainer,
        '3',
        9,
      );
      _drawNode(
        canvas,
        const Offset(144, 95),
        8,
        FuntaColors.primaryContainer,
        '4',
        9,
      );
    } else if (metrics.isNotEmpty) {
      final totalLen = metrics.first.length;
      final clampedStops = stopCount.clamp(1, 8);
      for (int i = 0; i < clampedStops; i++) {
        final fraction = (i + 1) / (clampedStops + 1);
        final tangent = metrics.first.getTangentForOffset(totalLen * fraction);
        if (tangent != null) {
          _drawNode(
            canvas,
            tangent.position,
            8,
            FuntaColors.primaryContainer,
            '${i + 1}',
            9,
          );
        }
      }
    }

    canvas.restore();
  }

  void _drawNode(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
    String label,
    double fontSize,
  ) {
    canvas.drawCircle(center, radius, Paint()..color = color);
    final textPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: FuntaColors.onPrimary,
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      Offset(
        center.dx - textPainter.width / 2,
        center.dy - textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _CircularSingleDayRoutePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.stopCount != stopCount;
}
