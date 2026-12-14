import 'package:material_ui/material_ui.dart';

import '../models/event_item.dart';
import '../l10n/app_strings.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/event_form_sheet.dart';
import '../widgets/primary_action_button.dart';
import '../widgets/screen_top_bar.dart';
import 'schedule_screen.dart';

enum _Mode { month, week, day }


class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _selected = dateOnly(DateTime.now());
  _Mode _mode = _Mode.month;

  /// Awal minggu (Minggu).
  DateTime get _weekStart => DateTime(
        _selected.year,
        _selected.month,
        _selected.day - (_selected.weekday % 7),
      );

  void _shift(int dir) {
    setState(() {
      switch (_mode) {
        case _Mode.month:
          final target = DateTime(_selected.year, _selected.month + dir, 1);
          final last = DateTime(target.year, target.month + 1, 0).day;
          _selected = DateTime(
            target.year,
            target.month,
            _selected.day > last ? last : _selected.day,
          );
        case _Mode.week:
          _selected = DateTime(
              _selected.year, _selected.month, _selected.day + 7 * dir);
        case _Mode.day:
          _selected =
              DateTime(_selected.year, _selected.month, _selected.day + dir);
      }
    });
  }

  String get _title {
    switch (_mode) {
      case _Mode.month:
        return formatMonthYear(_selected);
      case _Mode.week:
        final s = _weekStart;
        final e = DateTime(s.year, s.month, s.day + 6);
        final ms = S.monthsShort;
        return S.current == AppLang.id
            ? '${s.day} ${ms[s.month - 1]} - ${e.day} ${ms[e.month - 1]} ${e.year}'
            : '${ms[s.month - 1]} ${s.day} - ${ms[e.month - 1]} ${e.day}, ${e.year}';
      case _Mode.day:
        return formatLongDate(_selected);
    }
  }

  void _addEvent() => showEventFormSheet(context, initialDate: _selected);

  void _openSchedule() => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const ScheduleScreen()),
      );

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final storage = StorageService.instance;

    return ListenableBuilder(
      listenable: storage,
      builder: (context, _) {
        return Column(
          children: [
            ScreenTopBar(title: S.t('nav.calendar')),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          S.t('nav.calendar'),
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      PrimaryActionButton(
                        label: S.t('cal.addEvent'),
                        onPressed: _addEvent,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _ScheduleEntryCard(
                    isEmpty: storage.semesters.isEmpty,
                    onTap: _openSchedule,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () => _shift(-1),
                        icon: const Icon(Icons.chevron_left, size: 30),
                      ),
                      Flexible(
                        child: Text(
                          _title,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => _shift(1),
                        icon: const Icon(Icons.chevron_right, size: 30),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _ModeToggle(
                    mode: _mode,
                    onChanged: (m) => setState(() => _mode = m),
                  ),
                  const SizedBox(height: 16),
                  if (_mode != _Mode.day) ...[
                    Row(
                      children: [
                        for (final d in S.weekdaysShortSun)
                          Expanded(
                            child: Center(
                              child: Text(
                                d,
                                style: TextStyle(
                                  color: p.textSecondary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    _mode == _Mode.month
                        ? _buildMonthGrid(storage)
                        : _buildWeekStrip(storage),
                    const SizedBox(height: 20),
                  ],
                  if (_mode == _Mode.week)
                    _buildWeekEvents(storage)
                  else
                    _buildDayEvents(storage),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _cell(StorageService storage, DateTime date) {
    final today = dateOnly(DateTime.now());
    return Expanded(
      child: _DayCell(
        day: date.day,
        isToday: isSameDay(date, today),
        isSelected: isSameDay(date, _selected),
        hasEvent: storage.hasEventOn(date),
        onTap: () => setState(() => _selected = date),
      ),
    );
  }

  Widget _buildMonthGrid(StorageService storage) {
    final first = DateTime(_selected.year, _selected.month, 1);
    final leading = first.weekday % 7;
    final daysInMonth = DateTime(_selected.year, _selected.month + 1, 0).day;
    final rows = ((leading + daysInMonth) / 7).ceil();

    return Column(
      children: [
        for (var r = 0; r < rows; r++)
          Row(
            children: [
              for (var c = 0; c < 7; c++)
                () {
                  final dayNum = r * 7 + c - leading + 1;
                  if (dayNum < 1 || dayNum > daysInMonth) {
                    return const Expanded(child: SizedBox(height: 46));
                  }
                  return _cell(storage,
                      DateTime(_selected.year, _selected.month, dayNum));
                }(),
            ],
          ),
      ],
    );
  }

  Widget _buildWeekStrip(StorageService storage) {
    final start = _weekStart;
    return Row(
      children: [
        for (var i = 0; i < 7; i++)
          _cell(storage, DateTime(start.year, start.month, start.day + i)),
      ],
    );
  }

  Widget _buildDayEvents(StorageService storage) {
    final p = context.palette;
    final events = storage.eventsOn(_selected);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          S.t('cal.eventsFor', {'date': formatLongDate(_selected)}),
          style: TextStyle(
            color: p.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        if (events.isEmpty)
          _EmptyEvents(onAdd: _addEvent)
        else
          for (final e in events) _EventTile(event: e),
      ],
    );
  }

  Widget _buildWeekEvents(StorageService storage) {
    final p = context.palette;
    final start = _weekStart;
    final days = [
      for (var i = 0; i < 7; i++)
        DateTime(start.year, start.month, start.day + i),
    ];
    final withEvents =
        days.where((d) => storage.eventsOn(d).isNotEmpty).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          S.t('cal.eventsWeek'),
          style: TextStyle(
            color: p.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        if (withEvents.isEmpty)
          _EmptyEvents(onAdd: _addEvent, message: S.t('cal.emptyWeek'))
        else
          for (final d in withEvents) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 8, top: 4),
              child: Text(
                formatFullDate(d),
                style: TextStyle(
                  color: p.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            for (final e in storage.eventsOn(d)) _EventTile(event: e),
          ],
      ],
    );
  }
}

/// Pintu masuk yang jelas ke pengaturan jadwal kuliah (semester & mata kuliah).
/// Saat belum ada semester, kartu diberi garis biru agar mudah ditemukan.
class _ScheduleEntryCard extends StatelessWidget {
  final bool isEmpty;
  final VoidCallback onTap;
  const _ScheduleEntryCard({required this.isEmpty, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Material(
      color: p.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isEmpty ? AppColors.primary : p.border,
              width: isEmpty ? 1.4 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.tint(AppColors.primary, 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.edit_calendar_outlined,
                    color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      S.t('sch.entry'),
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      S.t(isEmpty ? 'sch.entryEmptyHint' : 'sch.entryHint'),
                      style: TextStyle(
                        color: p.textSecondary,
                        fontSize: 12.5,
                        height: 1.3,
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
    );
  }
}

class _ModeToggle extends StatelessWidget {
  final _Mode mode;
  final ValueChanged<_Mode> onChanged;
  const _ModeToggle({required this.mode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final labels = {
      _Mode.month: S.t('cal.month'),
      _Mode.week: S.t('cal.week'),
      _Mode.day: S.t('cal.day'),
    };
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          for (final m in _Mode.values)
            Expanded(
              child: InkWell(
                onTap: () => onChanged(m),
                child: Container(
                  height: 46,
                  alignment: Alignment.center,
                  color: mode == m
                      ? AppColors.tint(AppColors.primary, 0.15)
                      : Colors.transparent,
                  child: Text(
                    labels[m]!,
                    style: TextStyle(
                      color: mode == m ? AppColors.primary : p.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  final int day;
  final bool isToday;
  final bool isSelected;
  final bool hasEvent;
  final VoidCallback onTap;

  const _DayCell({
    required this.day,
    required this.isToday,
    required this.isSelected,
    required this.hasEvent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    Color? fill;
    Color textColor = p.textPrimary;
    if (isSelected) {
      fill = AppColors.primary;
      textColor = Colors.white;
    } else if (isToday) {
      fill = AppColors.tint(AppColors.primary, 0.25);
    }

    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: SizedBox(
        height: 46,
        child: Center(
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(shape: BoxShape.circle, color: fill),
                child: Text(
                  '$day',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (hasEvent)
                Positioned(
                  bottom: 1,
                  child: Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected ? Colors.white : AppColors.primary,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyEvents extends StatelessWidget {
  final VoidCallback onAdd;
  final String? message;
  const _EmptyEvents({
    required this.onAdd,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      children: [
        const SizedBox(height: 8),
        Text(message ?? S.t('cal.emptyDay'),
            style: TextStyle(color: p.textSecondary, fontSize: 14)),
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: onAdd,
          style: OutlinedButton.styleFrom(minimumSize: const Size(140, 44)),
          child: Text(S.t('cal.addEvent')),
        ),
      ],
    );
  }
}

class _EventTile extends StatelessWidget {
  final EventItem event;
  const _EventTile({required this.event});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final color = Color(event.colorValue);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: p.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => showEventFormSheet(context, event: event),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: p.border),
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 5,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(14),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 14),
                    child: SizedBox(
                      width: 66,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            event.timeLabel,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (event.endMinutes != null)
                            Text(
                              formatMinutesOfDay(event.endMinutes!),
                              style: TextStyle(
                                color: p.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            event.title,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (event.subtitle.isNotEmpty)
                            Text(
                              event.subtitle,
                              style: TextStyle(
                                  color: p.textSecondary, fontSize: 12),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.tint(color, 0.18),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (event.isRoster) ...[
                            Icon(Icons.repeat, size: 12, color: color),
                            const SizedBox(width: 4),
                          ],
                          Text(
                            S.t('cat.${event.category}'),
                            style: TextStyle(
                              color: color,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
