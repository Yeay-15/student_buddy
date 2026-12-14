import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_strings.dart';
import '../models/app_settings.dart';
import '../models/event_item.dart';
import '../models/semester.dart';
import '../models/study_group_item.dart';
import '../models/task_item.dart';
import '../models/user_profile.dart';
import '../utils/formatters.dart';

/// Semua key shared_preferences yang dipakai aplikasi.
class StorageKeys {
  StorageKeys._();

  static const String userProfile = 'sb_user_profile';
  static const String isLoggedIn = 'sb_is_logged_in';
  static const String settings = 'sb_settings';
  static const String tasks = 'sb_tasks';
  static const String events = 'sb_events';
  static const String semesters = 'sb_semesters';
  static const String groups = 'sb_groups';
  static const String activityDays = 'sb_activity_days';
}

enum LoginResult { success, wrongCredentials }

/// Single source of truth. Semua layar cukup membaca dari sini dan
/// mendengarkan perubahan lewat ListenableBuilder / AnimatedBuilder.
class StorageService extends ChangeNotifier {
  StorageService._();
  static final StorageService instance = StorageService._();

  late SharedPreferences _prefs;

  UserProfile? _profile;
  bool _loggedIn = false;
  AppSettings _settings = const AppSettings();
  List<TaskItem> _tasks = [];
  List<EventItem> _events = [];
  List<Semester> _semesters = [];
  List<StudyGroupItem> _groups = [];
  Set<String> _activityDays = {};

  // ---------------------------------------------------------------------------
  // INIT
  // ---------------------------------------------------------------------------

  /// Panggil sekali di main() sebelum runApp().
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();

    _profile = _readProfile();
    _loggedIn = (_prefs.getBool(StorageKeys.isLoggedIn) ?? false) && _profile != null;
    _settings = _readSettings();
    S.current = _settings.language;

    // Aplikasi selalu mulai kosong: tidak ada data contoh. Semua isi
    // (tugas, acara, jadwal kuliah, kelompok) dibuat sendiri oleh pengguna.
    _tasks = _readList(StorageKeys.tasks, TaskItem.fromJson) ?? [];
    _events = _readList(StorageKeys.events, EventItem.fromJson) ?? [];
    _semesters = _readList(StorageKeys.semesters, Semester.fromJson) ?? [];
    _groups = _readList(StorageKeys.groups, StudyGroupItem.fromJson) ?? [];
    _activityDays =
        (_prefs.getStringList(StorageKeys.activityDays) ?? <String>[]).toSet();
    if (_reconcileTasks()) await _saveTasks();
  }

  // ---------------------------------------------------------------------------
  // READ / WRITE HELPERS
  // ---------------------------------------------------------------------------

  UserProfile? _readProfile() {
    final raw = _prefs.getString(StorageKeys.userProfile);
    if (raw == null) return null;
    try {
      return UserProfile.fromJson(
          Map<String, dynamic>.from(jsonDecode(raw) as Map));
    } catch (_) {
      return null;
    }
  }

  AppSettings _readSettings() {
    final raw = _prefs.getString(StorageKeys.settings);
    if (raw == null) return const AppSettings();
    try {
      return AppSettings.fromJson(
          Map<String, dynamic>.from(jsonDecode(raw) as Map));
    } catch (_) {
      return const AppSettings();
    }
  }

  List<T>? _readList<T>(
    String key,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> _saveProfile() async {
    if (_profile == null) {
      await _prefs.remove(StorageKeys.userProfile);
    } else {
      await _prefs.setString(
          StorageKeys.userProfile, jsonEncode(_profile!.toJson()));
    }
  }

  Future<void> _saveSettings() =>
      _prefs.setString(StorageKeys.settings, jsonEncode(_settings.toJson()));

  Future<void> _saveTasks() => _prefs.setString(
      StorageKeys.tasks, jsonEncode(_tasks.map((t) => t.toJson()).toList()));

  Future<void> _saveEvents() => _prefs.setString(
      StorageKeys.events, jsonEncode(_events.map((e) => e.toJson()).toList()));

  Future<void> _saveSemesters() => _prefs.setString(StorageKeys.semesters,
      jsonEncode(_semesters.map((s) => s.toJson()).toList()));

  Future<void> _saveGroups() => _prefs.setString(
      StorageKeys.groups, jsonEncode(_groups.map((g) => g.toJson()).toList()));

  Future<void> _saveActivityDays() =>
      _prefs.setStringList(StorageKeys.activityDays, _activityDays.toList());

  // ---------------------------------------------------------------------------
  // AUTH & PROFIL
  // ---------------------------------------------------------------------------

  bool get isLoggedIn => _loggedIn;
  UserProfile? get profile => _profile;

  /// Membuat akun lokal dan langsung login.
  Future<void> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    _profile = UserProfile(
      fullName: fullName.trim(),
      email: email.trim(),
      password: password,
    );
    _loggedIn = true;
    await _saveProfile();
    await _prefs.setBool(StorageKeys.isLoggedIn, true);
    notifyListeners();
  }

  /// Validasi sederhana terhadap data tersimpan.
  /// Jika belum ada akun sama sekali, otomatis dibuat akun lokal dari email
  /// tersebut (aplikasi ini offline, data hanya ada di perangkat).
  Future<LoginResult> login({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim();

    if (_profile == null) {
      final namePart = cleanEmail.contains('@')
          ? cleanEmail.split('@').first
          : cleanEmail;
      final display = namePart.isEmpty
          ? S.t('common.student')
          : namePart[0].toUpperCase() + namePart.substring(1);
      _profile =
          UserProfile(fullName: display, email: cleanEmail, password: password);
      _loggedIn = true;
      await _saveProfile();
      await _prefs.setBool(StorageKeys.isLoggedIn, true);
      notifyListeners();
      return LoginResult.success;
    }

    final ok = _profile!.email.toLowerCase() == cleanEmail.toLowerCase() &&
        _profile!.password == password;
    if (!ok) return LoginResult.wrongCredentials;

    _loggedIn = true;
    await _prefs.setBool(StorageKeys.isLoggedIn, true);
    notifyListeners();
    return LoginResult.success;
  }

  /// Log out hanya menutup sesi; data & akun tetap tersimpan.
  Future<void> logout() async {
    _loggedIn = false;
    await _prefs.setBool(StorageKeys.isLoggedIn, false);
    notifyListeners();
  }

  Future<void> updateProfile({String? fullName, String? email}) async {
    if (_profile == null) return;
    _profile = _profile!.copyWith(
      fullName: fullName?.trim(),
      email: email?.trim(),
    );
    await _saveProfile();
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // SETTINGS
  // ---------------------------------------------------------------------------

  AppSettings get settings => _settings;
  ThemeMode get themeMode => _settings.themeMode;

  Future<void> updateSettings(AppSettings newSettings) async {
    _settings = newSettings;
    S.current = newSettings.language;
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) =>
      updateSettings(_settings.copyWith(themeMode: mode));

  AppLang get language => _settings.language;

  /// Ganti bahasa. Semua data adalah buatan pengguna sehingga tidak ada
  /// teks yang perlu diterjemahkan; cukup simpan pengaturannya.
  Future<void> setLanguage(AppLang lang) async {
    if (_settings.language == lang) return;
    await updateSettings(_settings.copyWith(language: lang));
  }

  Future<void> markOnboardingSeen() =>
      updateSettings(_settings.copyWith(onboardingSeen: true));

  // ---------------------------------------------------------------------------
  // TASKS
  // ---------------------------------------------------------------------------

  List<TaskItem> get tasks => List.unmodifiable(_tasks);

  Future<void> addTask(TaskItem task) async {
    final normalized = _normalizeTask(task);
    _tasks.add(normalized);
    if (normalized.isCompleted) await _markActivity(normalized.completedAt!);
    await _saveTasks();
    notifyListeners();
  }

  Future<void> updateTask(TaskItem task) async {
    final i = _tasks.indexWhere((t) => t.id == task.id);
    if (i == -1) return;
    final wasCompleted = _tasks[i].isCompleted;
    final normalized = _normalizeTask(task);
    _tasks[i] = normalized;
    if (normalized.isCompleted && !wasCompleted) {
      await _markActivity(normalized.completedAt ?? DateTime.now());
    }
    await _saveTasks();
    notifyListeners();
  }

  Future<void> deleteTask(String id) async {
    _tasks.removeWhere((t) => t.id == id);
    await _saveTasks();
    notifyListeners();
  }

  /// Centang/uncentang tugas (checkbox lingkaran).
  Future<void> toggleTaskCompleted(String id) async {
    final i = _tasks.indexWhere((t) => t.id == id);
    if (i == -1) return;
    final t = _tasks[i];
    if (t.isCompleted) {
      _tasks[i] = t.copyWith(
        status: TaskStatus.notStarted,
        clearCompletedAt: true,
      );
    } else {
      final now = DateTime.now();
      _tasks[i] = t.copyWith(status: TaskStatus.completed, completedAt: now);
      await _markActivity(now);
    }
    await _saveTasks();
    notifyListeners();
  }

  Future<void> setTaskStatus(String id, TaskStatus status) async {
    final i = _tasks.indexWhere((t) => t.id == id);
    if (i == -1) return;
    await updateTask(_tasks[i].copyWith(status: status));
  }

  /// Pastikan completedAt konsisten dengan status, dan hubungkan tugas ke
  /// mata kuliah semester bila namanya cocok.
  TaskItem _normalizeTask(TaskItem t) {
    var out = t;
    if (out.status == TaskStatus.completed) {
      if (out.completedAt == null) {
        out = out.copyWith(completedAt: DateTime.now());
      }
    } else if (out.completedAt != null) {
      out = out.copyWith(clearCompletedAt: true);
    }
    final c = _courseByName(out.course);
    return c == null
        ? out.copyWith(clearCourseId: true)
        : out.copyWith(courseId: c.id, course: c.name);
  }

  /// Tugas belum selesai, diurutkan dari tenggat terdekat.
  List<TaskItem> upcomingTasks({int limit = 3}) {
    final list = _tasks.where((t) => !t.isCompleted).toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return list.take(limit).toList();
  }

  // ---------------------------------------------------------------------------
  // EVENTS
  // ---------------------------------------------------------------------------

  List<EventItem> get events => List.unmodifiable(_events);

  Future<void> addEvent(EventItem event) async {
    _events.add(event);
    await _saveEvents();
    notifyListeners();
  }

  Future<void> updateEvent(EventItem event) async {
    final i = _events.indexWhere((e) => e.id == event.id);
    if (i == -1) return;
    // Pertemuan jadwal kuliah yang diubah manual ditandai agar tidak ditimpa
    // saat roster dibuat ulang.
    _events[i] = event.isRoster && !event.overridden
        ? event.copyWith(overridden: true)
        : event;
    await _saveEvents();
    notifyListeners();
  }

  Future<void> deleteEvent(String id) async {
    final i = _events.indexWhere((e) => e.id == id);
    if (i == -1) return;
    final e = _events[i];
    _events.removeAt(i);
    // Pertemuan roster yang dihapus dicatat sebagai pengecualian.
    if (e.isRoster && e.semesterId != null && e.occurrenceKey != null) {
      final si = _semesters.indexWhere((s) => s.id == e.semesterId);
      if (si != -1) {
        _semesters[si] = _semesters[si]
            .copyWith(skipped: {..._semesters[si].skipped, e.occurrenceKey!});
        await _saveSemesters();
      }
    }
    await _saveEvents();
    notifyListeners();
  }

  /// Acara pada tanggal tertentu, urut berdasarkan jam mulai.
  List<EventItem> eventsOn(DateTime day) {
    final list = _events.where((e) => isSameDay(e.date, day)).toList()
      ..sort((a, b) => a.startMinutes.compareTo(b.startMinutes));
    return list;
  }

  bool hasEventOn(DateTime day) => _events.any((e) => isSameDay(e.date, day));

  /// Acara yang belum lewat, urut terdekat.
  List<EventItem> upcomingEvents({int limit = 2}) {
    final now = DateTime.now();
    final list = _events
        .where((e) => !e.startDateTime.isBefore(now))
        .toList()
      ..sort((a, b) => a.startDateTime.compareTo(b.startDateTime));
    return list.take(limit).toList();
  }

  // ---------------------------------------------------------------------------
  // SEMESTER & JADWAL KULIAH (roster)
  // ---------------------------------------------------------------------------

  /// Semester terbaru (tanggal mulai paling akhir) di urutan pertama.
  List<Semester> get semesters {
    final list = [..._semesters]
      ..sort((a, b) => b.startDate.compareTo(a.startDate));
    return List.unmodifiable(list);
  }

  Semester? semesterById(String id) {
    for (final s in _semesters) {
      if (s.id == id) return s;
    }
    return null;
  }

  /// Semester yang mencakup hari ini; bila tidak ada, semester terbaru.
  Semester? get currentSemester {
    final list = semesters;
    if (list.isEmpty) return null;
    final today = dateOnly(DateTime.now());
    for (final s in list) {
      if (s.containsDay(today)) return s;
    }
    return list.first;
  }

  /// Nama mata kuliah untuk pilihan cepat di form tugas: mata kuliah semester
  /// berjalan lebih dulu, lalu nama yang pernah dipakai di tugas (tanpa duplikat).
  List<String> get knownCourseNames {
    final seen = <String>{};
    final out = <String>[];
    void add(String name) {
      final t = name.trim();
      if (t.isNotEmpty && seen.add(t.toLowerCase())) out.add(t);
    }

    final sem = currentSemester;
    if (sem != null) {
      final sorted = [...sem.courses]..sort((a, b) {
          int key(ScheduleCourse c) => c.slots.isEmpty
              ? 1 << 30
              : c.slots
                  .map((x) => x.weekday * 10000 + x.startMinutes)
                  .reduce((x, y) => x < y ? x : y);
          return key(a).compareTo(key(b));
        });
      for (final c in sorted) {
        add(c.name);
      }
    }
    for (final t in _tasks) {
      add(t.course);
    }
    return out;
  }

  /// Mata kuliah pemilik sebuah slot jadwal (dipakai untuk membuka form
  /// mata kuliah dari acara kalender).
  ScheduleCourse? courseForSlot(String semesterId, String slotId) {
    final sem = semesterById(semesterId);
    if (sem == null) return null;
    for (final c in sem.courses) {
      if (c.slots.any((x) => x.id == slotId)) return c;
    }
    return null;
  }

  /// Jumlah pertemuan hasil jadwal yang saat ini ada di kalender.
  int rosterEventCount(String semesterId) =>
      _events.where((e) => e.semesterId == semesterId).length;

  /// Tambah semester baru (atau ganti jika id sudah ada) lalu buat acaranya.
  Future<void> saveSemester(Semester semester) async {
    final i = _semesters.indexWhere((s) => s.id == semester.id);
    if (i == -1) {
      _semesters.add(semester);
    } else {
      _semesters[i] = semester;
    }
    await _commitSemester(semester.id);
  }

  Future<void> deleteSemester(String id) async {
    _semesters.removeWhere((s) => s.id == id);
    _events.removeWhere((e) => e.semesterId == id);
    if (_reconcileTasks()) await _saveTasks();
    await _saveSemesters();
    await _saveEvents();
    notifyListeners();
  }

  /// Tambah atau ganti mata kuliah (berdasarkan id) dalam sebuah semester.
  Future<void> saveCourse(String semesterId, ScheduleCourse course) async {
    final si = _semesters.indexWhere((s) => s.id == semesterId);
    if (si == -1) return;
    final courses = [..._semesters[si].courses];
    final ci = courses.indexWhere((c) => c.id == course.id);
    if (ci == -1) {
      courses.add(course);
    } else {
      courses[ci] = course;
    }
    _semesters[si] = _semesters[si].copyWith(courses: courses);
    await _commitSemester(semesterId);
  }

  Future<void> deleteCourse(String semesterId, String courseId) async {
    final si = _semesters.indexWhere((s) => s.id == semesterId);
    if (si == -1) return;
    _semesters[si] = _semesters[si].copyWith(
      courses:
          _semesters[si].courses.where((c) => c.id != courseId).toList(),
    );
    await _commitSemester(semesterId);
  }

  Future<void> _commitSemester(String semesterId) async {
    final si = _semesters.indexWhere((s) => s.id == semesterId);
    if (si == -1) return;
    final sem = _semesters[si];
    // Buang pengecualian milik slot yang sudah tidak ada.
    final validSlots = {
      for (final c in sem.courses)
        for (final sl in c.slots) sl.id,
    };
    final pruned = sem.skipped
        .where((k) =>
            k.contains('|') &&
            validSlots.contains(k.substring(0, k.lastIndexOf('|'))))
        .toSet();
    _semesters[si] = sem.copyWith(skipped: pruned);
    _rebuildSemesterEvents(_semesters[si]);
    if (_reconcileTasks()) await _saveTasks();
    await _saveSemesters();
    await _saveEvents();
    notifyListeners();
  }

  // --- Hubungan tugas <-> mata kuliah semester ------------------------------

  ScheduleCourse? _courseById(String id) {
    for (final s in _semesters) {
      for (final c in s.courses) {
        if (c.id == id) return c;
      }
    }
    return null;
  }

  /// Cari mata kuliah berdasarkan nama (tanpa beda huruf besar/kecil);
  /// semester berjalan didahulukan, lalu semester lain dari yang terbaru.
  ScheduleCourse? _courseByName(String name) {
    final key = name.trim().toLowerCase();
    if (key.isEmpty) return null;
    final current = currentSemester;
    final ordered = [
      if (current != null) current,
      ...semesters.where((s) => s.id != current?.id),
    ];
    for (final s in ordered) {
      for (final c in s.courses) {
        if (c.name.trim().toLowerCase() == key) return c;
      }
    }
    return null;
  }

  /// Samakan tugas dengan jadwal kuliah (tanpa menyimpan / notify):
  /// - tugas terhubung (courseId) ikut nama mata kuliah terbaru;
  /// - mata kuliah yang sudah dihapus memutus hubungan (nama tetap);
  /// - tugas bebas yang namanya sama dengan mata kuliah otomatis terhubung.
  /// Mengembalikan true jika ada tugas yang berubah.
  bool _reconcileTasks() {
    var changed = false;
    for (var i = 0; i < _tasks.length; i++) {
      final t = _tasks[i];
      var c = t.courseId == null ? null : _courseById(t.courseId!);
      c ??= _courseByName(t.course);
      final next = c == null
          ? (t.courseId == null ? t : t.copyWith(clearCourseId: true))
          : (t.courseId == c.id && t.course == c.name
              ? t
              : t.copyWith(courseId: c.id, course: c.name));
      if (!identical(next, t)) {
        _tasks[i] = next;
        changed = true;
      }
    }
    return changed;
  }

  /// Buat ulang acara roster sebuah semester (tanpa menyimpan / notify).
  /// - Acara yang diubah manual dipertahankan selama slot & tanggalnya masih
  ///   sah pada jadwal baru.
  /// - Pertemuan yang pernah dihapus pengguna tidak dibuat lagi.
  /// - Acara manual (bukan roster) tidak disentuh.
  void _rebuildSemesterEvents(Semester s) {
    final slotsById = {
      for (final c in s.courses)
        for (final sl in c.slots) sl.id: sl,
    };

    final keptKeys = <String>{};
    _events.removeWhere((e) {
      if (e.semesterId != s.id) return false;
      final key = e.occurrenceKey;
      if (e.overridden && key != null) {
        final cut = key.lastIndexOf('|');
        final slot = slotsById[key.substring(0, cut)];
        final day = DateTime.tryParse(key.substring(cut + 1));
        if (slot != null &&
            day != null &&
            day.weekday == slot.weekday &&
            s.containsDay(day)) {
          keptKeys.add(key);
          return false;
        }
      }
      return true;
    });

    final color = kEventCategories['Class']!;
    for (final c in s.courses) {
      final lecturer = c.lecturer.trim();
      for (final sl in c.slots) {
        final subtitle = [
          if (sl.room.trim().isNotEmpty) sl.room.trim(),
          if (lecturer.isNotEmpty) lecturer,
        ].join('  •  ');

        var d = s.startDate;
        d = DateTime(
            d.year, d.month, d.day + ((sl.weekday - d.weekday + 7) % 7));
        while (!d.isAfter(s.endDate)) {
          final key = '${sl.id}|${dateKey(d)}';
          if (!s.skipped.contains(key) && !keptKeys.contains(key)) {
            _events.add(EventItem(
              id: 'r_${sl.id}_${dateKey(d)}',
              title: c.name,
              subtitle: subtitle,
              date: d,
              startMinutes: sl.startMinutes,
              endMinutes: sl.endMinutes,
              colorValue: color,
              category: 'Class',
              semesterId: s.id,
              slotId: sl.id,
              occurrenceKey: key,
            ));
          }
          d = DateTime(d.year, d.month, d.day + 7);
        }
      }
    }
  }

  // ---------------------------------------------------------------------------
  // GROUPS (agenda & catatan lokal, tanpa chat / video call)
  // ---------------------------------------------------------------------------

  List<StudyGroupItem> get groups => List.unmodifiable(_groups);

  StudyGroupItem? groupById(String id) {
    for (final g in _groups) {
      if (g.id == id) return g;
    }
    return null;
  }

  Future<void> addGroup(StudyGroupItem group) async {
    _groups.add(group);
    await _saveGroups();
    notifyListeners();
  }

  Future<void> updateGroup(StudyGroupItem group) async {
    final i = _groups.indexWhere((g) => g.id == group.id);
    if (i == -1) return;
    _groups[i] = group;
    await _saveGroups();
    notifyListeners();
  }

  Future<void> deleteGroup(String id) async {
    _groups.removeWhere((g) => g.id == id);
    await _saveGroups();
    notifyListeners();
  }

  Future<void> addGroupNote(String groupId, String text) async {
    final g = groupById(groupId);
    if (g == null || text.trim().isEmpty) return;
    final now = DateTime.now();
    await updateGroup(g.copyWith(
      notes: [
        GroupNote(id: newId(), text: text.trim(), createdAt: now),
        ...g.notes,
      ],
      lastActive: now,
    ));
  }

  Future<void> deleteGroupNote(String groupId, String noteId) async {
    final g = groupById(groupId);
    if (g == null) return;
    await updateGroup(
      g.copyWith(notes: g.notes.where((n) => n.id != noteId).toList()),
    );
  }

  Future<void> addGroupAgenda(
    String groupId,
    String title,
    DateTime dateTime,
  ) async {
    final g = groupById(groupId);
    if (g == null || title.trim().isEmpty) return;
    final agendas = [
      ...g.agendas,
      GroupAgenda(id: newId(), title: title.trim(), dateTime: dateTime),
    ]..sort((a, b) => a.dateTime.compareTo(b.dateTime));
    await updateGroup(g.copyWith(agendas: agendas, lastActive: DateTime.now()));
  }

  Future<void> deleteGroupAgenda(String groupId, String agendaId) async {
    final g = groupById(groupId);
    if (g == null) return;
    await updateGroup(
      g.copyWith(agendas: g.agendas.where((a) => a.id != agendaId).toList()),
    );
  }

  Future<void> addGroupMember(String groupId, String name) async {
    final g = groupById(groupId);
    if (g == null || name.trim().isEmpty) return;
    await updateGroup(g.copyWith(
      members: [...g.members, name.trim()],
      lastActive: DateTime.now(),
    ));
  }

  Future<void> removeGroupMember(String groupId, String name) async {
    final g = groupById(groupId);
    if (g == null) return;
    await updateGroup(
      g.copyWith(members: g.members.where((m) => m != name).toList()),
    );
  }

  // ---------------------------------------------------------------------------
  // STATISTIK (Dashboard & Analytics) — dihitung otomatis dari tasks
  // ---------------------------------------------------------------------------

  int get totalTasks => _tasks.length;

  int get completedTasks => _tasks.where((t) => t.isCompleted).length;

  /// 0.0 - 1.0
  double get completionRate =>
      _tasks.isEmpty ? 0 : completedTasks / _tasks.length;

  int get completedMinutes => _tasks
      .where((t) => t.isCompleted)
      .fold<int>(0, (sum, t) => sum + t.estimatedMinutes);

  /// Jam belajar dari tugas selesai (4.5 = 4 jam 30 menit).
  double get studyHours => completedMinutes / 60.0;

  /// Jumlah mata kuliah semester berjalan; bila belum ada semester, dihitung
  /// dari nama mata kuliah berbeda di tugas.
  int get courseCount {
    final sem = currentSemester;
    if (sem != null && sem.courses.isNotEmpty) return sem.courses.length;
    return _tasks
        .map((t) => t.course.trim().toLowerCase())
        .where((c) => c.isNotEmpty)
        .toSet()
        .length;
  }

  /// Jumlah hari beruntun aktif (dihitung mundur dari hari ini / kemarin).
  int get studyStreak {
    var cursor = dateOnly(DateTime.now());
    if (!_activityDays.contains(dateKey(cursor))) {
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    var streak = 0;
    while (_activityDays.contains(dateKey(cursor))) {
      streak++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return streak;
  }

  /// Menit belajar per hari selama 7 hari terakhir (urut: 6 hari lalu -> hari ini).
  List<int> minutesLast7Days() {
    final today = dateOnly(DateTime.now());
    return List<int>.generate(7, (i) {
      final day = DateTime(today.year, today.month, today.day - (6 - i));
      return _tasks
          .where((t) =>
              t.isCompleted &&
              t.completedAt != null &&
              isSameDay(t.completedAt!, day))
          .fold<int>(0, (sum, t) => sum + t.estimatedMinutes);
    });
  }

  /// Menit belajar (tugas selesai) per mata kuliah.
  Map<String, int> get minutesPerCourse {
    final map = <String, int>{};
    for (final t in _tasks.where((t) => t.isCompleted)) {
      map[t.course] = (map[t.course] ?? 0) + t.estimatedMinutes;
    }
    return map;
  }

  /// Jumlah tugas total & selesai per mata kuliah: {course: [selesai, total]}.
  Map<String, List<int>> get taskProgressPerCourse {
    final map = <String, List<int>>{};
    // Semua mata kuliah semester berjalan tampil, juga yang belum punya tugas.
    final sem = currentSemester;
    if (sem != null) {
      for (final c in sem.courses) {
        map.putIfAbsent(c.name, () => [0, 0]);
      }
    }
    for (final t in _tasks) {
      final entry = map.putIfAbsent(t.course, () => [0, 0]);
      entry[1] += 1;
      if (t.isCompleted) entry[0] += 1;
    }
    return map;
  }

  /// Distribusi tugas berdasarkan prioritas.
  Map<TaskPriority, int> get priorityDistribution {
    final map = {for (final p in TaskPriority.values) p: 0};
    for (final t in _tasks) {
      map[t.priority] = (map[t.priority] ?? 0) + 1;
    }
    return map;
  }

  Future<void> _markActivity(DateTime when) async {
    _activityDays.add(dateKey(when));
    await _saveActivityDays();
  }

  // ---------------------------------------------------------------------------
  // RESET
  // ---------------------------------------------------------------------------

  /// Hapus semua tugas, acara, jadwal kuliah, kelompok, dan streak sehingga
  /// aplikasi kembali kosong. Akun dan pengaturan tema tidak dihapus.
  Future<void> resetAllData() async {
    _tasks = [];
    _events = [];
    _semesters = [];
    _groups = [];
    _activityDays = {};
    await _saveTasks();
    await _saveEvents();
    await _saveSemesters();
    await _saveGroups();
    await _saveActivityDays();
    notifyListeners();
  }
}
