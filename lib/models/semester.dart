import '../utils/formatters.dart';

/// Satu jam pertemuan mingguan dari sebuah mata kuliah.
class ScheduleSlot {
  final String id;

  /// 1 = Senin ... 7 = Minggu (sama dengan DateTime.weekday).
  final int weekday;

  /// Menit sejak 00:00 (14:00 = 840).
  final int startMinutes;
  final int? endMinutes;
  final String room;

  const ScheduleSlot({
    required this.id,
    required this.weekday,
    required this.startMinutes,
    this.endMinutes,
    this.room = '',
  });

  ScheduleSlot copyWith({
    int? weekday,
    int? startMinutes,
    int? endMinutes,
    bool clearEnd = false,
    String? room,
  }) {
    return ScheduleSlot(
      id: id,
      weekday: weekday ?? this.weekday,
      startMinutes: startMinutes ?? this.startMinutes,
      endMinutes: clearEnd ? null : (endMinutes ?? this.endMinutes),
      room: room ?? this.room,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'weekday': weekday,
        'startMinutes': startMinutes,
        if (endMinutes != null) 'endMinutes': endMinutes,
        'room': room,
      };

  factory ScheduleSlot.fromJson(Map<String, dynamic> json) => ScheduleSlot(
        id: json['id'] as String,
        weekday: ((json['weekday'] as num?)?.toInt() ?? 1).clamp(1, 7).toInt(),
        startMinutes: (json['startMinutes'] as num?)?.toInt() ?? 540,
        endMinutes: (json['endMinutes'] as num?)?.toInt(),
        room: json['room'] as String? ?? '',
      );
}

/// Mata kuliah dalam satu semester, dengan satu atau lebih slot mingguan.
class ScheduleCourse {
  final String id;
  final String name;
  final String code;
  final String lecturer;
  final List<ScheduleSlot> slots;

  const ScheduleCourse({
    required this.id,
    required this.name,
    this.code = '',
    this.lecturer = '',
    this.slots = const [],
  });

  ScheduleCourse copyWith({
    String? name,
    String? code,
    String? lecturer,
    List<ScheduleSlot>? slots,
  }) {
    return ScheduleCourse(
      id: id,
      name: name ?? this.name,
      code: code ?? this.code,
      lecturer: lecturer ?? this.lecturer,
      slots: slots ?? this.slots,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'code': code,
        'lecturer': lecturer,
        'slots': slots.map((s) => s.toJson()).toList(),
      };

  factory ScheduleCourse.fromJson(Map<String, dynamic> json) => ScheduleCourse(
        id: json['id'] as String,
        name: json['name'] as String? ?? '',
        code: json['code'] as String? ?? '',
        lecturer: json['lecturer'] as String? ?? '',
        slots: ((json['slots'] as List<dynamic>?) ?? const [])
            .map((e) => ScheduleSlot.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}

/// Semester: nama, rentang tanggal, dan daftar mata kuliah (roster).
class Semester {
  final String id;
  final String name;

  /// Hanya bagian tanggal yang dipakai.
  final DateTime startDate;
  final DateTime endDate;
  final List<ScheduleCourse> courses;

  /// Pertemuan yang sengaja dihapus pengguna ("slotId|yyyy-MM-dd"), supaya
  /// tidak muncul lagi saat roster dibuat ulang.
  final Set<String> skipped;

  const Semester({
    required this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    this.courses = const [],
    this.skipped = const {},
  });

  /// Semester sedang berlangsung pada [day].
  bool containsDay(DateTime day) {
    final d = dateOnly(day);
    return !d.isBefore(startDate) && !d.isAfter(endDate);
  }

  Semester copyWith({
    String? name,
    DateTime? startDate,
    DateTime? endDate,
    List<ScheduleCourse>? courses,
    Set<String>? skipped,
  }) {
    return Semester(
      id: id,
      name: name ?? this.name,
      startDate: startDate != null ? dateOnly(startDate) : this.startDate,
      endDate: endDate != null ? dateOnly(endDate) : this.endDate,
      courses: courses ?? this.courses,
      skipped: skipped ?? this.skipped,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'startDate': dateOnly(startDate).toIso8601String(),
        'endDate': dateOnly(endDate).toIso8601String(),
        'courses': courses.map((c) => c.toJson()).toList(),
        'skipped': skipped.toList(),
      };

  factory Semester.fromJson(Map<String, dynamic> json) {
    final start =
        dateOnly(DateTime.tryParse(json['startDate'] as String? ?? '') ?? DateTime.now());
    final end = dateOnly(DateTime.tryParse(json['endDate'] as String? ?? '') ?? start);
    return Semester(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      startDate: start,
      endDate: end,
      courses: ((json['courses'] as List<dynamic>?) ?? const [])
          .map((e) => ScheduleCourse.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      skipped: ((json['skipped'] as List<dynamic>?) ?? const [])
          .map((e) => e as String)
          .toSet(),
    );
  }
}
