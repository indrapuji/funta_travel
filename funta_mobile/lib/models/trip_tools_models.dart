import '../utils/funta_transport.dart';

class StopJournalEntry {
  final String stopKey;
  final String stopName;
  final String area;
  final String imageAsset;
  final String memoryPhotoUrl;
  final int? dayNumber;
  final int rating; // 0 = unset, 1..5 = stars
  final String moodTag;
  final String note;
  final int updatedAtMs;

  const StopJournalEntry({
    required this.stopKey,
    required this.stopName,
    this.area = '',
    this.imageAsset = '',
    this.memoryPhotoUrl = '',
    this.dayNumber,
    this.rating = 0,
    this.moodTag = '',
    this.note = '',
    required this.updatedAtMs,
  });

  bool get hasContent =>
      note.trim().isNotEmpty ||
      rating > 0 ||
      moodTag.trim().isNotEmpty ||
      memoryPhotoUrl.trim().isNotEmpty;

  String get displayImage {
    final url = memoryPhotoUrl.trim();
    if (url.isNotEmpty) return url;
    return imageAsset.trim();
  }

  Map<String, dynamic> toJson() => {
        'stop_key': stopKey,
        'stop_name': stopName,
        'area': area,
        'image_asset': imageAsset,
        'memory_photo_url': memoryPhotoUrl,
        if (dayNumber != null) 'day_number': dayNumber,
        'rating': rating,
        'mood_tag': moodTag,
        'note': note,
        'updated_at_ms': updatedAtMs,
      };

  factory StopJournalEntry.fromJson(Map<String, dynamic> json) {
    return StopJournalEntry(
      stopKey: (json['stop_key'] as String?) ?? '',
      stopName: (json['stop_name'] as String?) ?? '',
      area: (json['area'] as String?) ?? '',
      imageAsset: (json['image_asset'] as String?) ?? '',
      memoryPhotoUrl: (json['memory_photo_url'] as String?) ?? '',
      dayNumber: (json['day_number'] as num?)?.toInt(),
      rating: ((json['rating'] as num?)?.toInt() ?? 0).clamp(0, 5),
      moodTag: (json['mood_tag'] as String?) ?? '',
      note: (json['note'] as String?) ?? '',
      updatedAtMs: (json['updated_at_ms'] as num?)?.toInt() ??
          DateTime.now().millisecondsSinceEpoch,
    );
  }
}

enum TripExpenseCategory {
  tickets,
  food,
  transport,
  other,
}

extension TripExpenseCategoryX on TripExpenseCategory {
  String get id => name;

  String get label => switch (this) {
        TripExpenseCategory.tickets => 'Tiket',
        TripExpenseCategory.food => 'Makan',
        TripExpenseCategory.transport => 'Parkir/Transport',
        TripExpenseCategory.other => 'Lainnya',
      };

  static TripExpenseCategory fromId(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    for (final value in TripExpenseCategory.values) {
      if (value.name == normalized) return value;
    }
    return TripExpenseCategory.other;
  }
}

class TripExpenseEntry {
  final String id;
  final TripExpenseCategory category;
  final int amountIdr;
  final String note;
  final int? dayNumber;
  final int createdAtMs;

  const TripExpenseEntry({
    required this.id,
    required this.category,
    required this.amountIdr,
    this.note = '',
    this.dayNumber,
    required this.createdAtMs,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category.id,
        'amount_idr': amountIdr,
        'note': note,
        if (dayNumber != null) 'day_number': dayNumber,
        'created_at_ms': createdAtMs,
      };

  factory TripExpenseEntry.fromJson(Map<String, dynamic> json) {
    return TripExpenseEntry(
      id: (json['id'] as String?) ??
          'exp_${DateTime.now().millisecondsSinceEpoch}',
      category: TripExpenseCategoryX.fromId(json['category'] as String?),
      amountIdr: (json['amount_idr'] as num?)?.toInt() ?? 0,
      note: (json['note'] as String?) ?? '',
      dayNumber: (json['day_number'] as num?)?.toInt(),
      createdAtMs: (json['created_at_ms'] as num?)?.toInt() ??
          DateTime.now().millisecondsSinceEpoch,
    );
  }
}

class TripChecklistItem {
  final String id;
  final String label;
  final bool isChecked;
  final bool isCustom;

  const TripChecklistItem({
    required this.id,
    required this.label,
    this.isChecked = false,
    this.isCustom = false,
  });

  TripChecklistItem copyWith({
    String? id,
    String? label,
    bool? isChecked,
    bool? isCustom,
  }) {
    return TripChecklistItem(
      id: id ?? this.id,
      label: label ?? this.label,
      isChecked: isChecked ?? this.isChecked,
      isCustom: isCustom ?? this.isCustom,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'is_checked': isChecked,
        'is_custom': isCustom,
      };

  factory TripChecklistItem.fromJson(Map<String, dynamic> json) {
    return TripChecklistItem(
      id: (json['id'] as String?) ?? '',
      label: (json['label'] as String?) ?? '',
      isChecked: json['is_checked'] == true,
      isCustom: json['is_custom'] == true,
    );
  }
}

List<TripChecklistItem> defaultChecklistForTransport(String transport) {
  final mode = resolveFuntaTransportKey(transport);
  final modeSpecific = switch (mode) {
    FuntaTransportKey.walking => const [
        TripChecklistItem(id: 'walk_shoes', label: 'Sepatu jalan nyaman'),
        TripChecklistItem(id: 'walk_rain', label: 'Payung / jas hujan lipat'),
        TripChecklistItem(id: 'walk_sun', label: 'Sunscreen atau topi'),
      ],
    FuntaTransportKey.cycling => const [
        TripChecklistItem(id: 'cycle_helmet', label: 'Helm & sarung tangan'),
        TripChecklistItem(id: 'cycle_bottle', label: 'Botol minum ekstra'),
        TripChecklistItem(id: 'cycle_lock', label: 'Kunci sepeda & lampu'),
      ],
    FuntaTransportKey.driving => const [
        TripChecklistItem(id: 'drive_docs', label: 'SIM & STNK'),
        TripChecklistItem(id: 'drive_etoll', label: 'Kartu e-Toll terisi'),
        TripChecklistItem(id: 'drive_holder', label: 'Charger mobil & holder HP'),
      ],
    FuntaTransportKey.transit => const [
        TripChecklistItem(
          id: 'transit_card',
          label: 'Kartu e-Money / KMT / JakLingko',
        ),
        TripChecklistItem(id: 'transit_topup', label: 'Top-up saldo transit'),
        TripChecklistItem(id: 'transit_bag', label: 'Tas ringkas & earphone'),
      ],
  };

  return [
    ...modeSpecific,
    const TripChecklistItem(id: 'common_id', label: 'KTP / dokumen identitas'),
    const TripChecklistItem(
      id: 'common_power',
      label: 'Power bank & kabel charger',
    ),
    const TripChecklistItem(id: 'common_water', label: 'Air minum'),
    const TripChecklistItem(
      id: 'common_cash',
      label: 'Uang tunai secukupnya',
    ),
  ];
}
