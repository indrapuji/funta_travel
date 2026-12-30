import 'package:material_ui/material_ui.dart';

import '../../data/multi_day_guide_catalog.dart';
import '../../models/multi_day_models.dart';
import '../../services/smart_loop_service.dart';
import '../../theme/funta_theme.dart';
import '../../utils/multi_day_formatters.dart';
import '../funta_smart_image.dart';

/// Modal bottom sheet showing entry fee, open hours, duration, highlights, and
/// ticket tips for a stop inside the Multi-Day itinerary result screen.
class MultiDayStopDetailSheet extends StatelessWidget {
  final ActiveTripStop stop;
  final String timeRange;
  final String inferredCity;
  final VoidCallback onEditTrip;

  const MultiDayStopDetailSheet({
    super.key,
    required this.stop,
    required this.timeRange,
    required this.inferredCity,
    required this.onEditTrip,
  });

  static Future<void> show({
    required BuildContext context,
    required ActiveTripStop stop,
    required String timeRange,
    required String inferredCity,
    required VoidCallback onEditTrip,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: FuntaColors.onSurface.withValues(alpha: 0.45),
      builder: (_) => MultiDayStopDetailSheet(
        stop: stop,
        timeRange: timeRange,
        inferredCity: inferredCity,
        onEditTrip: onEditTrip,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dynamicFee = SmartLoopService.formattedTicketFeeForStop(stop.id);
    final det = kMultiDayStopDetails[stop.id] ??
        MultiDayStopDetailMeta(
          area: stop.area,
          fee: dynamicFee,
          ticketNote: 'Standard public entry.',
          desc: 'Custom selected destination on your $inferredCity route.',
          tip: 'Custom selected stop',
          highlights: const ['Custom Pick'],
        );
    final maxSheetHeight = MediaQuery.of(context).size.height * 0.85;

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 448,
          maxHeight: maxSheetHeight,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: FuntaColors.surfaceContainerLowest,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(24),
            ),
            border: Border(
              top: BorderSide(
                color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
              ),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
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
                        stop.imageAsset,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: FuntaColors.surfaceContainer,
                          child: const Icon(
                            Icons.place_outlined,
                            color: FuntaColors.primary,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Material(
                          color: FuntaColors.surface.withValues(alpha: 0.9),
                          shape: const CircleBorder(),
                          elevation: 2,
                          child: InkWell(
                            onTap: () => Navigator.of(context).pop(),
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
                        left: 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: FuntaColors.surface.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            det.area,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onSurface,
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
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            timeRange,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: FuntaColors.primary,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: FuntaColors.tertiaryFixed
                                  .withValues(alpha: 0.85),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.confirmation_number_rounded,
                                  size: 13,
                                  color: FuntaColors.onTertiaryFixed,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  det.fee == 'Free'
                                      ? 'Free Entry'
                                      : 'Ticket ${det.fee}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: FuntaColors.onTertiaryFixed,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        stop.name,
                        style: const TextStyle(
                          fontSize: 20,
                          height: 1.3,
                          fontWeight: FontWeight.w800,
                          color: FuntaColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        det.desc,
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
                            child: _metricTile('ENTRY FEE', det.fee),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _metricTile('OPEN HOURS', stop.hours),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _metricTile(
                              'DURATION',
                              MultiDayFormatters.formatDurationCompact(
                                stop.durationMin,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: FuntaColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: FuntaColors.outlineVariant
                                .withValues(alpha: 0.25),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.info_rounded,
                              size: 16,
                              color: FuntaColors.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                det.ticketNote,
                                style: const TextStyle(
                                  fontSize: 11,
                                  height: 1.35,
                                  fontWeight: FontWeight.w500,
                                  color: FuntaColors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final h in det.highlights)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: FuntaColors.surfaceContainer,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                h,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: FuntaColors.onSurfaceVariant,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Material(
                            color: FuntaColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(999),
                            child: InkWell(
                              onTap: () {
                                Navigator.of(context).pop();
                                onEditTrip();
                              },
                              borderRadius: BorderRadius.circular(999),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.tune_rounded,
                                      size: 18,
                                      color: FuntaColors.primary,
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      'Edit Order',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: FuntaColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: SizedBox(
                              height: 44,
                              child: FilledButton(
                                onPressed: () => Navigator.of(context).pop(),
                                style: FilledButton.styleFrom(
                                  backgroundColor: FuntaColors.primaryContainer,
                                  foregroundColor:
                                      FuntaColors.onPrimaryContainer,
                                  shape: const StadiumBorder(),
                                ),
                                child: const Text(
                                  'Done',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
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
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _metricTile(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: FuntaColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: FuntaColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
