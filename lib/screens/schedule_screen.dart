import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../models/semester.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/course_form_sheet.dart';
import '../widgets/primary_action_button.dart';
import '../widgets/semester_form_sheet.dart';

String _dateRange(Semester s) =>
    '${formatLongDate(s.startDate)} - ${formatLongDate(s.endDate)}';

/// "Senin, 14:00 - 15:40  •  Ruang Kuliah 1.10"
String _slotLabel(ScheduleSlot s) {
  final end = s.endMinutes == null ? '' : ' - ${formatMinutesOfDay(s.endMinutes!)}';
  final room = s.room.trim().isEmpty ? '' : '  •  ${s.room.trim()}';
  return '${S.weekdays[s.weekday - 1]}, ${formatMinutesOfDay(s.startMinutes)}$end$room';
}

/// Urutkan mata kuliah menurut hari & jam pertemuan paling awal.
List<ScheduleCourse> _sortedCourses(Semester s) {
  int key(ScheduleCourse c) {
    if (c.slots.isEmpty) return 1 << 30;
    return c.slots
        .map((x) => x.weekday * 10000 + x.startMinutes)
        .reduce((a, b) => a < b ? a : b);
  }

  final list = [...s.courses]..sort((a, b) => key(a).compareTo(key(b)));
  return list;
}

/// Daftar semester. Dari sini jadwal kuliah diisi sekali dan acara kuliah
/// otomatis muncul di kalender setiap minggu.
class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final storage = StorageService.instance;

    return ListenableBuilder(
      listenable: storage,
      builder: (context, _) {
        final semesters = storage.semesters;
        return Scaffold(
          backgroundColor: p.background,
          appBar: AppBar(
            backgroundColor: p.background,
            foregroundColor: p.textPrimary,
            elevation: 0,
            scrolledUnderElevation: 0,
            title: Text(
              S.t('sch.title'),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: PrimaryActionButton(
                  label: S.t('sch.addSemester'),
                  onPressed: () => showSemesterFormSheet(context),
                ),
              ),
              const SizedBox(height: 16),
              if (semesters.isEmpty)
                _EmptyState(
                  title: S.t('sch.emptyTitle'),
                  hint: S.t('sch.emptyHint'),
                )
              else
                for (final s in semesters) _SemesterCard(semester: s),
            ],
          ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String title;
  final String hint;
  const _EmptyState({required this.title, required this.hint});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: AppTheme.cardDecoration(context),
      child: Column(
        children: [
          Icon(Icons.school_outlined, size: 40, color: p.textSecondary),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            hint,
            textAlign: TextAlign.center,
            style: TextStyle(color: p.textSecondary, fontSize: 14, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _SemesterCard extends StatelessWidget {
  final Semester semester;
  const _SemesterCard({required this.semester});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final storage = StorageService.instance;
    final today = dateOnly(DateTime.now());

    final String statusKey;
    final Color statusColor;
    if (semester.containsDay(today)) {
      statusKey = 'sch.statusActive';
      statusColor = AppColors.low;
    } else if (today.isBefore(semester.startDate)) {
      statusKey = 'sch.statusUpcoming';
      statusColor = AppColors.primary;
    } else {
      statusKey = 'sch.statusEnded';
      statusColor = p.textSecondary;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: p.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => SemesterDetailScreen(semesterId: semester.id),
            ),
          ),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: AppTheme.cardDecoration(context),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        semester.name,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _dateRange(semester),
                        style: TextStyle(color: p.textSecondary, fontSize: 13),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        S.t('sch.summary', {
                          'c': '${semester.courses.length}',
                          'm': '${storage.rosterEventCount(semester.id)}',
                        }),
                        style: TextStyle(color: p.textSecondary, fontSize: 13),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.tint(statusColor, 0.18),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          S.t(statusKey),
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: p.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Detail satu semester: ubah nama/rentang tanggal dan kelola mata kuliah
/// beserta jam mingguannya.
class SemesterDetailScreen extends StatelessWidget {
  final String semesterId;
  const SemesterDetailScreen({super.key, required this.semesterId});

  Future<void> _edit(BuildContext context, Semester s) async {
    final nav = Navigator.of(context);
    final deleted = await showSemesterFormSheet(context, semester: s);
    if (deleted == true) nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final storage = StorageService.instance;

    return ListenableBuilder(
      listenable: storage,
      builder: (context, _) {
        final s = storage.semesterById(semesterId);
        if (s == null) {
          return Scaffold(
            backgroundColor: p.background,
            appBar: AppBar(
              backgroundColor: p.background,
              foregroundColor: p.textPrimary,
              elevation: 0,
            ),
            body: Center(
              child: Text(S.t('sch.semNotFound'),
                  style: TextStyle(color: p.textSecondary)),
            ),
          );
        }

        final courses = _sortedCourses(s);
        return Scaffold(
          backgroundColor: p.background,
          appBar: AppBar(
            backgroundColor: p.background,
            foregroundColor: p.textPrimary,
            elevation: 0,
            scrolledUnderElevation: 0,
            title: Text(
              s.name,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            actions: [
              IconButton(
                tooltip: S.t('sch.editSemester'),
                onPressed: () => _edit(context, s),
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Text(
                _dateRange(s),
                style: TextStyle(color: p.textSecondary, fontSize: 14),
              ),
              const SizedBox(height: 4),
              Text(
                S.t('sch.summary', {
                  'c': '${s.courses.length}',
                  'm': '${storage.rosterEventCount(s.id)}',
                }),
                style: TextStyle(color: p.textSecondary, fontSize: 14),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      S.t('sch.courses'),
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  PrimaryActionButton(
                    label: S.t('common.add'),
                    onPressed: () =>
                        showCourseFormSheet(context, semesterId: s.id),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (courses.isEmpty)
                _EmptyState(
                  title: S.t('sch.addCourse'),
                  hint: S.t('sch.noCourses'),
                )
              else
                for (final c in courses)
                  _CourseCard(semesterId: s.id, course: c),
            ],
          ),
        );
      },
    );
  }
}

class _CourseCard extends StatelessWidget {
  final String semesterId;
  final ScheduleCourse course;
  const _CourseCard({required this.semesterId, required this.course});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final meta = [
      if (course.code.trim().isNotEmpty) course.code.trim(),
      if (course.lecturer.trim().isNotEmpty) course.lecturer.trim(),
    ].join('  •  ');
    final slots = [...course.slots]..sort((a, b) {
        final d = a.weekday.compareTo(b.weekday);
        return d != 0 ? d : a.startMinutes.compareTo(b.startMinutes);
      });

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: p.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => showCourseFormSheet(
            context,
            semesterId: semesterId,
            course: course,
          ),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: AppTheme.cardDecoration(context, radius: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  course.name,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (meta.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(meta,
                      style: TextStyle(color: p.textSecondary, fontSize: 12)),
                ],
                const SizedBox(height: 8),
                for (final sl in slots)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.schedule, size: 16, color: p.textSecondary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _slotLabel(sl),
                            style: TextStyle(
                                color: p.textPrimary, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
