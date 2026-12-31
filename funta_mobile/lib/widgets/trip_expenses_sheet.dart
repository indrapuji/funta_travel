import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../services/active_trip_progress_service.dart';
import '../theme/funta_theme.dart';
import '../utils/funta_formatters.dart';
import 'common/funta_bottom_sheet.dart';
import 'common/funta_card.dart';
import 'common/funta_popup_dialog.dart';

const Color _kBudgetSafeColor = FuntaColors.emeraldInk;
const Color _kChecklistBg = FuntaColors.tealSurface;

/// Opens the modal bottom sheet for recording and reviewing actual trip expenses.
Future<void> showTripExpensesSheet(
  BuildContext context, {
  required String tripKey,
  required String tripName,
  required int estimatedTotalIdr,
  required int estimatedTicketsIdr,
  required int estimatedTransportIdr,
  int dayCount = 1,
  int initialDayNumber = 1,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _TripExpensesSheet(
      tripKey: tripKey,
      tripName: tripName,
      estimatedTotalIdr: estimatedTotalIdr,
      estimatedTicketsIdr: estimatedTicketsIdr,
      estimatedTransportIdr: estimatedTransportIdr,
      dayCount: dayCount,
      initialDayNumber: initialDayNumber,
    ),
  );
}

class _TripExpensesSheet extends StatefulWidget {
  final String tripKey;
  final String tripName;
  final int estimatedTotalIdr;
  final int estimatedTicketsIdr;
  final int estimatedTransportIdr;
  final int dayCount;
  final int initialDayNumber;

  const _TripExpensesSheet({
    required this.tripKey,
    required this.tripName,
    required this.estimatedTotalIdr,
    required this.estimatedTicketsIdr,
    required this.estimatedTransportIdr,
    required this.dayCount,
    required this.initialDayNumber,
  });

  @override
  State<_TripExpensesSheet> createState() => _TripExpensesSheetState();
}

class _TripExpensesSheetState extends State<_TripExpensesSheet> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  TripExpenseCategory _selectedCategory = TripExpenseCategory.tickets;
  late int _selectedDay;
  String? _amountError;

  @override
  void initState() {
    super.initState();
    _selectedDay = widget.initialDayNumber.clamp(
      1,
      widget.dayCount > 0 ? widget.dayCount : 1,
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  IconData _categoryIcon(TripExpenseCategory category) => switch (category) {
        TripExpenseCategory.tickets => Icons.confirmation_number_rounded,
        TripExpenseCategory.food => Icons.restaurant_rounded,
        TripExpenseCategory.transport => Icons.directions_car_rounded,
        TripExpenseCategory.other => Icons.shopping_bag_rounded,
      };

  Color _categoryColor(TripExpenseCategory category) => switch (category) {
        TripExpenseCategory.tickets => FuntaColors.primary,
        TripExpenseCategory.food => FuntaColors.tertiaryContainer,
        TripExpenseCategory.transport => FuntaColors.tealAccent,
        TripExpenseCategory.other => FuntaColors.secondary,
      };

  Color _categoryBg(TripExpenseCategory category) => switch (category) {
        TripExpenseCategory.tickets => FuntaColors.primaryFixed,
        TripExpenseCategory.food => FuntaColors.tertiaryFixed,
        TripExpenseCategory.transport => _kChecklistBg,
        TripExpenseCategory.other => FuntaColors.surfaceContainer,
      };

  void _saveExpense() {
    final digits = _amountController.text.replaceAll(RegExp(r'[^\d]'), '');
    final amount = int.tryParse(digits) ?? 0;
    if (amount <= 0) {
      setState(() => _amountError = 'Masukkan nominal lebih dari Rp 0');
      return;
    }

    final now = DateTime.now();
    ActiveTripProgressService.instance.addTripExpense(
      widget.tripKey,
      TripExpenseEntry(
        id: 'exp_${now.microsecondsSinceEpoch}',
        category: _selectedCategory,
        amountIdr: amount,
        note: _noteController.text.trim(),
        dayNumber: widget.dayCount > 1 ? _selectedDay : null,
        createdAtMs: now.millisecondsSinceEpoch,
      ),
    );
    FocusScope.of(context).unfocus();
    setState(() {
      _amountError = null;
      _amountController.clear();
      _noteController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final service = ActiveTripProgressService.instance;

    return FuntaBottomSheetScaffold(
      title: 'Pengeluaran Aktual',
      subtitle: widget.tripName,
      child: ListenableBuilder(
        listenable: service,
        builder: (context, _) {
          final entries = service.expensesForTrip(widget.tripKey);
          final actualTotal = service.totalActualExpenseIdr(widget.tripKey);
          final byCategory = service.actualExpenseByCategory(widget.tripKey);
          final delta = widget.estimatedTotalIdr - actualTotal;
          final isOver = widget.estimatedTotalIdr > 0 &&
              actualTotal > widget.estimatedTotalIdr;
          final ratio = widget.estimatedTotalIdr > 0
              ? (actualTotal / widget.estimatedTotalIdr).clamp(0.0, 1.0)
              : (actualTotal > 0 ? 1.0 : 0.0);

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FuntaCard(
                  borderRadius: 20,
                  borderAlpha: 0.3,
                  boxShadow: null,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _ComparisonStat(
                              label: 'Estimasi',
                              value: FuntaFormatters.formatRupiah(
                                widget.estimatedTotalIdr,
                                freeLabel: 'Rp 0',
                              ),
                              valueColor: FuntaColors.onSurface,
                            ),
                          ),
                          Expanded(
                            child: _ComparisonStat(
                              label: 'Aktual',
                              value: FuntaFormatters.formatRupiah(
                                actualTotal,
                                freeLabel: 'Rp 0',
                              ),
                              valueColor: isOver
                                  ? FuntaColors.error
                                  : FuntaColors.primary,
                            ),
                          ),
                          Expanded(
                            child: _ComparisonStat(
                              label: isOver ? 'Melebihi' : 'Sisa',
                              value: FuntaFormatters.formatRupiah(
                                delta.abs(),
                                freeLabel: 'Rp 0',
                              ),
                              valueColor: isOver
                                  ? FuntaColors.error
                                  : _kBudgetSafeColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: ratio,
                          minHeight: 7,
                          backgroundColor: FuntaColors.surfaceContainer,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            isOver ? FuntaColors.error : _kBudgetSafeColor,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final cat in TripExpenseCategory.values)
                            _CategoryMiniTotal(
                              label: cat.label,
                              amountIdr: byCategory[cat] ?? 0,
                              estimatedHintIdr: switch (cat) {
                                TripExpenseCategory.tickets =>
                                  widget.estimatedTicketsIdr,
                                TripExpenseCategory.transport =>
                                  widget.estimatedTransportIdr,
                                _ => 0,
                              },
                              color: _categoryColor(cat),
                              bg: _categoryBg(cat),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                FuntaCard(
                  borderRadius: 20,
                  borderAlpha: 0.3,
                  boxShadow: null,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Catat Pengeluaran Baru',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final cat in TripExpenseCategory.values)
                            ChoiceChip(
                              selected: _selectedCategory == cat,
                              onSelected: (_) =>
                                  setState(() => _selectedCategory = cat),
                              avatar: Icon(
                                _categoryIcon(cat),
                                size: 16,
                                color: _selectedCategory == cat
                                    ? FuntaColors.onPrimary
                                    : _categoryColor(cat),
                              ),
                              label: Text(
                                cat.label,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: _selectedCategory == cat
                                      ? FuntaColors.onPrimary
                                      : FuntaColors.onSurface,
                                ),
                              ),
                              selectedColor: FuntaColors.primary,
                              backgroundColor: FuntaColors.surfaceContainerLow,
                              side: BorderSide.none,
                              showCheckmark: false,
                              shape: const StadiumBorder(),
                            ),
                        ],
                      ),
                      if (widget.dayCount > 1) ...[
                        const SizedBox(height: 10),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              const Text(
                                'Hari:',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: FuntaColors.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(width: 8),
                              for (int d = 1; d <= widget.dayCount; d++)
                                Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: ChoiceChip(
                                    label: Text(
                                      'Hari $d',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: _selectedDay == d
                                            ? FuntaColors.primary
                                            : FuntaColors.onSurfaceVariant,
                                      ),
                                    ),
                                    selected: _selectedDay == d,
                                    onSelected: (_) =>
                                        setState(() => _selectedDay = d),
                                    selectedColor: FuntaColors.primaryFixed,
                                    backgroundColor:
                                        FuntaColors.surfaceContainerLow,
                                    side: BorderSide.none,
                                    showCheckmark: false,
                                    shape: const StadiumBorder(),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      TextField(
                        controller: _amountController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        onChanged: (_) {
                          if (_amountError != null) {
                            setState(() => _amountError = null);
                          }
                        },
                        decoration: InputDecoration(
                          labelText: 'Nominal (Rp)',
                          hintText: 'Contoh: 50000',
                          prefixText: 'Rp ',
                          errorText: _amountError,
                          filled: true,
                          fillColor: FuntaColors.surfaceContainerLow,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _noteController,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          labelText: 'Catatan (opsional)',
                          hintText: 'Misal: Tiket Monas, kopi, parkir',
                          filled: true,
                          fillColor: FuntaColors.surfaceContainerLow,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: _saveExpense,
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text(
                          'Simpan Pengeluaran',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: FuntaColors.primary,
                          foregroundColor: FuntaColors.onPrimary,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: const StadiumBorder(),
                          elevation: 0,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Riwayat Pengeluaran',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.onSurface,
                      ),
                    ),
                    Text(
                      '${entries.length} item',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: FuntaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (entries.isEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 22,
                    ),
                    decoration: BoxDecoration(
                      color: FuntaColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.receipt_long_outlined,
                          size: 28,
                          color: FuntaColors.outline,
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Belum ada pengeluaran tercatat.\nMulai catat tiket, makan, atau parkir di atas.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: FuntaColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  for (final entry in entries) ...[
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: FuntaCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        borderRadius: 16,
                        boxShadow: null,
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: _categoryBg(entry.category),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                _categoryIcon(entry.category),
                                size: 18,
                                color: _categoryColor(entry.category),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    entry.note.isNotEmpty
                                        ? entry.note
                                        : entry.category.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: FuntaColors.onSurface,
                                    ),
                                  ),
                                  Text(
                                    [
                                      entry.category.label,
                                      if (entry.dayNumber != null)
                                        'Hari ${entry.dayNumber}',
                                      FuntaFormatters.formatClockFromMs(
                                        entry.createdAtMs,
                                      ),
                                    ].join(' · '),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: FuntaColors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              FuntaFormatters.formatRupiah(
                                entry.amountIdr,
                                freeLabel: 'Rp 0',
                              ),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: FuntaColors.onSurface,
                              ),
                            ),
                            IconButton(
                              onPressed: () async {
                                final titleLabel = entry.note.isNotEmpty
                                    ? entry.note
                                    : entry.category.label;
                                final amountLabel = FuntaFormatters.formatRupiah(
                                  entry.amountIdr,
                                  freeLabel: 'Rp 0',
                                );
                                final confirmed =
                                    await FuntaPopupDialog.showWarning(
                                  context,
                                  title: 'Delete expense entry?',
                                  description:
                                      '"$titleLabel" ($amountLabel) will be removed from your trip summary.',
                                  contextCard: FuntaPopupContextCard(
                                    icon: _categoryIcon(entry.category),
                                    title: titleLabel,
                                    subtitle: entry.dayNumber != null
                                        ? '${entry.category.label} · Day ${entry.dayNumber}'
                                        : entry.category.label,
                                    pillText: amountLabel,
                                  ),
                                );
                                if (confirmed != true || !mounted) return;
                                service.removeTripExpense(
                                  widget.tripKey,
                                  entry.id,
                                );
                              },
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 19,
                                color: FuntaColors.outline,
                              ),
                              tooltip: 'Delete',
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ComparisonStat extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _ComparisonStat({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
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
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

class _CategoryMiniTotal extends StatelessWidget {
  final String label;
  final int amountIdr;
  final int estimatedHintIdr;
  final Color color;
  final Color bg;

  const _CategoryMiniTotal({
    required this.label,
    required this.amountIdr,
    required this.estimatedHintIdr,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            FuntaFormatters.formatRupiah(amountIdr, freeLabel: 'Rp 0'),
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: FuntaColors.onSurface,
            ),
          ),
          if (estimatedHintIdr > 0)
            Text(
              'est. ${FuntaFormatters.formatRupiah(estimatedHintIdr, freeLabel: 'Rp 0')}',
              style: const TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w500,
                color: FuntaColors.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}
