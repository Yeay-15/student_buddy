import '../l10n/app_strings.dart';
import '../models/event_item.dart';
import '../models/semester.dart';
import '../models/study_group_item.dart';
import '../models/task_item.dart';
import '../utils/formatters.dart';

/// Data demo yang mengikuti mata kuliah nyata di KRS Semester Ganjil 2026/2027
/// (Teknik Informatika, Universitas Malikussaleh). Teks mengikuti bahasa aktif
/// (S.current). Semua tanggal relatif terhadap hari ini.
class SeedData {
  SeedData._();

  static String _x(String id, String en) =>
      S.current == AppLang.id ? id : en;

  static DateTime _day(DateTime now, int offset) =>
      DateTime(now.year, now.month, now.day + offset);

  // --- Mata kuliah (sesuai KRS) ---------------------------------------------
  static String get cCloud =>
      _x('Cloud Networking dan Cybersecurity', 'Cloud Networking and Cybersecurity');
  static String get cMl => _x('Machine Learning', 'Machine Learning');
  static String get cImage => _x('Pengolahan Citra', 'Image Processing');
  static String get cWriting => _x('Penulisan Ilmiah', 'Scientific Writing');
  static String get cViz =>
      _x('Visualisasi Data dan Dashboard', 'Data Visualization and Dashboard');
  static String get cCrypto =>
      _x('Kriptografi dan Steganografi', 'Cryptography and Steganography');
  static String get cMobile => _x('Pemrograman Mobile', 'Mobile Programming');
  static String get cToefl => _x('TOEFL/IELTS', 'TOEFL/IELTS');

  /// 12 tugas: 7 selesai (total 4.5 jam) dan 5 belum selesai, 8 mata kuliah.
  static List<TaskItem> tasks(DateTime now) {
    DateTime done(int offset, int hour) =>
        _day(now, offset).add(Duration(hours: hour));

    return [
      // Belum selesai
      TaskItem(
        id: 't_waf_report',
        title: _x('Laporan praktikum WAF & OWASP', 'WAF & OWASP practicum report'),
        course: cCloud,
        priority: TaskPriority.high,
        dueDate: _day(now, 1),
        estimatedMinutes: 180,
        status: TaskStatus.notStarted,
      ),
      TaskItem(
        id: 't_image_segmentation',
        title: _x('Tugas segmentasi citra', 'Image segmentation assignment'),
        course: cImage,
        priority: TaskPriority.medium,
        dueDate: _day(now, 3),
        estimatedMinutes: 90,
        status: TaskStatus.inProgress,
      ),
      TaskItem(
        id: 't_des_rc4',
        title: _x('Laporan DES vs RC4', 'DES vs RC4 report'),
        course: cCrypto,
        priority: TaskPriority.high,
        dueDate: _day(now, 5),
        estimatedMinutes: 150,
        status: TaskStatus.notStarted,
      ),
      TaskItem(
        id: 't_abstract_revision',
        title: _x('Revisi abstrak jurnal', 'Journal abstract revision'),
        course: cWriting,
        priority: TaskPriority.low,
        dueDate: _day(now, 6),
        estimatedMinutes: 45,
        status: TaskStatus.notStarted,
      ),
      TaskItem(
        id: 't_dashboard_viz',
        title: _x('Membuat dashboard visualisasi', 'Build a visualization dashboard'),
        course: cViz,
        priority: TaskPriority.high,
        dueDate: _day(now, 7),
        estimatedMinutes: 120,
        status: TaskStatus.inProgress,
      ),
      // Selesai (jumlah menit = 270 = 4.5 jam)
      TaskItem(
        id: 't_toefl_reading',
        title: _x('Latihan soal TOEFL Reading', 'TOEFL Reading practice'),
        course: cToefl,
        priority: TaskPriority.low,
        dueDate: _day(now, -6),
        estimatedMinutes: 30,
        status: TaskStatus.completed,
        completedAt: done(-6, 10),
      ),
      TaskItem(
        id: 't_mobile_login_ui',
        title: _x('Prototipe layar login', 'Login screen prototype'),
        course: cMobile,
        priority: TaskPriority.medium,
        dueDate: _day(now, -5),
        estimatedMinutes: 60,
        status: TaskStatus.completed,
        completedAt: done(-5, 14),
      ),
      TaskItem(
        id: 't_ml_preprocessing',
        title: _x('Preprocessing dataset sentimen', 'Sentiment dataset preprocessing'),
        course: cMl,
        priority: TaskPriority.medium,
        dueDate: _day(now, -4),
        estimatedMinutes: 30,
        status: TaskStatus.completed,
        completedAt: done(-4, 11),
      ),
      TaskItem(
        id: 't_journal_summary',
        title: _x('Rangkuman jurnal referensi', 'Reference journal summary'),
        course: cWriting,
        priority: TaskPriority.low,
        dueDate: _day(now, -3),
        estimatedMinutes: 45,
        status: TaskStatus.completed,
        completedAt: done(-3, 16),
      ),
      TaskItem(
        id: 't_hmac_lab',
        title: _x('Praktikum Hash & HMAC', 'Hash & HMAC practicum'),
        course: cCrypto,
        priority: TaskPriority.high,
        dueDate: _day(now, -2),
        estimatedMinutes: 45,
        status: TaskStatus.completed,
        completedAt: done(-2, 9),
      ),
      TaskItem(
        id: 't_azure_vnet',
        title: _x('Konfigurasi Virtual Network Azure', 'Azure Virtual Network setup'),
        course: cCloud,
        priority: TaskPriority.low,
        dueDate: _day(now, -1),
        estimatedMinutes: 30,
        status: TaskStatus.completed,
        completedAt: done(-1, 19),
      ),
      TaskItem(
        id: 't_histogram',
        title: _x('Latihan histogram dan filter citra', 'Image histogram and filter exercise'),
        course: cImage,
        priority: TaskPriority.medium,
        dueDate: _day(now, 0),
        estimatedMinutes: 30,
        status: TaskStatus.completed,
        completedAt: done(0, 8),
      ),
    ];
  }

  /// Satu semester demo berisi jadwal kuliah nyata dari KRS (hari, jam, ruang).
  /// Rentangnya 16 minggu dan selalu mencakup hari ini, supaya kalender
  /// langsung terisi pertemuan mingguan. Acara kalendernya dibuat oleh
  /// StorageService dari semester ini.
  static List<Semester> semesters(DateTime now) {
    final thisMonday = _day(now, 1 - now.weekday);
    final start = _day(thisMonday, -7 * 7);
    final end = _day(start, 16 * 7 - 1);

    // 1 SKS = 50 menit. Jam selesai = jam mulai + SKS x 50 menit.
    ScheduleCourse course(String id, String name, String code, int weekday,
        int h, int m, int sks, String room) {
      return ScheduleCourse(
        id: 'c_$id',
        name: name,
        code: code,
        slots: [
          ScheduleSlot(
            id: 'sl_$id',
            weekday: weekday,
            startMinutes: h * 60 + m,
            endMinutes: h * 60 + m + sks * 50,
            room: room,
          ),
        ],
      );
    }

    return [
      Semester(
        id: 's_demo',
        name: _x('Semester Ganjil 2026/2027', 'Odd Semester 2026/2027'),
        startDate: start,
        endDate: end,
        courses: [
          course('cloud', cCloud, 'INF2553', DateTime.monday, 10, 40, 3, 'Lab. Komp 3'),
          course('crypto', cCrypto, 'INF3253', DateTime.monday, 14, 0, 3, _x('Ruang Kuliah 1.10', 'Lecture Room 1.10')),
          course('ml', cMl, '', DateTime.tuesday, 8, 0, 3, _x('Ruang Kuliah 2.2', 'Lecture Room 2.2')),
          course('mobile', cMobile, '', DateTime.tuesday, 10, 40, 3, 'Lab. Komp 5'),
          course('viz', cViz, '', DateTime.tuesday, 14, 0, 3, _x('Ruang Kuliah 1.10', 'Lecture Room 1.10')),
          course('toefl', cToefl, '', DateTime.wednesday, 10, 40, 2, _x('Ruang Kuliah 1.11', 'Lecture Room 1.11')),
          course('writing', cWriting, '', DateTime.thursday, 11, 40, 2, _x('Ruang Kuliah 1.13', 'Lecture Room 1.13')),
          course('image', cImage, '', DateTime.thursday, 14, 0, 3, 'Lab. Komp 4'),
        ],
      ),
    ];
  }

  /// Acara manual demo (bukan jadwal kuliah).
  static List<EventItem> events(DateTime now) {
    return [
      EventItem(
        id: 'e_group_study',
        title: _x('Belajar Kelompok Kriptografi', 'Cryptography Group Study'),
        subtitle: _x('Persiapan laporan DES vs RC4', 'DES vs RC4 report prep'),
        date: _day(now, 1),
        startMinutes: 19 * 60,
        colorValue: kEventCategories['Study']!,
        category: 'Study',
      ),
    ];
  }

  static List<StudyGroupItem> groups(DateTime now) {
    return [
      StudyGroupItem(
        id: 'g_crypto',
        name: _x('Kelompok Kriptografi', 'Cryptography Study Group'),
        courseCode: 'INF3253',
        members: const [
          'Aisyah Rahma',
          'Rizky Maulana',
          'Putri Ananda',
          'Fajar Ramadhan',
          'Dewi Safitri',
        ],
        lastActive: now.subtract(const Duration(hours: 2)),
        notes: [
          GroupNote(
            id: 'gn_1',
            text: _x('Pahami alur enkripsi DES dan RC4 sebelum Jumat.',
                'Understand the DES and RC4 encryption flow before Friday.'),
            createdAt: now.subtract(const Duration(hours: 5)),
          ),
        ],
        agendas: [
          GroupAgenda(
            id: 'ga_1',
            title: _x('Latihan avalanche effect', 'Avalanche effect practice'),
            dateTime: _day(now, 2).add(const Duration(hours: 19)),
          ),
        ],
      ),
      StudyGroupItem(
        id: 'g_cloud',
        name: _x('Praktikum Cloud & Keamanan', 'Cloud & Security Practicum'),
        courseCode: 'INF2553',
        members: const ['Aisyah Rahma', 'Teuku Iqbal', 'Nurul Hidayah'],
        lastActive: now.subtract(const Duration(days: 1)),
        notes: [
          GroupNote(
            id: 'gn_2',
            text: _x('Siapkan akun Azure for Students sebelum praktikum.',
                'Get the Azure for Students account ready before the practicum.'),
            createdAt: now.subtract(const Duration(days: 1)),
          ),
        ],
        agendas: [
          GroupAgenda(
            id: 'ga_2',
            title: _x('Susun kerangka laporan WAF', 'Outline the WAF report'),
            dateTime: _day(now, 3).add(const Duration(hours: 16)),
          ),
        ],
      ),
      StudyGroupItem(
        id: 'g_mobile',
        name: _x('Tim Proyek Pemrograman Mobile', 'Mobile Programming Project Team'),
        courseCode: 'INF3253',
        members: const [
          'Aisyah Rahma',
          'Cut Salsabila',
          'Fajar Ramadhan',
          'Rizky Maulana',
        ],
        lastActive: now,
        notes: [
          GroupNote(
            id: 'gn_3',
            text: _x('Bagi modul: UI, penyimpanan data, dan pengujian.',
                'Split modules: UI, data storage, and testing.'),
            createdAt: now.subtract(const Duration(minutes: 30)),
          ),
        ],
        agendas: [
          GroupAgenda(
            id: 'ga_3',
            title: _x('Perencanaan sprint', 'Sprint planning'),
            dateTime: _day(now, 1).add(const Duration(hours: 20)),
          ),
        ],
      ),
    ];
  }

  /// 12 hari aktif beruntun (hari ini sampai 11 hari lalu) -> Study Streak 12 hari.
  static Set<String> activityDays(DateTime now) {
    return {
      for (var i = 0; i < 12; i++) dateKey(_day(now, -i)),
    };
  }

  /// Menjalankan [build] dengan bahasa tertentu lalu mengembalikan bahasa lama.
  static T inLang<T>(AppLang lang, T Function() build) {
    final prev = S.current;
    S.current = lang;
    try {
      return build();
    } finally {
      S.current = prev;
    }
  }
}
