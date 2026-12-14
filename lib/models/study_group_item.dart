import '../utils/formatters.dart';

/// Catatan bersama kelompok (lokal).
class GroupNote {
  final String id;
  final String text;
  final DateTime createdAt;

  const GroupNote({
    required this.id,
    required this.text,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'createdAt': createdAt.toIso8601String(),
      };

  factory GroupNote.fromJson(Map<String, dynamic> json) => GroupNote(
        id: json['id'] as String,
        text: json['text'] as String? ?? '',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}

/// Agenda pertemuan kelompok (lokal).
class GroupAgenda {
  final String id;
  final String title;
  final DateTime dateTime;

  const GroupAgenda({
    required this.id,
    required this.title,
    required this.dateTime,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'dateTime': dateTime.toIso8601String(),
      };

  factory GroupAgenda.fromJson(Map<String, dynamic> json) => GroupAgenda(
        id: json['id'] as String,
        title: json['title'] as String? ?? '',
        dateTime: DateTime.tryParse(json['dateTime'] as String? ?? '') ??
            DateTime.now(),
      );
}

class StudyGroupItem {
  final String id;
  final String name;
  final String courseCode;
  final List<String> members;
  final DateTime lastActive;
  final List<GroupNote> notes;
  final List<GroupAgenda> agendas;
  final String bannerAsset;

  const StudyGroupItem({
    required this.id,
    required this.name,
    required this.courseCode,
    this.members = const [],
    required this.lastActive,
    this.notes = const [],
    this.agendas = const [],
    this.bannerAsset = 'assets/images/group_banner.png',
  });

  int get memberCount => members.length;

  /// "Active 2 hours ago"
  String get lastActiveLabel => formatActivityLabel(lastActive);

  StudyGroupItem copyWith({
    String? name,
    String? courseCode,
    List<String>? members,
    DateTime? lastActive,
    List<GroupNote>? notes,
    List<GroupAgenda>? agendas,
    String? bannerAsset,
  }) {
    return StudyGroupItem(
      id: id,
      name: name ?? this.name,
      courseCode: courseCode ?? this.courseCode,
      members: members ?? this.members,
      lastActive: lastActive ?? this.lastActive,
      notes: notes ?? this.notes,
      agendas: agendas ?? this.agendas,
      bannerAsset: bannerAsset ?? this.bannerAsset,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'courseCode': courseCode,
        'members': members,
        'lastActive': lastActive.toIso8601String(),
        'notes': notes.map((n) => n.toJson()).toList(),
        'agendas': agendas.map((a) => a.toJson()).toList(),
        'bannerAsset': bannerAsset,
      };

  factory StudyGroupItem.fromJson(Map<String, dynamic> json) => StudyGroupItem(
        id: json['id'] as String,
        name: json['name'] as String? ?? '',
        courseCode: json['courseCode'] as String? ?? '',
        members: ((json['members'] as List<dynamic>?) ?? [])
            .map((e) => e.toString())
            .toList(),
        lastActive: DateTime.tryParse(json['lastActive'] as String? ?? '') ??
            DateTime.now(),
        notes: ((json['notes'] as List<dynamic>?) ?? [])
            .map((e) => GroupNote.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        agendas: ((json['agendas'] as List<dynamic>?) ?? [])
            .map((e) =>
                GroupAgenda.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        bannerAsset:
            json['bannerAsset'] as String? ?? 'assets/images/group_banner.png',
      );
}