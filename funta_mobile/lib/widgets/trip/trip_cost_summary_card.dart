import 'package:material_ui/material_ui.dart';

import '../../theme/funta_theme.dart';
import '../../utils/funta_formatters.dart';
import '../common/funta_card.dart';

/// Shared estimated trip cost breakdown card used in Active Single-Day & Multi-Day trips.
class TripCostSummaryCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final int totalIdr;
  final String totalCaption;
  final int ticketsIdr;
  final int transportIdr;
  final String transportLabel;
  final IconData transportIcon;
  final Widget? customTransportIcon;
  final int? grandTotalIdr;
  final String? grandTotalLabel;

  const TripCostSummaryCard({
    super.key,
    this.title = 'Estimated Trip Cost',
    required this.subtitle,
    required this.totalIdr,
    required this.totalCaption,
    required this.ticketsIdr,
    required this.transportIdr,
    required this.transportLabel,
    required this.transportIcon,
    this.customTransportIcon,
    this.grandTotalIdr,
    this.grandTotalLabel,
  });

  @override
  Widget build(BuildContext context) {
    return FuntaCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: FuntaColors.primaryFixed,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_rounded,
                  size: 19,
                  color: FuntaColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: FuntaColors.onSurface,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    FuntaFormatters.formatRupiah(totalIdr),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: FuntaColors.primary,
                    ),
                  ),
                  Text(
                    totalCaption,
                    style: const TextStyle(
                      fontSize: 10,
                      letterSpacing: 0.3,
                      fontWeight: FontWeight.w700,
                      color: FuntaColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _CostMiniTile(
                  icon: Icons.confirmation_number_outlined,
                  label: 'Tickets',
                  amount: FuntaFormatters.formatRupiah(ticketsIdr),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _CostMiniTile(
                  icon: transportIcon,
                  customIcon: customTransportIcon,
                  label: transportLabel,
                  amount: FuntaFormatters.formatRupiah(transportIdr),
                ),
              ),
            ],
          ),
          if (grandTotalIdr != null && grandTotalLabel != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: FuntaColors.primaryFixed.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: FuntaColors.primary.withValues(alpha: 0.15),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      grandTotalLabel!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.onPrimaryFixedVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    FuntaFormatters.formatRupiah(grandTotalIdr!),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: FuntaColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CostMiniTile extends StatelessWidget {
  final IconData icon;
  final Widget? customIcon;
  final String label;
  final String amount;

  const _CostMiniTile({
    required this.icon,
    this.customIcon,
    required this.label,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          customIcon ??
              Icon(
                icon,
                size: 16,
                color: FuntaColors.primary,
              ),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                Text(
                  amount,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: FuntaColors.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
