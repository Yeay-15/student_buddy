import 'package:material_ui/material_ui.dart';

import '../models/task_item.dart';
import '../l10n/app_strings.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/screen_top_bar.dart';

enum _Tab { time, tasks, distribution }

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  _Tab _tab = _Tab.time;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final storage = StorageService.instance;

    return ListenableBuilder(
      listenable: storage,
      builder: (context, _) {
        final rate = (storage.completionRate * 100).round();
        return Column(
          children: [
            ScreenTopBar(title: S.t('nav.analytics')),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                children: [
                  Text(
                    S.t('nav.analytics'),
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _MetricCard(
                          icon: Icons.local_fire_department_outlined,
                          color: AppColors.primary,
                          label: S.t('ana.streak'),
                          value: S.t('ana.streakValue', {'n': '${storage.studyStreak}'}),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _MetricCard(
                          icon: Icons.check_circle_outline,
                          color: AppColors.low,
                          label: S.t('ana.completionRate'),
                          value: '$rate%',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _MetricCard(
                          icon: Icons.trending_up,
                          color: AppColors.purple,
                          label: S.t('ana.totalHours'),
                          value: '${storage.studyHours.toStringAsFixed(1)}${S.t('common.hoursUnit')}',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      _TabChip(
                        label: S.t('ana.tabTime'),
                        icon: Icons.bar_chart,
                        selected: _tab == _Tab.time,
                        onTap: () => setState(() => _tab = _Tab.time),
                      ),
                      const SizedBox(width: 8),
                      _TabChip(
                        label: S.t('ana.tabTasks'),
                        icon: Icons.checklist,
                        selected: _tab == _Tab.tasks,
                        onTap: () => setState(() => _tab = _Tab.tasks),
                      ),
                      const SizedBox(width: 8),
                      _TabChip(
                        label: S.t('ana.tabDist'),
                        icon: Icons.pie_chart_outline,
                        selected: _tab == _Tab.distribution,
                        onTap: () =>
                            setState(() => _tab = _Tab.distribution),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: AppTheme.cardDecoration(context),
                    child: switch (_tab) {
                      _Tab.time => _StudyTimePanel(storage: storage),
                      _Tab.tasks => _TasksPanel(storage: storage),
                      _Tab.distribution =>
                        _DistributionPanel(storage: storage),
                    },
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _MetricCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  const _MetricCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
      decoration: AppTheme.cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: AppColors.tint(color, 0.18),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(height: 14),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: p.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _TabChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fg = selected ? AppColors.primary : p.textPrimary;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.tint(AppColors.primary, 0.15)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: selected ? AppColors.primary : p.border,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: fg),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: fg,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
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

/// Bar horizontal sederhana: label, nilai, dan bar proporsional.
class _BarRow extends StatelessWidget {
  final String label;
  final String valueText;
  final double fraction;
  final Color color;

  const _BarRow({
    required this.label,
    required this.valueText,
    required this.fraction,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                valueText,
                style: TextStyle(color: p.textSecondary, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: fraction.clamp(0.0, 1.0),
              minHeight: 8,
              color: color,
              backgroundColor: p.border,
            ),
          ),
        ],
      ),
    );
  }
}

class _PanelTitle extends StatelessWidget {
  final String text;
  const _PanelTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Text(
        text,
        style: TextStyle(
          color: context.palette.textPrimary,
          fontSize: 17,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _EmptyPanel extends StatelessWidget {
  final String text;
  const _EmptyPanel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(color: context.palette.textSecondary),
        ),
      ),
    );
  }
}

class _StudyTimePanel extends StatelessWidget {
  final StorageService storage;
  const _StudyTimePanel({required this.storage});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final mins = storage.minutesLast7Days();
    var maxM = 0;
    var total = 0;
    for (final m in mins) {
      if (m > maxM) maxM = m;
      total += m;
    }
    final today = dateOnly(DateTime.now());

    final byCourse = storage.minutesPerCourse.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final maxCourse = byCourse.isEmpty ? 0 : byCourse.first.value;

    const barMax = 110.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _PanelTitle(S.t('ana.last7')),
        SizedBox(
          height: 170,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        mins[i] == 0
                            ? ''
                            : '${(mins[i] / 60).toStringAsFixed(1)}${S.t('common.hoursUnit')}',
                        style: TextStyle(
                          color: p.textSecondary,
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 20,
                        height: maxM == 0
                            ? 4
                            : 4 + barMax * (mins[i] / maxM),
                        decoration: BoxDecoration(
                          color: i == 6
                              ? AppColors.primary
                              : AppColors.tint(AppColors.primary, 0.55),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        formatWeekday(DateTime(
                          today.year,
                          today.month,
                          today.day - (6 - i),
                        )).substring(0, 3),
                        style: TextStyle(
                          color: p.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          total == 0
              ? S.t('ana.noTime')
              : S.t('ana.totalWeek', {'t': formatDuration(total)}),
          style: TextStyle(color: p.textSecondary, fontSize: 13),
        ),
        const SizedBox(height: 22),
        _PanelTitle(S.t('ana.byCourse')),
        if (byCourse.isEmpty)
          _EmptyPanel(S.t('ana.emptyByCourse'))
        else
          for (final e in byCourse)
            _BarRow(
              label: e.key,
              valueText: formatDuration(e.value),
              fraction: maxCourse == 0 ? 0 : e.value / maxCourse,
              color: AppColors.purple,
            ),
      ],
    );
  }
}

class _TasksPanel extends StatelessWidget {
  final StorageService storage;
  const _TasksPanel({required this.storage});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final progress = storage.taskProgressPerCourse.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _PanelTitle(S.t('ana.progressByCourse')),
        if (progress.isEmpty)
          _EmptyPanel(S.t('ana.noTasks'))
        else
          for (final e in progress)
            _BarRow(
              label: e.key,
              valueText: S.t('ana.done', {'a': '${e.value[0]}', 'b': '${e.value[1]}'}),
              fraction: e.value[1] == 0 ? 0 : e.value[0] / e.value[1],
              color: AppColors.low,
            ),
        const SizedBox(height: 4),
        Text(
          S.t('ana.overall', {'a': '${storage.completedTasks}', 'b': '${storage.totalTasks}'}),
          style: TextStyle(color: p.textSecondary, fontSize: 13),
        ),
      ],
    );
  }
}

class _DistributionPanel extends StatelessWidget {
  final StorageService storage;
  const _DistributionPanel({required this.storage});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final dist = storage.priorityDistribution;
    final total = storage.totalTasks;

    if (total == 0) {
      return _EmptyPanel(S.t('ana.noTasks'));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _PanelTitle(S.t('ana.byPriority')),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            height: 16,
            child: Row(
              children: [
                for (final pr in TaskPriority.values)
                  if ((dist[pr] ?? 0) > 0)
                    Expanded(
                      flex: dist[pr]!,
                      child: Container(color: AppColors.priority(pr)),
                    ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        for (final pr in TaskPriority.values)
          _BarRow(
            label: pr.label,
            valueText:
                S.t('ana.tasksCount', {
              'n': '${dist[pr] ?? 0}',
              'pct': '${(((dist[pr] ?? 0) / total) * 100).round()}',
            }),
            fraction: (dist[pr] ?? 0) / total,
            color: AppColors.priority(pr),
          ),
        Text(
          S.t('ana.total', {'n': '$total'}),
          style: TextStyle(color: p.textSecondary, fontSize: 13),
        ),
      ],
    );
  }
}
