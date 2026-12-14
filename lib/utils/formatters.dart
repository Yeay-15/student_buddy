// Helper tanggal, durasi, dan ID. Tanpa dependensi eksternal.
// Semua label mengikuti bahasa aktif (S.current).

import '../l10n/app_strings.dart';

int _idSeq = 0;

/// ID unik lokal.
String newId() => '${DateTime.now().microsecondsSinceEpoch}_${_idSeq++}';

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Selisih hari kalender (b - a), aman terhadap perubahan DST.
int daysBetween(DateTime a, DateTime b) {
  final ua = DateTime.utc(a.year, a.month, a.day);
  final ub = DateTime.utc(b.year, b.month, b.day);
  return ub.difference(ua).inDays;
}

/// Kunci hari untuk penyimpanan: yyyy-MM-dd
String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

bool get _isId => S.current == AppLang.id;

/// 150 -> "2h 30m" (id: "2j 30m"), 45 -> "45m", 120 -> "2h"
String formatDuration(int minutes) {
  final h = minutes ~/ 60;
  final m = minutes % 60;
  final hu = S.t('common.hoursUnit');
  final mu = S.t('common.minutesUnit');
  if (h == 0) return '$m$mu';
  if (m == 0) return '$h$hu';
  return '$h$hu $m$mu';
}

/// 900 -> "3:00 PM" (en) / "15:00" (id)
String formatMinutesOfDay(int minutes) {
  final h24 = (minutes ~/ 60) % 24;
  final m = minutes % 60;
  final mm = m.toString().padLeft(2, '0');
  if (_isId) return '${h24.toString().padLeft(2, '0')}:$mm';
  final suffix = h24 >= 12 ? S.t('common.pm') : S.t('common.am');
  final h12 = h24 % 12 == 0 ? 12 : h24 % 12;
  return '$h12:$mm $suffix';
}

/// en: "Thursday, May 15" / id: "Kamis, 15 Mei"
String formatFullDate(DateTime d) => _isId
    ? '${S.weekdays[d.weekday - 1]}, ${d.day} ${S.months[d.month - 1]}'
    : '${S.weekdays[d.weekday - 1]}, ${S.months[d.month - 1]} ${d.day}';

/// "May 2025" / "Mei 2025"
String formatMonthYear(DateTime d) => '${S.months[d.month - 1]} ${d.year}';

/// en: "May 15, 2025" / id: "15 Mei 2025"
String formatLongDate(DateTime d) => _isId
    ? '${d.day} ${S.months[d.month - 1]} ${d.year}'
    : '${S.months[d.month - 1]} ${d.day}, ${d.year}';

/// en: "5/14/2025" / id: "14/5/2025"
String formatShortDate(DateTime d) =>
    _isId ? '${d.day}/${d.month}/${d.year}' : '${d.month}/${d.day}/${d.year}';

/// "Monday" / "Senin"
String formatWeekday(DateTime d) => S.weekdays[d.weekday - 1];

/// Label tenggat: "Overdue", "Due today", "Due tomorrow", "Due in 3 days"
String formatDueLabel(DateTime due, {DateTime? now}) {
  final diff = daysBetween(now ?? DateTime.now(), due);
  if (diff < 0) return S.t('due.overdue');
  if (diff == 0) return S.t('due.today');
  if (diff == 1) return S.t('due.tomorrow');
  return S.t('due.inDays', {'n': '$diff'});
}

/// Label waktu acara relatif: "Today, 3:00 PM", "Tomorrow, ...", "Friday, ..."
String formatEventWhen(DateTime date, int startMinutes, {DateTime? now}) {
  final diff = daysBetween(now ?? DateTime.now(), date);
  final time = formatMinutesOfDay(startMinutes);
  if (diff == 0) return S.t('when.today', {'time': time});
  if (diff == 1) return S.t('when.tomorrow', {'time': time});
  if (diff > 1 && diff < 7) return '${formatWeekday(date)}, $time';
  return _isId ? '${date.day}/${date.month}, $time' : '${date.month}/${date.day}, $time';
}

/// "Active Just now", "Active 2 hours ago", "Active Yesterday", ...
String formatActivityLabel(DateTime time, {DateTime? now}) {
  final n = now ?? DateTime.now();
  final diff = n.difference(time);
  if (diff.inMinutes < 2) return S.t('active.justNow');
  if (diff.inMinutes < 60) {
    return S.t('active.minutes', {'n': '${diff.inMinutes}'});
  }
  if (diff.inHours < 24 && isSameDay(n, time)) {
    final h = diff.inHours;
    return S.t(h == 1 ? 'active.hour' : 'active.hours', {'n': '$h'});
  }
  final days = daysBetween(time, n);
  if (days <= 1) return S.t('active.yesterday');
  return S.t('active.days', {'n': '$days'});
}
