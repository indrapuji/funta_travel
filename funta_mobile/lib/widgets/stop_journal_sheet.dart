import 'package:material_ui/material_ui.dart';

import '../services/active_trip_progress_service.dart';
import '../theme/funta_theme.dart';
import 'common/funta_bottom_sheet.dart';
import 'common/funta_card.dart';
import 'common/funta_popup_dialog.dart';
import 'funta_smart_image.dart';

const List<String> _kJournalMoodTags = [
  'Favorit',
  'Spot Foto',
  'Kuliner Enak',
  'Tenang',
  'Ramai',
  'Wajib Balik',
];

const Color _kJournalAmber = FuntaColors.amberInk;
const Color _kJournalAmberBg = FuntaColors.amberSurface;

/// Opens the modal bottom sheet to write or edit a stop's journal note,
/// personal star rating, memory tag, and optional memory photo link.
Future<void> showStopJournalSheet(
  BuildContext context, {
  required String tripKey,
  required String stopKey,
  required String stopName,
  String area = '',
  String imageAsset = '',
  int? dayNumber,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _StopJournalSheet(
      tripKey: tripKey,
      stopKey: stopKey,
      stopName: stopName,
      area: area,
      imageAsset: imageAsset,
      dayNumber: dayNumber,
    ),
  );
}

/// Compact pill button for stop check-in cards in Active Trip screens.
class StopJournalButton extends StatelessWidget {
  final String tripKey;
  final String stopKey;
  final String stopName;
  final String area;
  final String imageAsset;
  final int? dayNumber;

  const StopJournalButton({
    super.key,
    required this.tripKey,
    required this.stopKey,
    required this.stopName,
    this.area = '',
    this.imageAsset = '',
    this.dayNumber,
  });

  @override
  Widget build(BuildContext context) {
    final service = ActiveTripProgressService.instance;
    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final entry = service.journalForStop(tripKey, stopKey);
        final hasJournal = entry != null;
        final label = hasJournal
            ? (entry.rating > 0 ? '★ ${entry.rating} · Jurnal' : 'Jurnal')
            : 'Catatan';

        return Material(
          color: hasJournal ? _kJournalAmberBg : FuntaColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(999),
          child: InkWell(
            onTap: () => showStopJournalSheet(
              context,
              tripKey: tripKey,
              stopKey: stopKey,
              stopName: stopName,
              area: area,
              imageAsset: imageAsset,
              dayNumber: dayNumber,
            ),
            borderRadius: BorderRadius.circular(999),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 11,
                vertical: 6,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    hasJournal
                        ? Icons.auto_stories_rounded
                        : Icons.edit_note_rounded,
                    size: 14,
                    color: hasJournal ? _kJournalAmber : FuntaColors.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: hasJournal
                          ? _kJournalAmber
                          : FuntaColors.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StopJournalSheet extends StatefulWidget {
  final String tripKey;
  final String stopKey;
  final String stopName;
  final String area;
  final String imageAsset;
  final int? dayNumber;

  const _StopJournalSheet({
    required this.tripKey,
    required this.stopKey,
    required this.stopName,
    required this.area,
    required this.imageAsset,
    required this.dayNumber,
  });

  @override
  State<_StopJournalSheet> createState() => _StopJournalSheetState();
}

class _StopJournalSheetState extends State<_StopJournalSheet> {
  late final TextEditingController _noteController;
  late final TextEditingController _photoUrlController;
  late int _rating;
  late String _selectedMood;
  late bool _hasExisting;

  @override
  void initState() {
    super.initState();
    final existing = ActiveTripProgressService.instance.journalForStop(
      widget.tripKey,
      widget.stopKey,
    );
    _hasExisting = existing != null;
    _noteController = TextEditingController(text: existing?.note ?? '');
    _photoUrlController =
        TextEditingController(text: existing?.memoryPhotoUrl ?? '');
    _rating = existing?.rating ?? 0;
    _selectedMood = existing?.moodTag ?? '';
  }

  @override
  void dispose() {
    _noteController.dispose();
    _photoUrlController.dispose();
    super.dispose();
  }

  String get _previewImage {
    final url = _photoUrlController.text.trim();
    if (url.isNotEmpty) return url;
    return widget.imageAsset.trim();
  }

  void _save() {
    final entry = StopJournalEntry(
      stopKey: widget.stopKey,
      stopName: widget.stopName,
      area: widget.area,
      imageAsset: widget.imageAsset,
      memoryPhotoUrl: _photoUrlController.text.trim(),
      dayNumber: widget.dayNumber,
      rating: _rating,
      moodTag: _selectedMood,
      note: _noteController.text.trim(),
      updatedAtMs: DateTime.now().millisecondsSinceEpoch,
    );
    ActiveTripProgressService.instance.saveStopJournal(widget.tripKey, entry);
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final confirmed = await FuntaPopupDialog.showWarning(
      context,
      title: 'Delete memory journal?',
      description:
          'Your note, rating, and memory photo for ${widget.stopName} will be permanently deleted.',
      contextCard: FuntaPopupContextCard(
        icon: Icons.auto_stories_rounded,
        title: widget.stopName,
        subtitle: widget.dayNumber != null
            ? 'Day ${widget.dayNumber} · Stop Journal'
            : 'Stop Journal',
      ),
    );
    if (confirmed != true || !mounted) return;
    ActiveTripProgressService.instance.removeStopJournal(
      widget.tripKey,
      widget.stopKey,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final preview = _previewImage;

    return FuntaBottomSheetScaffold(
      title: 'Jurnal & Kenangan Stop',
      subtitle: [
        if (widget.dayNumber != null) 'Hari ${widget.dayNumber}',
        widget.stopName,
      ].join(' · '),
      headerActions: [
        if (_hasExisting)
          IconButton(
            onPressed: _delete,
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: FuntaColors.error,
            ),
            tooltip: 'Delete journal',
          ),
      ],
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
                    if (preview.isNotEmpty) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: AspectRatio(
                          aspectRatio: 16 / 8,
                          child: FuntaSmartImage(
                            preview,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: FuntaColors.surfaceContainer,
                              child: const Center(
                                child: Icon(
                                  Icons.photo_outlined,
                                  size: 32,
                                  color: FuntaColors.outline,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],

                    // Star Rating
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: FuntaColors.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: FuntaColors.outlineVariant
                              .withValues(alpha: 0.28),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Rating Pribadi',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: FuntaColors.onSurface,
                                ),
                              ),
                              if (_rating > 0)
                                Text(
                                  '$_rating / 5',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: _kJournalAmber,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              for (int star = 1; star <= 5; star++)
                                IconButton(
                                  onPressed: () {
                                    setState(() {
                                      _rating = _rating == star ? 0 : star;
                                    });
                                  },
                                  icon: Icon(
                                    star <= _rating
                                        ? Icons.star_rounded
                                        : Icons.star_outline_rounded,
                                    size: 32,
                                    color: star <= _rating
                                        ? FuntaColors.amberBorder
                                        : FuntaColors.outlineVariant,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Mood Tag
                    const Text(
                      'Kesan Singkat',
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
                        for (final tag in _kJournalMoodTags)
                          ChoiceChip(
                            label: Text(
                              tag,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: _selectedMood == tag
                                    ? _kJournalAmber
                                    : FuntaColors.onSurfaceVariant,
                              ),
                            ),
                            selected: _selectedMood == tag,
                            onSelected: (_) {
                              setState(() {
                                _selectedMood =
                                    _selectedMood == tag ? '' : tag;
                              });
                            },
                            selectedColor: _kJournalAmberBg,
                            backgroundColor: FuntaColors.surfaceContainerLow,
                            side: BorderSide.none,
                            showCheckmark: false,
                            shape: const StadiumBorder(),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Note
                    TextField(
                      controller: _noteController,
                      maxLines: 4,
                      minLines: 3,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        labelText: 'Catatan Kenangan',
                        hintText:
                            'Tulis momen seru, menu favorit, atau tips buat kunjungan berikutnya...',
                        alignLabelWithHint: true,
                        filled: true,
                        fillColor: FuntaColors.surfaceContainerLowest,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: FuntaColors.outlineVariant
                                .withValues(alpha: 0.35),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: FuntaColors.outlineVariant
                                .withValues(alpha: 0.35),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                            color: FuntaColors.primary,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Optional Photo URL
                    TextField(
                      controller: _photoUrlController,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: 'Link Foto Kenangan (opsional)',
                        hintText: 'https://... (kosongkan untuk pakai foto stop)',
                        prefixIcon: const Icon(
                          Icons.add_photo_alternate_outlined,
                          color: FuntaColors.primary,
                        ),
                        filled: true,
                        fillColor: FuntaColors.surfaceContainerLowest,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: FuntaColors.outlineVariant
                                .withValues(alpha: 0.35),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: FuntaColors.outlineVariant
                                .withValues(alpha: 0.35),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                            color: FuntaColors.primary,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    ElevatedButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.bookmark_added_rounded, size: 18),
                      label: const Text(
                        'Simpan Jurnal',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: FuntaColors.primary,
                        foregroundColor: FuntaColors.onPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: const StadiumBorder(),
                        elevation: 0,
                      ),
                    ),
          ],
        ),
      ),
    );
  }
}

/// Recap section displaying saved stop journal notes, tags, ratings,
/// and memory photos on Trip Completed screens.
class TripJournalRecapSection extends StatelessWidget {
  final String tripName;
  final bool isMulti;

  const TripJournalRecapSection({
    super.key,
    required this.tripName,
    required this.isMulti,
  });

  @override
  Widget build(BuildContext context) {
    final tripKey = ActiveTripProgressService.tripToolKey(
      tripName: tripName,
      isMulti: isMulti,
    );
    final service = ActiveTripProgressService.instance;

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final entries = service.journalsForTrip(tripKey);
        if (entries.isEmpty) {
          return const SizedBox.shrink();
        }

        return FuntaCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: _kJournalAmberBg,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.auto_stories_rounded,
                      size: 18,
                      color: _kJournalAmber,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Jurnal Kenangan',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: FuntaColors.onSurface,
                      ),
                    ),
                  ),
                  Text(
                    '${entries.length} stop',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: _kJournalAmber,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              for (int i = 0; i < entries.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                _JournalRecapTile(
                  tripKey: tripKey,
                  entry: entries[i],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _JournalRecapTile extends StatelessWidget {
  final String tripKey;
  final StopJournalEntry entry;

  const _JournalRecapTile({
    required this.tripKey,
    required this.entry,
  });

  @override
  Widget build(BuildContext context) {
    final img = entry.displayImage;
    return Material(
      color: FuntaColors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => showStopJournalSheet(
          context,
          tripKey: tripKey,
          stopKey: entry.stopKey,
          stopName: entry.stopName,
          area: entry.area,
          imageAsset: entry.imageAsset,
          dayNumber: entry.dayNumber,
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (img.isNotEmpty) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: FuntaSmartImage(
                    img,
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 56,
                      height: 56,
                      color: FuntaColors.surfaceContainer,
                      child: const Icon(
                        Icons.photo_outlined,
                        color: FuntaColors.outline,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            entry.stopName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: FuntaColors.onSurface,
                            ),
                          ),
                        ),
                        if (entry.rating > 0) ...[
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.star_rounded,
                            size: 14,
                            color: FuntaColors.amberBorder,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '${entry.rating}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: _kJournalAmber,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (entry.dayNumber != null ||
                        entry.moodTag.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          if (entry.dayNumber != null)
                            Text(
                              'Hari ${entry.dayNumber}',
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: FuntaColors.onSurfaceVariant,
                              ),
                            ),
                          if (entry.moodTag.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: _kJournalAmberBg,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                entry.moodTag,
                                style: const TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: _kJournalAmber,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                    if (entry.note.trim().isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        entry.note.trim(),
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.35,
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
    );
  }
}
