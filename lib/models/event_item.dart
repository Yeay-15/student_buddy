import '../utils/formatters.dart';

/// Kategori acara beserta warna penandanya (nilai ARGB).
const Map<String, int> kEventCategories = {
  'Class': 0xFF3B82F6,
  'Study': 0xFF10B981,
  'Meeting': 0xFF8B5CF6,
  'Exam': 0xFFEF4444,
  'Other': 0xFFF59E0B,
};

class EventItem {
  final String id;
  final String title;

  /// Keterangan singkat (nama mata kuliah, ruangan, dosen, dll).
  final String subtitle;

  /// Hanya bagian tanggal yang dipakai (jam 00:00).
  final DateTime date;

  /// Jam mulai dalam menit sejak 00:00 (15:00 = 900).
  final int startMinutes;
  final int colorValue;
  final String category;

  /// Jam selesai (menit sejak 00:00). Opsional; diisi dari jadwal kuliah.
  final int? endMinutes;

  /// Hanya terisi untuk acara hasil jadwal kuliah (roster).
  final String? semesterId;
  final String? slotId;

  /// Kunci pertemuan asli "slotId|yyyy-MM-dd". Tetap sama walau tanggal
  /// acara dipindah, supaya pengecualian bisa dikenali saat roster dibuat ulang.
  final String? occurrenceKey;

  /// true jika pengguna mengubah pertemuan ini secara manual; acara seperti
  /// ini tidak ditimpa saat roster dibuat ulang.
  final bool overridden;

  const EventItem({
    required this.id,
    required this.title,
    this.subtitle = '',
    required this.date,
    required this.startMinutes,
    required this.colorValue,
    this.category = 'Class',
    this.endMinutes,
    this.semesterId,
    this.slotId,
    this.occurrenceKey,
    this.overridden = false,
  });

  /// Acara ini dibuat otomatis dari jadwal kuliah semester.
  bool get isRoster => slotId != null;

  DateTime get startDateTime => DateTime(
        date.year,
        date.month,
        date.day,
        startMinutes ~/ 60,
        startMinutes % 60,
      );

  /// "3:00 PM"
  String get timeLabel => formatMinutesOfDay(startMinutes);

  /// "3:00 PM" atau "10:40 - 12:20" bila jam selesai ada.
  String get timeRangeLabel => endMinutes == null
      ? timeLabel
      : '$timeLabel - ${formatMinutesOfDay(endMinutes!)}';

  /// "Tomorrow, 3:00 PM"
  String get whenLabel => formatEventWhen(date, startMinutes);

  EventItem copyWith({
    String? title,
    String? subtitle,
    DateTime? date,
    int? startMinutes,
    int? colorValue,
    String? category,
    int? endMinutes,
    bool clearEnd = false,
    bool? overridden,
  }) {
    return EventItem(
      id: id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      date: date != null ? dateOnly(date) : this.date,
      startMinutes: startMinutes ?? this.startMinutes,
      colorValue: colorValue ?? this.colorValue,
      category: category ?? this.category,
      endMinutes: clearEnd ? null : (endMinutes ?? this.endMinutes),
      semesterId: semesterId,
      slotId: slotId,
      occurrenceKey: occurrenceKey,
      overridden: overridden ?? this.overridden,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'date': dateOnly(date).toIso8601String(),
        'startMinutes': startMinutes,
        'colorValue': colorValue,
        'category': category,
        if (endMinutes != null) 'endMinutes': endMinutes,
        if (semesterId != null) 'semesterId': semesterId,
        if (slotId != null) 'slotId': slotId,
        if (occurrenceKey != null) 'occurrenceKey': occurrenceKey,
        if (overridden) 'overridden': true,
      };

  factory EventItem.fromJson(Map<String, dynamic> json) => EventItem(
        id: json['id'] as String,
        title: json['title'] as String? ?? '',
        subtitle: json['subtitle'] as String? ?? '',
        date: dateOnly(
            DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now()),
        startMinutes: (json['startMinutes'] as num?)?.toInt() ?? 540,
        colorValue: (json['colorValue'] as num?)?.toInt() ?? 0xFF3B82F6,
        category: json['category'] as String? ?? 'Class',
        endMinutes: (json['endMinutes'] as num?)?.toInt(),
        semesterId: json['semesterId'] as String?,
        slotId: json['slotId'] as String?,
        occurrenceKey: json['occurrenceKey'] as String?,
        overridden: json['overridden'] as bool? ?? false,
      );
}