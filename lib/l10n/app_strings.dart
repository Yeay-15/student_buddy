// Terjemahan sederhana tanpa paket eksternal.
// Cara pakai: S.t('kunci') atau S.t('kunci', {'n': '3'}) untuk placeholder {n}.
// Menambah bahasa baru: tambah nilai di enum AppLang, lalu tambah satu Map
// baru (mis. _ms) dan daftarkan di _tables. Kunci yang belum ada otomatis
// jatuh ke bahasa Inggris.

enum AppLang { id, en }

extension AppLangX on AppLang {
  String get code => name;

  /// Nama bahasa selalu ditulis dalam bahasanya sendiri.
  String get nativeName {
    switch (this) {
      case AppLang.id:
        return 'Bahasa Indonesia';
      case AppLang.en:
        return 'English';
    }
  }

  static AppLang fromCode(String? v) =>
      AppLang.values.firstWhere((l) => l.name == v, orElse: () => AppLang.id);
}

class S {
  S._();

  /// Bahasa aktif. Default Bahasa Indonesia. Diatur oleh StorageService.
  static AppLang current = AppLang.id;

  static String t(String key, [Map<String, String>? params]) {
    var text = _tables[current]![key] ?? _en[key] ?? key;
    if (params != null) {
      params.forEach((k, v) => text = text.replaceAll('{$k}', v));
    }
    return text;
  }

  static List<String> get quotes =>
      current == AppLang.id ? _quotesId : _quotesEn;

  static List<String> get weekdays =>
      current == AppLang.id ? _weekdaysId : _weekdaysEn;

  static List<String> get months =>
      current == AppLang.id ? _monthsId : _monthsEn;

  /// Singkatan hari, dimulai Minggu (urutan header kalender).
  static List<String> get weekdaysShortSun => current == AppLang.id
      ? const ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab']
      : const ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

  static List<String> get monthsShort => current == AppLang.id
      ? const ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des']
      : const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  static const Map<AppLang, Map<String, String>> _tables = {
    AppLang.id: _id,
    AppLang.en: _en,
  };

  static const List<String> _weekdaysEn = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday',
    'Sunday',
  ];
  static const List<String> _weekdaysId = [
    'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu',
  ];
  static const List<String> _monthsEn = [
    'January', 'February', 'March', 'April', 'May', 'June', 'July',
    'August', 'September', 'October', 'November', 'December',
  ];
  static const List<String> _monthsId = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli',
    'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  static const List<String> _quotesEn = [
    'The beautiful thing about learning is that no one can take it away from you.',
    'Small progress each day adds up to big results.',
    'Success is the sum of small efforts, repeated day in and day out.',
    'Study while others are sleeping; work while others are loafing.',
    'It always seems impossible until it is done.',
    'Discipline is choosing between what you want now and what you want most.',
  ];
  static const List<String> _quotesId = [
    'Hal indah dari belajar adalah tidak ada seorang pun yang bisa mengambilnya darimu.',
    'Kemajuan kecil setiap hari akan menjadi hasil yang besar.',
    'Kesuksesan adalah jumlah dari usaha-usaha kecil yang diulang setiap hari.',
    'Belajarlah saat orang lain tidur; bekerjalah saat orang lain bermalas-malasan.',
    'Semuanya selalu tampak mustahil sampai akhirnya selesai dikerjakan.',
    'Disiplin adalah memilih antara apa yang kamu inginkan sekarang dan apa yang paling kamu inginkan.',
  ];

  // ===========================================================================
  // ENGLISH
  // ===========================================================================
  static const Map<String, String> _en = {
    // --- umum
    'app.name': 'StudyBuddy',
    'common.cancel': 'Cancel',
    'common.save': 'Save',
    'common.reset': 'Reset',
    'common.delete': 'Delete',
    'common.edit': 'Edit',
    'common.add': 'Add',
    'common.seeAll': 'See all >',
    'common.student': 'Student',
    'common.today': 'Today',
    'common.tomorrow': 'Tomorrow',
    'common.yesterday': 'Yesterday',
    'common.hoursUnit': 'h',
    'common.minutesUnit': 'm',
    'common.am': 'AM',
    'common.pm': 'PM',

    // --- navigasi
    'nav.dashboard': 'Dashboard',
    'nav.calendar': 'Calendar',
    'nav.tasks': 'Tasks',
    'nav.groups': 'Groups',
    'nav.analytics': 'Analytics',
    'nav.settings': 'Settings',

    // --- validasi form
    'val.emailRequired': 'Email is required',
    'val.emailInvalid': 'Enter a valid email address',
    'val.passwordRequired': 'Password is required',
    'val.passwordMin': 'Minimum 6 characters',
    'val.fullNameRequired': 'Full name is required',

    // --- label umum form
    'field.email': 'Email',
    'field.password': 'Password',
    'field.fullName': 'Full Name',

    // --- prioritas & status
    'priority.high': 'High',
    'priority.medium': 'Medium',
    'priority.low': 'Low',
    'status.notStarted': 'Not Started',
    'status.inProgress': 'In Progress',
    'status.completed': 'Completed',

    // --- kategori acara
    'cat.Class': 'Class',
    'cat.Study': 'Study',
    'cat.Meeting': 'Meeting',
    'cat.Exam': 'Exam',
    'cat.Other': 'Other',

    // --- label waktu relatif
    'due.overdue': 'Overdue',
    'due.today': 'Due today',
    'due.tomorrow': 'Due tomorrow',
    'due.inDays': 'Due in {n} days',
    'when.today': 'Today, {time}',
    'when.tomorrow': 'Tomorrow, {time}',
    'active.justNow': 'Active Just now',
    'active.minutes': 'Active {n} minutes ago',
    'active.hour': 'Active {n} hour ago',
    'active.hours': 'Active {n} hours ago',
    'active.yesterday': 'Active Yesterday',
    'active.days': 'Active {n} days ago',

    // --- dashboard
    'dash.hello': 'Hello, {name}!',
    'dash.addTask': 'Add Task',
    'dash.tasksCompleted': 'Tasks Completed',
    'dash.studyHours': 'Study Hours',
    'dash.courses': 'Courses',
    'dash.upcomingAssignments': 'Upcoming Assignments',
    'dash.noAssignments': 'All caught up! No pending assignments.',
    'dash.upcomingEvents': 'Upcoming Events',
    'dash.noEvents': 'No upcoming events.',
    'dash.studyBuddies': 'Study Buddies',
    'dash.studyGroups': 'Study Groups',

    // --- onboarding
    'onb.1.title': 'Track Your Academic Journey',
    'onb.1.sub':
        'Keep all your assignments, exams, and study sessions organized in one place.',
    'onb.2.title': 'Never Miss a Deadline',
    'onb.2.sub':
        "Get reminders for upcoming assignments and exams so you're always prepared.",
    'onb.3.title': 'Collaborate with Classmates',
    'onb.3.sub': 'Create study groups, share notes, and work on projects together.',
    'onb.4.title': 'Achieve Your Academic Goals',
    'onb.4.sub':
        'Track your progress and celebrate your academic achievements along the way.',
    'onb.next': 'Next',
    'onb.getStarted': 'Get Started',
    'onb.skip': 'Skip',

    // --- login
    'login.title': 'Log In',
    'login.subtitle': 'Login on StudyBuddy to boost your academic success',
    'login.emailHint': 'Enter your email address',
    'login.passwordHint': 'Enter your password',
    'login.wrong': 'Incorrect email or password.',
    'login.noAccount': 'Create an account? ',
    'login.signUp': 'Sign up',

    // --- buat akun
    'reg.title': 'Create Account',
    'reg.subtitle': 'Join StudyBuddy to boost your academic success',
    'reg.fullNameHint': 'Enter your full name',
    'reg.emailHint': 'Enter your email address',
    'reg.passwordHint': 'Create a password',
    'reg.haveAccount': 'Already have an account? ',
    'reg.logIn': 'Log in',
    'reg.terms':
        'By creating an account, you agree to our\nTerms of Service and Privacy Policy.',

    // --- settings
    'set.title': 'Settings',
    'set.theme': 'Theme',
    'set.light': 'Light Mode',
    'set.dark': 'Dark Mode',
    'set.system': 'System Default',
    'set.language': 'Language',
    'set.languageSub': 'Choose the app language',
    'set.notifications': 'Notifications',
    'set.push': 'Push Notifications',
    'set.pushSub': 'Receive reminders for upcoming deadlines and events',
    'set.email': 'Email Notifications',
    'set.emailSub': 'Receive weekly summaries and important updates',
    'set.sound': 'Sound Effects',
    'set.soundSub': 'Play sounds for notifications and actions',
    'set.account': 'Account',
    'set.editProfile': 'Edit Profile',
    'set.privacy': 'Privacy & Security',
    'set.privacyBody':
        'StudyBuddy works offline. Your account, tasks, events, groups and settings are stored only on this device. Nothing is sent to any server.',
    'set.resetTitle': 'Delete all data?',
    'set.resetBody':
        'All tasks, events, class schedules, groups and streak will be deleted and the app will be empty again. Your account and theme are kept.',
    'set.resetDone': 'All data deleted.',
    'set.resetButton': 'Delete all data',
    'set.logoutTitle': 'Log out?',
    'set.logoutBody': 'Your data stays saved on this device.',
    'set.logout': 'Log Out',
    'set.fullNameHint': 'Full name',

    // --- tugas
    'task.deleted': '"{title}" deleted',
    'task.undo': 'Undo',
    'task.search': 'Search tasks...',
    'task.filterAll': 'All ({n})',
    'task.filterNotStarted': 'Not Started ({n})',
    'task.filterInProgress': 'In Progress ({n})',
    'task.filterCompleted': 'Completed ({n})',
    'task.emptySearch': 'No tasks match your search',
    'task.emptyNone': 'No tasks yet',
    'task.emptySearchHint': 'Try a different keyword or filter.',
    'task.emptyNoneHint': 'Tap "Add Task" to create your first one.',

    // --- form tugas
    'tf.deleteTitle': 'Delete task?',
    'tf.deleteBody': '"{title}" will be removed permanently.',
    'tf.add': 'Add Task',
    'tf.edit': 'Edit Task',
    'tf.saveChanges': 'Save Changes',
    'tf.delete': 'Delete Task',
    'tf.title': 'Task title',
    'tf.titleHint': 'e.g. Practicum report 4',
    'tf.titleRequired': 'Title is required',
    'tf.course': 'Course',
    'tf.courseHint': 'e.g. Cryptography and Steganography',
    'tf.courseRequired': 'Course is required',
    'tf.priority': 'Priority',
    'tf.dueDate': 'Due date',
    'tf.estimate': 'Estimated study time',
    'tf.status': 'Status',

    // --- kalender
    'cal.addEvent': 'Add Event',
    'cal.eventsFor': 'Events for {date}',
    'cal.eventsWeek': 'Events this week',
    'cal.emptyWeek': 'No events scheduled this week',
    'cal.emptyDay': 'No events scheduled for this day',
    'cal.month': 'Month',
    'cal.week': 'Week',
    'cal.day': 'Day',

    // --- form acara
    'ev.add': 'Add Event',
    'ev.edit': 'Edit Event',
    'ev.saveChanges': 'Save Changes',
    'ev.delete': 'Delete Event',
    'ev.deleteTitle': 'Delete event?',
    'ev.deleteBody': '"{title}" will be removed permanently.',
    'ev.title': 'Title',
    'ev.titleHint': 'e.g. Cryptography lecture',
    'ev.titleRequired': 'Title is required',
    'ev.details': 'Details (optional)',
    'ev.detailsHint': 'Room, lecturer, topic...',
    'ev.date': 'Date',
    'ev.startTime': 'Start time',
    'ev.category': 'Category',
    'ev.fromSchedule': 'Class schedule',
    'ev.rosterNote':
        'This meeting comes from your class schedule. Changes here only affect this date.',
    'ev.deleteRosterBody':
        '"{title}" on this date will be removed. Other meetings stay.',

    // --- jadwal kuliah (roster)
    'sch.title': 'Class Schedule',
    'sch.addSemester': 'Add Semester',
    'sch.emptyTitle': 'No semester yet',
    'sch.emptyHint':
        'Create a semester and add your courses once. Every class meeting then appears in your calendar automatically.',
    'sch.statusActive': 'Ongoing',
    'sch.statusUpcoming': 'Upcoming',
    'sch.statusEnded': 'Ended',
    'sch.summary': '{c} courses  •  {m} meetings in calendar',
    'sch.courses': 'Courses',
    'sch.addCourse': 'Add Course',
    'sch.noCourses':
        'No courses yet. Add your first course and its weekly schedule.',
    'sch.editSemester': 'Edit semester',
    'sch.semAdd': 'Add Semester',
    'sch.semEdit': 'Edit Semester',
    'sch.semName': 'Semester name',
    'sch.semNameHint': 'e.g. Semester 5 - Odd 2026/2027',
    'sch.semNameRequired': 'Semester name is required',
    'sch.startDate': 'Start date',
    'sch.endDate': 'End date',
    'sch.dateOrder': 'End date must be on or after the start date',
    'sch.dateSpan': 'A semester can be at most {n} days long',
    'sch.saveSemester': 'Save Semester',
    'sch.deleteSemester': 'Delete Semester',
    'sch.deleteSemTitle': 'Delete semester?',
    'sch.deleteSemBody':
        '"{name}" and all its class meetings in the calendar will be removed. Events you added manually are not affected.',
    'sch.semNotFound': 'Semester not found',
    'sch.courseAdd': 'Add Course',
    'sch.courseEdit': 'Edit Course',
    'sch.courseName': 'Course name',
    'sch.courseNameHint': 'e.g. Cryptography and Steganography',
    'sch.courseNameRequired': 'Course name is required',
    'sch.courseCode': 'Course code (optional)',
    'sch.lecturer': 'Lecturer (optional)',
    'sch.slots': 'Weekly schedule',
    'sch.slotN': 'Meeting {n}',
    'sch.addSlot': 'Add another time',
    'sch.removeSlot': 'Remove this time',
    'sch.day': 'Day',
    'sch.start': 'Start',
    'sch.end': 'End (optional)',
    'sch.endNone': 'Not set',
    'sch.room': 'Room (optional)',
    'sch.roomHint': 'e.g. Lecture Room 1.10',
    'sch.endAfterStart': 'End time must be after the start time',
    'sch.saveCourse': 'Save Course',
    'sch.deleteCourse': 'Delete Course',
    'sch.deleteCourseTitle': 'Delete course?',
    'sch.deleteCourseBody':
        '"{name}" and its meetings will be removed from the calendar.',
    'sch.entry': 'Class schedule',
    'sch.entryHint': 'Manage your courses and weekly times',
    'sch.entryEmptyHint': 'Start here: add your semester and courses',
    'ev.editSchedule': 'Edit class schedule',
    'ev.editScheduleHint':
        'Change the course name, day, time or room for every week.',
    'set.schedule': 'Class Schedule',
    'set.scheduleSub': 'Semesters and weekly courses',

    // --- kelompok
    'grp.title': 'Study Groups',
    'grp.create': 'Create Group',
    'grp.emptyTitle': 'No study groups yet',
    'grp.emptyHint': 'Tap "Create Group" to start one.',
    'grp.name': 'Group name',
    'grp.nameHint': 'e.g. Cryptography Study Group',
    'grp.nameRequired': 'Group name is required',
    'grp.code': 'Course code',
    'grp.codeHint': 'e.g. INF3253',
    'grp.codeRequired': 'Course code is required',
    'grp.members': 'Members (optional, separated by commas)',
    'grp.membersHint': 'e.g. Aisyah Rahma, Rizky Maulana',

    // --- detail kelompok
    'gd.addMember': 'Add member',
    'gd.fullName': 'Full name',
    'gd.newAgenda': 'New agenda',
    'gd.agendaHint': 'e.g. Review chapter 5',
    'gd.deleteTitle': 'Delete group?',
    'gd.deleteBody': '"{name}" and its notes and agenda will be removed.',
    'gd.notFound': 'Group not found',
    'gd.deleteTooltip': 'Delete group',
    'gd.members': 'Members ({n})',
    'gd.noMembers': 'No members yet.',
    'gd.agenda': 'Meeting Agenda',
    'gd.noAgenda': 'No agenda yet. Add your next meeting.',
    'gd.notes': 'Shared Notes',
    'gd.noteHint': 'Write a note for the group...',
    'gd.noNotes': 'No notes yet.',

    // --- analitik
    'ana.streak': 'Study Streak',
    'ana.streakValue': '{n} days',
    'ana.completionRate': 'Completion Rate',
    'ana.totalHours': 'Total Hours',
    'ana.tabTime': 'Study Time',
    'ana.tabTasks': 'Tasks',
    'ana.tabDist': 'Distribution',
    'ana.last7': 'Last 7 days',
    'ana.noTime': 'No study time recorded this week.',
    'ana.totalWeek': 'Total this week: {t}',
    'ana.byCourse': 'By course',
    'ana.emptyByCourse': 'Complete a task to see study time per course.',
    'ana.progressByCourse': 'Progress by course',
    'ana.noTasks': 'No tasks yet.',
    'ana.done': '{a}/{b} done',
    'ana.overall': '{a} of {b} tasks completed overall.',
    'ana.byPriority': 'Tasks by priority',
    'ana.tasksCount': '{n} tasks  ({pct}%)',
    'ana.total': 'Total: {n} tasks',

    // --- date/time picker
    'picker.ok': 'OK',
    'picker.date': 'Select date',
    'picker.time': 'Select time',
  };

  // ===========================================================================
  // BAHASA INDONESIA (default)
  // ===========================================================================
  static const Map<String, String> _id = {
    // --- umum
    'app.name': 'StudyBuddy',
    'common.cancel': 'Batal',
    'common.save': 'Simpan',
    'common.reset': 'Atur Ulang',
    'common.delete': 'Hapus',
    'common.edit': 'Ubah',
    'common.add': 'Tambah',
    'common.seeAll': 'Lihat semua >',
    'common.student': 'Mahasiswa',
    'common.today': 'Hari ini',
    'common.tomorrow': 'Besok',
    'common.yesterday': 'Kemarin',
    'common.hoursUnit': 'j',
    'common.minutesUnit': 'm',
    'common.am': 'AM',
    'common.pm': 'PM',

    // --- navigasi
    'nav.dashboard': 'Beranda',
    'nav.calendar': 'Kalender',
    'nav.tasks': 'Tugas',
    'nav.groups': 'Kelompok',
    'nav.analytics': 'Analitik',
    'nav.settings': 'Pengaturan',

    // --- validasi form
    'val.emailRequired': 'Email wajib diisi',
    'val.emailInvalid': 'Masukkan alamat email yang valid',
    'val.passwordRequired': 'Kata sandi wajib diisi',
    'val.passwordMin': 'Minimal 6 karakter',
    'val.fullNameRequired': 'Nama lengkap wajib diisi',

    // --- label umum form
    'field.email': 'Email',
    'field.password': 'Kata Sandi',
    'field.fullName': 'Nama Lengkap',

    // --- prioritas & status
    'priority.high': 'Tinggi',
    'priority.medium': 'Sedang',
    'priority.low': 'Rendah',
    'status.notStarted': 'Belum Mulai',
    'status.inProgress': 'Dikerjakan',
    'status.completed': 'Selesai',

    // --- kategori acara
    'cat.Class': 'Kuliah',
    'cat.Study': 'Belajar',
    'cat.Meeting': 'Pertemuan',
    'cat.Exam': 'Ujian',
    'cat.Other': 'Lainnya',

    // --- label waktu relatif
    'due.overdue': 'Terlambat',
    'due.today': 'Tenggat hari ini',
    'due.tomorrow': 'Tenggat besok',
    'due.inDays': 'Tenggat {n} hari lagi',
    'when.today': 'Hari ini, {time}',
    'when.tomorrow': 'Besok, {time}',
    'active.justNow': 'Aktif baru saja',
    'active.minutes': 'Aktif {n} menit lalu',
    'active.hour': 'Aktif {n} jam lalu',
    'active.hours': 'Aktif {n} jam lalu',
    'active.yesterday': 'Aktif kemarin',
    'active.days': 'Aktif {n} hari lalu',

    // --- dashboard
    'dash.hello': 'Halo, {name}!',
    'dash.addTask': 'Tambah Tugas',
    'dash.tasksCompleted': 'Tugas Selesai',
    'dash.studyHours': 'Jam Belajar',
    'dash.courses': 'Mata Kuliah',
    'dash.upcomingAssignments': 'Tugas Mendatang',
    'dash.noAssignments': 'Semua beres! Tidak ada tugas tertunda.',
    'dash.upcomingEvents': 'Acara Mendatang',
    'dash.noEvents': 'Tidak ada acara mendatang.',
    'dash.studyBuddies': 'Teman Belajar',
    'dash.studyGroups': 'Kelompok Belajar',

    // --- onboarding
    'onb.1.title': 'Pantau Perjalanan Akademikmu',
    'onb.1.sub':
        'Simpan semua tugas, ujian, dan sesi belajar dalam satu tempat yang rapi.',
    'onb.2.title': 'Jangan Lewatkan Tenggat',
    'onb.2.sub':
        'Dapatkan pengingat tugas dan ujian mendatang agar kamu selalu siap.',
    'onb.3.title': 'Berkolaborasi dengan Teman Kuliah',
    'onb.3.sub':
        'Buat kelompok belajar, bagikan catatan, dan kerjakan proyek bersama.',
    'onb.4.title': 'Capai Target Akademikmu',
    'onb.4.sub':
        'Pantau kemajuanmu dan rayakan setiap pencapaian akademik di sepanjang jalan.',
    'onb.next': 'Lanjut',
    'onb.getStarted': 'Mulai',
    'onb.skip': 'Lewati',

    // --- login
    'login.title': 'Masuk',
    'login.subtitle': 'Masuk ke StudyBuddy untuk meningkatkan prestasi akademikmu',
    'login.emailHint': 'Masukkan alamat email',
    'login.passwordHint': 'Masukkan kata sandi',
    'login.wrong': 'Email atau kata sandi salah.',
    'login.noAccount': 'Belum punya akun? ',
    'login.signUp': 'Daftar',

    // --- buat akun
    'reg.title': 'Buat Akun',
    'reg.subtitle': 'Gabung StudyBuddy untuk meningkatkan prestasi akademikmu',
    'reg.fullNameHint': 'Masukkan nama lengkap',
    'reg.emailHint': 'Masukkan alamat email',
    'reg.passwordHint': 'Buat kata sandi',
    'reg.haveAccount': 'Sudah punya akun? ',
    'reg.logIn': 'Masuk',
    'reg.terms':
        'Dengan membuat akun, kamu menyetujui\nKetentuan Layanan dan Kebijakan Privasi kami.',

    // --- settings
    'set.title': 'Pengaturan',
    'set.theme': 'Tema',
    'set.light': 'Mode Terang',
    'set.dark': 'Mode Gelap',
    'set.system': 'Ikuti Sistem',
    'set.language': 'Bahasa',
    'set.languageSub': 'Pilih bahasa aplikasi',
    'set.notifications': 'Notifikasi',
    'set.push': 'Notifikasi Push',
    'set.pushSub': 'Terima pengingat tenggat dan acara mendatang',
    'set.email': 'Notifikasi Email',
    'set.emailSub': 'Terima ringkasan mingguan dan pembaruan penting',
    'set.sound': 'Efek Suara',
    'set.soundSub': 'Putar suara untuk notifikasi dan aksi',
    'set.account': 'Akun',
    'set.editProfile': 'Ubah Profil',
    'set.privacy': 'Privasi & Keamanan',
    'set.privacyBody':
        'StudyBuddy bekerja secara offline. Akun, tugas, acara, kelompok, dan pengaturanmu hanya disimpan di perangkat ini. Tidak ada data yang dikirim ke server mana pun.',
    'set.resetTitle': 'Hapus semua data?',
    'set.resetBody':
        'Semua tugas, acara, jadwal kuliah, kelompok, dan streak akan dihapus sehingga aplikasi kosong kembali. Akun dan tema tetap tersimpan.',
    'set.resetDone': 'Semua data dihapus.',
    'set.resetButton': 'Hapus semua data',
    'set.logoutTitle': 'Keluar?',
    'set.logoutBody': 'Datamu tetap tersimpan di perangkat ini.',
    'set.logout': 'Keluar',
    'set.fullNameHint': 'Nama lengkap',

    // --- tugas
    'task.deleted': '"{title}" dihapus',
    'task.undo': 'Urungkan',
    'task.search': 'Cari tugas...',
    'task.filterAll': 'Semua ({n})',
    'task.filterNotStarted': 'Belum Mulai ({n})',
    'task.filterInProgress': 'Dikerjakan ({n})',
    'task.filterCompleted': 'Selesai ({n})',
    'task.emptySearch': 'Tidak ada tugas yang cocok',
    'task.emptyNone': 'Belum ada tugas',
    'task.emptySearchHint': 'Coba kata kunci atau filter lain.',
    'task.emptyNoneHint': 'Ketuk "Tambah Tugas" untuk membuat tugas pertamamu.',

    // --- form tugas
    'tf.deleteTitle': 'Hapus tugas?',
    'tf.deleteBody': '"{title}" akan dihapus permanen.',
    'tf.add': 'Tambah Tugas',
    'tf.edit': 'Ubah Tugas',
    'tf.saveChanges': 'Simpan Perubahan',
    'tf.delete': 'Hapus Tugas',
    'tf.title': 'Judul tugas',
    'tf.titleHint': 'mis. Laporan praktikum 4',
    'tf.titleRequired': 'Judul wajib diisi',
    'tf.course': 'Mata kuliah',
    'tf.courseHint': 'mis. Kriptografi dan Steganografi',
    'tf.courseRequired': 'Mata kuliah wajib diisi',
    'tf.priority': 'Prioritas',
    'tf.dueDate': 'Tenggat',
    'tf.estimate': 'Perkiraan waktu belajar',
    'tf.status': 'Status',

    // --- kalender
    'cal.addEvent': 'Tambah Acara',
    'cal.eventsFor': 'Acara pada {date}',
    'cal.eventsWeek': 'Acara minggu ini',
    'cal.emptyWeek': 'Tidak ada acara minggu ini',
    'cal.emptyDay': 'Tidak ada acara pada hari ini',
    'cal.month': 'Bulan',
    'cal.week': 'Minggu',
    'cal.day': 'Hari',

    // --- form acara
    'ev.add': 'Tambah Acara',
    'ev.edit': 'Ubah Acara',
    'ev.saveChanges': 'Simpan Perubahan',
    'ev.delete': 'Hapus Acara',
    'ev.deleteTitle': 'Hapus acara?',
    'ev.deleteBody': '"{title}" akan dihapus permanen.',
    'ev.title': 'Judul',
    'ev.titleHint': 'mis. Kuliah Kriptografi',
    'ev.titleRequired': 'Judul wajib diisi',
    'ev.details': 'Keterangan (opsional)',
    'ev.detailsHint': 'Ruangan, dosen, topik...',
    'ev.date': 'Tanggal',
    'ev.startTime': 'Jam mulai',
    'ev.category': 'Kategori',
    'ev.fromSchedule': 'Jadwal kuliah',
    'ev.rosterNote':
        'Pertemuan ini berasal dari jadwal kuliah. Perubahan di sini hanya berlaku untuk tanggal ini.',
    'ev.deleteRosterBody':
        '"{title}" pada tanggal ini akan dihapus. Pertemuan lain tetap ada.',

    // --- jadwal kuliah (roster)
    'sch.title': 'Jadwal Kuliah',
    'sch.addSemester': 'Tambah Semester',
    'sch.emptyTitle': 'Belum ada semester',
    'sch.emptyHint':
        'Buat semester lalu isi mata kuliahmu sekali saja. Setiap pertemuan kuliah akan muncul otomatis di kalender.',
    'sch.statusActive': 'Berlangsung',
    'sch.statusUpcoming': 'Akan datang',
    'sch.statusEnded': 'Selesai',
    'sch.summary': '{c} mata kuliah  •  {m} pertemuan di kalender',
    'sch.courses': 'Mata Kuliah',
    'sch.addCourse': 'Tambah Mata Kuliah',
    'sch.noCourses':
        'Belum ada mata kuliah. Tambahkan mata kuliah pertamamu beserta jadwal mingguannya.',
    'sch.editSemester': 'Ubah semester',
    'sch.semAdd': 'Tambah Semester',
    'sch.semEdit': 'Ubah Semester',
    'sch.semName': 'Nama semester',
    'sch.semNameHint': 'mis. Semester 5 - Ganjil 2026/2027',
    'sch.semNameRequired': 'Nama semester wajib diisi',
    'sch.startDate': 'Tanggal mulai',
    'sch.endDate': 'Tanggal selesai',
    'sch.dateOrder': 'Tanggal selesai harus sama dengan atau setelah tanggal mulai',
    'sch.dateSpan': 'Satu semester maksimal {n} hari',
    'sch.saveSemester': 'Simpan Semester',
    'sch.deleteSemester': 'Hapus Semester',
    'sch.deleteSemTitle': 'Hapus semester?',
    'sch.deleteSemBody':
        '"{name}" beserta semua pertemuan kuliahnya di kalender akan dihapus. Acara yang kamu tambah manual tidak terpengaruh.',
    'sch.semNotFound': 'Semester tidak ditemukan',
    'sch.courseAdd': 'Tambah Mata Kuliah',
    'sch.courseEdit': 'Ubah Mata Kuliah',
    'sch.courseName': 'Nama mata kuliah',
    'sch.courseNameHint': 'mis. Kriptografi dan Steganografi',
    'sch.courseNameRequired': 'Nama mata kuliah wajib diisi',
    'sch.courseCode': 'Kode mata kuliah (opsional)',
    'sch.lecturer': 'Dosen (opsional)',
    'sch.slots': 'Jadwal mingguan',
    'sch.slotN': 'Pertemuan {n}',
    'sch.addSlot': 'Tambah jam lain',
    'sch.removeSlot': 'Hapus jam ini',
    'sch.day': 'Hari',
    'sch.start': 'Mulai',
    'sch.end': 'Selesai (opsional)',
    'sch.endNone': 'Tidak diatur',
    'sch.room': 'Ruangan (opsional)',
    'sch.roomHint': 'mis. Ruang Kuliah 1.10',
    'sch.endAfterStart': 'Jam selesai harus setelah jam mulai',
    'sch.saveCourse': 'Simpan Mata Kuliah',
    'sch.deleteCourse': 'Hapus Mata Kuliah',
    'sch.deleteCourseTitle': 'Hapus mata kuliah?',
    'sch.deleteCourseBody':
        '"{name}" beserta pertemuannya akan dihapus dari kalender.',
    'sch.entry': 'Jadwal kuliah',
    'sch.entryHint': 'Kelola mata kuliah dan jam mingguan',
    'sch.entryEmptyHint': 'Mulai di sini: tambahkan semester dan mata kuliah',
    'ev.editSchedule': 'Ubah jadwal kuliah',
    'ev.editScheduleHint':
        'Ubah nama, hari, jam, atau ruang untuk semua minggu.',
    'set.schedule': 'Jadwal Kuliah',
    'set.scheduleSub': 'Semester dan mata kuliah mingguan',

    // --- kelompok
    'grp.title': 'Kelompok Belajar',
    'grp.create': 'Buat Kelompok',
    'grp.emptyTitle': 'Belum ada kelompok belajar',
    'grp.emptyHint': 'Ketuk "Buat Kelompok" untuk memulai.',
    'grp.name': 'Nama kelompok',
    'grp.nameHint': 'mis. Kelompok Kriptografi',
    'grp.nameRequired': 'Nama kelompok wajib diisi',
    'grp.code': 'Kode mata kuliah',
    'grp.codeHint': 'mis. INF3253',
    'grp.codeRequired': 'Kode mata kuliah wajib diisi',
    'grp.members': 'Anggota (opsional, pisahkan dengan koma)',
    'grp.membersHint': 'mis. Aisyah Rahma, Rizky Maulana',

    // --- detail kelompok
    'gd.addMember': 'Tambah anggota',
    'gd.fullName': 'Nama lengkap',
    'gd.newAgenda': 'Agenda baru',
    'gd.agendaHint': 'mis. Bahas bab 5',
    'gd.deleteTitle': 'Hapus kelompok?',
    'gd.deleteBody': '"{name}" beserta catatan dan agendanya akan dihapus.',
    'gd.notFound': 'Kelompok tidak ditemukan',
    'gd.deleteTooltip': 'Hapus kelompok',
    'gd.members': 'Anggota ({n})',
    'gd.noMembers': 'Belum ada anggota.',
    'gd.agenda': 'Agenda Pertemuan',
    'gd.noAgenda': 'Belum ada agenda. Tambahkan pertemuan berikutnya.',
    'gd.notes': 'Catatan Bersama',
    'gd.noteHint': 'Tulis catatan untuk kelompok...',
    'gd.noNotes': 'Belum ada catatan.',

    // --- analitik
    'ana.streak': 'Rentetan Belajar',
    'ana.streakValue': '{n} hari',
    'ana.completionRate': 'Tingkat Penyelesaian',
    'ana.totalHours': 'Total Jam',
    'ana.tabTime': 'Waktu Belajar',
    'ana.tabTasks': 'Tugas',
    'ana.tabDist': 'Distribusi',
    'ana.last7': '7 hari terakhir',
    'ana.noTime': 'Belum ada waktu belajar tercatat minggu ini.',
    'ana.totalWeek': 'Total minggu ini: {t}',
    'ana.byCourse': 'Per mata kuliah',
    'ana.emptyByCourse': 'Selesaikan tugas untuk melihat waktu belajar per mata kuliah.',
    'ana.progressByCourse': 'Kemajuan per mata kuliah',
    'ana.noTasks': 'Belum ada tugas.',
    'ana.done': '{a}/{b} selesai',
    'ana.overall': '{a} dari {b} tugas selesai secara keseluruhan.',
    'ana.byPriority': 'Tugas berdasarkan prioritas',
    'ana.tasksCount': '{n} tugas  ({pct}%)',
    'ana.total': 'Total: {n} tugas',

    // --- date/time picker
    'picker.ok': 'OK',
    'picker.date': 'Pilih tanggal',
    'picker.time': 'Pilih jam',
  };
}
