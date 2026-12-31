import 'package:material_ui/material_ui.dart';

import '../services/active_trip_progress_service.dart';
import '../theme/funta_theme.dart';
import '../utils/funta_formatters.dart';
import '../utils/funta_transport.dart';
import 'common/funta_card.dart';
import 'trip_checklist_sheet.dart';
import 'trip_expenses_sheet.dart';

const Color _kBudgetSafeColor = FuntaColors.emeraldInk;
const Color _kChecklistAccent = FuntaColors.tealAccent;
const Color _kChecklistBg = FuntaColors.tealSurface;

/// Compact two-card tool bar for active trips:
/// 1) Actual Expense Tracker (Actual vs Estimated)
/// 2) Mode-Aware Prep Checklist
class ActiveTripToolsSection extends StatelessWidget {
  final String tripName;
  final String transport;
  final bool isMulti;
  final int estimatedTotalIdr;
  final int estimatedTicketsIdr;
  final int estimatedTransportIdr;
  final int dayCount;
  final int activeDayNumber;

  const ActiveTripToolsSection({
    super.key,
    required this.tripName,
    required this.transport,
    required this.isMulti,
    required this.estimatedTotalIdr,
    required this.estimatedTicketsIdr,
    required this.estimatedTransportIdr,
    this.dayCount = 1,
    this.activeDayNumber = 1,
  });

  String get _tripKey => ActiveTripProgressService.tripToolKey(
        tripName: tripName,
        isMulti: isMulti,
      );

  String get _modeLabel => funtaTransportInfoFor(transport).labelId;

  @override
  Widget build(BuildContext context) {
    final service = ActiveTripProgressService.instance;
    final tripKey = _tripKey;

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final actualTotal = service.totalActualExpenseIdr(tripKey);
        final expensesCount = service.expensesForTrip(tripKey).length;
        final delta = estimatedTotalIdr - actualTotal;
        final isOverBudget =
            estimatedTotalIdr > 0 && actualTotal > estimatedTotalIdr;
        final spendRatio = estimatedTotalIdr > 0
            ? (actualTotal / estimatedTotalIdr).clamp(0.0, 1.0)
            : (actualTotal > 0 ? 1.0 : 0.0);

        final checklist = service.checklistForTrip(
          tripKey,
          transport: transport,
        );
        final doneCount = checklist.where((i) => i.isChecked).length;
        final totalCount = checklist.length;
        final checkRatio =
            totalCount > 0 ? (doneCount / totalCount).clamp(0.0, 1.0) : 0.0;

        final String expenseMeta;
        final Color expenseAccent;
        if (actualTotal == 0) {
          expenseMeta = 'Belum ada catatan';
          expenseAccent = FuntaColors.onSurfaceVariant;
        } else if (estimatedTotalIdr <= 0) {
          expenseMeta = '$expensesCount catatan';
          expenseAccent = FuntaColors.primary;
        } else if (isOverBudget) {
          expenseMeta =
              'Over ${FuntaFormatters.formatRupiah(delta.abs(), freeLabel: 'Rp 0')}';
          expenseAccent = FuntaColors.error;
        } else {
          expenseMeta =
              'Sisa ${FuntaFormatters.formatRupiah(delta, freeLabel: 'Rp 0')}';
          expenseAccent = _kBudgetSafeColor;
        }

        return Row(
          children: [
            Expanded(
              child: _SummaryToolCard(
                icon: Icons.receipt_long_rounded,
                iconBg: isOverBudget
                    ? FuntaColors.errorContainer
                    : FuntaColors.primaryFixed,
                iconColor: isOverBudget
                    ? FuntaColors.error
                    : FuntaColors.primary,
                title: 'Pengeluaran',
                valueText: FuntaFormatters.formatRupiah(
                  actualTotal,
                  freeLabel: 'Rp 0',
                ),
                metaText: expenseMeta,
                metaColor: expenseAccent,
                progressRatio: spendRatio,
                progressColor: isOverBudget
                    ? FuntaColors.error
                    : FuntaColors.primary,
                onTap: () => showTripExpensesSheet(
                  context,
                  tripKey: tripKey,
                  tripName: tripName,
                  estimatedTotalIdr: estimatedTotalIdr,
                  estimatedTicketsIdr: estimatedTicketsIdr,
                  estimatedTransportIdr: estimatedTransportIdr,
                  dayCount: dayCount,
                  initialDayNumber: activeDayNumber,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SummaryToolCard(
                icon: Icons.checklist_rounded,
                iconBg: _kChecklistBg,
                iconColor: _kChecklistAccent,
                title: 'Checklist',
                valueText: '$doneCount/$totalCount siap',
                metaText: 'Mode $_modeLabel',
                metaColor: _kChecklistAccent,
                progressRatio: checkRatio,
                progressColor: _kChecklistAccent,
                onTap: () => showTripChecklistSheet(
                  context,
                  tripKey: tripKey,
                  tripName: tripName,
                  transport: transport,
                  modeLabel: _modeLabel,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SummaryToolCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String valueText;
  final String metaText;
  final Color metaColor;
  final double progressRatio;
  final Color progressColor;
  final VoidCallback onTap;

  const _SummaryToolCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.valueText,
    required this.metaText,
    required this.metaColor,
    required this.progressRatio,
    required this.progressColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return FuntaCard(
      padding: const EdgeInsets.all(13),
      borderRadius: 20,
      borderAlpha: 0.28,
      boxShadow: FuntaShadows.soft,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 17, color: iconColor),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onSurface,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 16,
                color: FuntaColors.outline,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            valueText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: FuntaColors.onSurface,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            metaText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: metaColor,
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progressRatio,
              minHeight: 5,
              backgroundColor: FuntaColors.surfaceContainer,
              valueColor: AlwaysStoppedAnimation<Color>(progressColor),
            ),
          ),
        ],
      ),
    );
  }
}
