import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/active_trip_progress_service.dart';
import '../theme/funta_theme.dart';
import '../utils/funta_formatters.dart';
import 'common/funta_bottom_sheet.dart';

class ShareItineraryStop {
  final String name;
  final String area;
  final String timeRange;
  final String costLabel;

  const ShareItineraryStop({
    required this.name,
    this.area = '',
    this.timeRange = '',
    this.costLabel = '',
  });
}

class ShareItineraryDay {
  final int dayNumber;
  final String theme;
  final String distLabel;
  final List<ShareItineraryStop> stops;

  const ShareItineraryDay({
    required this.dayNumber,
    this.theme = '',
    this.distLabel = '',
    required this.stops,
  });
}

Future<void> showItineraryShareSheet(
  BuildContext context, {
  required String tripName,
  required String hotel,
  required String transport,
  required bool isMulti,
  required String totalDistanceLabel,
  required int estimatedTicketsIdr,
  required int estimatedTransportIdr,
  required List<ShareItineraryDay> days,
  String departureTime = '',
  String returnTime = '',
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _ItineraryShareSheet(
      tripName: tripName,
      hotel: hotel,
      transport: transport,
      isMulti: isMulti,
      totalDistanceLabel: totalDistanceLabel,
      estimatedTicketsIdr: estimatedTicketsIdr,
      estimatedTransportIdr: estimatedTransportIdr,
      days: days,
      departureTime: departureTime,
      returnTime: returnTime,
    ),
  );
}

class _ItineraryShareSheet extends StatefulWidget {
  final String tripName;
  final String hotel;
  final String transport;
  final bool isMulti;
  final String totalDistanceLabel;
  final int estimatedTicketsIdr;
  final int estimatedTransportIdr;
  final List<ShareItineraryDay> days;
  final String departureTime;
  final String returnTime;

  const _ItineraryShareSheet({
    required this.tripName,
    required this.hotel,
    required this.transport,
    required this.isMulti,
    required this.totalDistanceLabel,
    required this.estimatedTicketsIdr,
    required this.estimatedTransportIdr,
    required this.days,
    required this.departureTime,
    required this.returnTime,
  });

  @override
  State<_ItineraryShareSheet> createState() => _ItineraryShareSheetState();
}

class _ItineraryShareSheetState extends State<_ItineraryShareSheet> {
  bool _includeSchedule = true;
  bool _includeEstimate = true;
  bool _includeExpenses = true;
  bool _includeJournal = true;
  String? _statusMessage;
  bool _isErrorStatus = false;

  String get _tripKey => ActiveTripProgressService.tripToolKey(
        tripName: widget.tripName,
        isMulti: widget.isMulti,
      );

  String _buildSummaryText() {
    final service = ActiveTripProgressService.instance;
    final expenses = service.expensesForTrip(_tripKey);
    final actualTotal = service.totalActualExpenseIdr(_tripKey);
    final journals = service.journalsForTrip(_tripKey);
    final estTotal = widget.estimatedTicketsIdr + widget.estimatedTransportIdr;

    final buf = StringBuffer();
    buf.writeln('✨ ${widget.tripName} — Ringkasan Trip Funta');
    buf.writeln('━━━━━━━━━━━━━━━━━━━━');
    if (widget.hotel.trim().isNotEmpty) {
      buf.writeln('📍 Titik Awal/Kembali: ${widget.hotel.trim()}');
    }
    buf.writeln('🚗 Transportasi: ${widget.transport}');
    if (widget.totalDistanceLabel.trim().isNotEmpty) {
      buf.writeln('🗺️ Total Jarak Loop: ${widget.totalDistanceLabel}');
    }
    if (widget.departureTime.isNotEmpty) {
      final range = widget.returnTime.isNotEmpty
          ? '${widget.departureTime} – ${widget.returnTime}'
          : widget.departureTime;
      buf.writeln('⏰ Jam: $range');
    }

    if (_includeSchedule && widget.days.isNotEmpty) {
      buf.writeln();
      buf.writeln('📅 Jadwal & Rute');
      for (final day in widget.days) {
        if (widget.days.length > 1 || widget.isMulti) {
          final header = StringBuffer('Hari ${day.dayNumber}');
          if (day.theme.trim().isNotEmpty) header.write(' — ${day.theme.trim()}');
          if (day.distLabel.trim().isNotEmpty) {
            header.write(' (${day.distLabel.trim()})');
          }
          buf.writeln('\n$header');
        }
        for (int i = 0; i < day.stops.length; i++) {
          final s = day.stops[i];
          final parts = <String>[
            '${i + 1}. ${s.name}',
            if (s.area.trim().isNotEmpty) s.area.trim(),
          ];
          buf.write(parts.join(' · '));
          if (s.timeRange.trim().isNotEmpty) {
            buf.write(' [${s.timeRange.trim()}]');
          }
          if (s.costLabel.trim().isNotEmpty) {
            buf.write(' (${s.costLabel.trim()})');
          }
          buf.writeln();
        }
      }
    }

    if (_includeEstimate && estTotal > 0) {
      buf.writeln();
      buf.writeln('💰 Estimasi Biaya');
      if (widget.estimatedTicketsIdr > 0) {
        buf.writeln(
          '- Tiket masuk: ${FuntaFormatters.formatRupiah(widget.estimatedTicketsIdr, freeLabel: 'Rp 0')}',
        );
      }
      if (widget.estimatedTransportIdr > 0) {
        buf.writeln(
          '- Transport/Parkir: ${FuntaFormatters.formatRupiah(widget.estimatedTransportIdr, freeLabel: 'Rp 0')}',
        );
      }
      buf.writeln(
        '- Total estimasi: ${FuntaFormatters.formatRupiah(estTotal, freeLabel: 'Rp 0')}',
      );
    }

    if (_includeExpenses && expenses.isNotEmpty) {
      buf.writeln();
      buf.writeln('🧾 Realisasi Pengeluaran Aktual');
      for (final exp in expenses) {
        final note = exp.note.trim().isNotEmpty ? exp.note.trim() : exp.category.label;
        final dayPart = exp.dayNumber != null ? ' (Hari ${exp.dayNumber})' : '';
        buf.writeln(
          '- $note$dayPart: ${FuntaFormatters.formatRupiah(exp.amountIdr, freeLabel: 'Rp 0')}',
        );
      }
      buf.writeln(
        '- Total aktual: ${FuntaFormatters.formatRupiah(actualTotal, freeLabel: 'Rp 0')}',
      );
      if (estTotal > 0) {
        final diff = estTotal - actualTotal;
        buf.writeln(
          diff >= 0
              ? '- Selisih: Hemat ${FuntaFormatters.formatRupiah(diff, freeLabel: 'Rp 0')}'
              : '- Selisih: Over budget ${FuntaFormatters.formatRupiah(diff.abs(), freeLabel: 'Rp 0')}',
        );
      }
    }

    if (_includeJournal && journals.isNotEmpty) {
      buf.writeln();
      buf.writeln('📖 Jurnal & Rating');
      for (final j in journals) {
        final meta = <String>[
          if (j.dayNumber != null) 'Hari ${j.dayNumber}',
          if (j.rating > 0) '★ ${j.rating}/5',
          if (j.moodTag.trim().isNotEmpty) j.moodTag.trim(),
        ];
        final metaSuffix = meta.isNotEmpty ? ' (${meta.join(' · ')})' : '';
        buf.writeln('- ${j.stopName}$metaSuffix');
        if (j.note.trim().isNotEmpty) {
          buf.writeln('  "${j.note.trim()}"');
        }
      }
    }

    buf.writeln();
    buf.write('Dibuat dengan Funta Smart Loop 🧭');
    return buf.toString();
  }

  Future<void> _copyText(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    setState(() {
      _statusMessage = 'Ringkasan itinerary berhasil disalin! Siap ditempel ke WhatsApp atau catatan.';
      _isErrorStatus = false;
    });
  }

  Future<void> _shareEmail(String text) async {
    final uri = Uri(
      scheme: 'mailto',
      queryParameters: {
        'subject': 'Itinerary Funta: ${widget.tripName}',
        'body': text,
      },
    );
    try {
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!mounted) return;
      if (launched) {
        setState(() {
          _statusMessage = 'Membuka aplikasi email untuk membagikan itinerary.';
          _isErrorStatus = false;
        });
      } else {
        setState(() {
          _statusMessage = 'Aplikasi email tidak tersedia. Gunakan tombol Salin Teks.';
          _isErrorStatus = true;
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _statusMessage = 'Tidak bisa membuka email. Gunakan tombol Salin Teks.';
        _isErrorStatus = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = ActiveTripProgressService.instance;

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final hasExpenses = service.expensesForTrip(_tripKey).isNotEmpty;
        final hasJournals = service.journalsForTrip(_tripKey).isNotEmpty;
        final estTotal =
            widget.estimatedTicketsIdr + widget.estimatedTransportIdr;
        final previewText = _buildSummaryText();

        return FuntaBottomSheetScaffold(
          title: 'Bagikan Itinerary',
          subtitle: widget.tripName,
          footer: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _shareEmail(previewText),
                  icon: const Icon(Icons.mail_outline_rounded, size: 18),
                  label: const Text(
                    'Email',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: FuntaColors.primary,
                    side: const BorderSide(color: FuntaColors.primary),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: const StadiumBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: () => _copyText(previewText),
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: const Text(
                    'Salin Teks',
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
              ),
            ],
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Sertakan di Ringkasan',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _ToggleFilterChip(
                      label: 'Jadwal & Rute',
                      selected: _includeSchedule,
                      onTap: () => setState(
                        () => _includeSchedule = !_includeSchedule,
                      ),
                    ),
                    if (estTotal > 0)
                      _ToggleFilterChip(
                        label: 'Estimasi Biaya',
                        selected: _includeEstimate,
                        onTap: () => setState(
                          () => _includeEstimate = !_includeEstimate,
                        ),
                      ),
                    if (hasExpenses)
                      _ToggleFilterChip(
                        label: 'Pengeluaran Aktual',
                        selected: _includeExpenses,
                        onTap: () => setState(
                          () => _includeExpenses = !_includeExpenses,
                        ),
                      ),
                    if (hasJournals)
                      _ToggleFilterChip(
                        label: 'Jurnal & Rating',
                        selected: _includeJournal,
                        onTap: () => setState(
                          () => _includeJournal = !_includeJournal,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: FuntaColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color:
                          FuntaColors.outlineVariant.withValues(alpha: 0.35),
                    ),
                  ),
                  child: SelectableText(
                    previewText,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.45,
                      color: FuntaColors.onSurface,
                    ),
                  ),
                ),
                if (_statusMessage != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: _isErrorStatus
                          ? FuntaColors.errorContainer
                          : FuntaColors.emeraldSurface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _statusMessage!,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: _isErrorStatus
                            ? FuntaColors.error
                            : FuntaColors.emeraldInk,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ToggleFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ToggleFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: selected
              ? FuntaColors.onPrimary
              : FuntaColors.onSurfaceVariant,
        ),
      ),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: FuntaColors.primary,
      backgroundColor: FuntaColors.surfaceContainerLow,
      side: BorderSide.none,
      showCheckmark: true,
      checkmarkColor: FuntaColors.onPrimary,
      shape: const StadiumBorder(),
    );
  }
}
