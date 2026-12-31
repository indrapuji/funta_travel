import 'package:material_ui/material_ui.dart';

import '../services/active_trip_progress_service.dart';
import '../theme/funta_theme.dart';
import 'common/funta_bottom_sheet.dart';
import 'common/funta_card.dart';
import 'common/funta_popup_dialog.dart';

const Color _kBudgetSafeColor = FuntaColors.emeraldInk;
const Color _kBudgetSafeBg = FuntaColors.emeraldSurface;
const Color _kChecklistAccent = FuntaColors.tealAccent;
const Color _kChecklistBg = FuntaColors.tealSurface;

/// Opens the modal bottom sheet for a trip's mode-aware prep checklist.
Future<void> showTripChecklistSheet(
  BuildContext context, {
  required String tripKey,
  required String tripName,
  required String transport,
  required String modeLabel,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _TripChecklistSheet(
      tripKey: tripKey,
      tripName: tripName,
      transport: transport,
      modeLabel: modeLabel,
    ),
  );
}

class _TripChecklistSheet extends StatefulWidget {
  final String tripKey;
  final String tripName;
  final String transport;
  final String modeLabel;

  const _TripChecklistSheet({
    required this.tripKey,
    required this.tripName,
    required this.transport,
    required this.modeLabel,
  });

  @override
  State<_TripChecklistSheet> createState() => _TripChecklistSheetState();
}

class _TripChecklistSheetState extends State<_TripChecklistSheet> {
  final TextEditingController _itemController = TextEditingController();

  @override
  void dispose() {
    _itemController.dispose();
    super.dispose();
  }

  void _addCustomItem() {
    final text = _itemController.text.trim();
    if (text.isEmpty) return;
    ActiveTripProgressService.instance.addChecklistItem(
      widget.tripKey,
      text,
      transport: widget.transport,
    );
    _itemController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final service = ActiveTripProgressService.instance;

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final items = service.checklistForTrip(
          widget.tripKey,
          transport: widget.transport,
        );
        final doneCount = items.where((i) => i.isChecked).length;
        final totalCount = items.length;
        final ratio = totalCount > 0
            ? (doneCount / totalCount).clamp(0.0, 1.0)
            : 0.0;
        final allReady = totalCount > 0 && doneCount == totalCount;

        return FuntaBottomSheetScaffold(
          title: 'Checklist Persiapan',
          subtitle: '${widget.tripName} · Mode ${widget.modeLabel}',
          maxHeightFactor: 0.85,
          headerActions: [
            if (doneCount > 0)
              TextButton(
                onPressed: () => service.resetChecklistChecks(
                  widget.tripKey,
                  transport: widget.transport,
                ),
                child: const Text(
                  'Reset',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.primary,
                  ),
                ),
              ),
          ],
          topBanner: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: allReady
                    ? _kBudgetSafeBg.withValues(alpha: 0.7)
                    : _kChecklistBg.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        allReady
                            ? 'Semua perlengkapan siap!'
                            : '$doneCount dari $totalCount item siap',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: allReady
                              ? _kBudgetSafeColor
                              : _kChecklistAccent,
                        ),
                      ),
                      Text(
                        '${(ratio * 100).round()}%',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: allReady
                              ? _kBudgetSafeColor
                              : _kChecklistAccent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 6,
                      backgroundColor: FuntaColors.surfaceContainerLowest,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        allReady ? _kBudgetSafeColor : _kChecklistAccent,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          footer: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _itemController,
                  textCapitalization: TextCapitalization.sentences,
                  onSubmitted: (_) => _addCustomItem(),
                  decoration: InputDecoration(
                    hintText: 'Tambah item persiapan...',
                    filled: true,
                    fillColor: FuntaColors.surfaceContainerLow,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: _addCustomItem,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _kChecklistAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Tambah',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          child: ListView.separated(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = items[index];
              return FuntaCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 11,
                ),
                borderRadius: 14,
                borderColor:
                    item.isChecked ? _kChecklistAccent : FuntaColors.outlineVariant,
                borderAlpha: item.isChecked ? 0.45 : 0.25,
                boxShadow: null,
                onTap: () => service.toggleChecklistItem(
                  widget.tripKey,
                  item.id,
                  transport: widget.transport,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: item.isChecked
                            ? _kChecklistAccent
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(
                          color: item.isChecked
                              ? _kChecklistAccent
                              : FuntaColors.outline,
                          width: 1.6,
                        ),
                      ),
                      child: item.isChecked
                          ? const Icon(
                              Icons.check_rounded,
                              size: 15,
                              color: Colors.white,
                            )
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item.label,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: item.isChecked
                              ? FuntaColors.outline
                              : FuntaColors.onSurface,
                          decoration: item.isChecked
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                      ),
                    ),
                    if (item.isCustom)
                      IconButton(
                        onPressed: () async {
                          final confirmed = await FuntaPopupDialog.showWarning(
                            context,
                            title: 'Delete checklist item?',
                            description:
                                '"${item.label}" will be removed from your trip preparation list.',
                            contextCard: FuntaPopupContextCard(
                              icon: Icons.checklist_rounded,
                              title: item.label,
                              subtitle: widget.tripName,
                            ),
                          );
                          if (confirmed != true || !mounted) return;
                          service.removeChecklistItem(
                            widget.tripKey,
                            item.id,
                            transport: widget.transport,
                          );
                        },
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 18,
                          color: FuntaColors.outline,
                        ),
                        tooltip: 'Delete',
                        visualDensity: VisualDensity.compact,
                      ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
