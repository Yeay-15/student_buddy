import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/primary_action_button.dart';
import '../widgets/screen_top_bar.dart';
import '../widgets/task_form_sheet.dart';
import 'main_shell.dart';


const List<Color> _avatarColors = [
  Color(0xFF3B82F6),
  Color(0xFF8B5CF6),
  Color(0xFF10B981),
  Color(0xFFF59E0B),
  Color(0xFFEF4444),
  Color(0xFF06B6D4),
];

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final storage = StorageService.instance;

    return ListenableBuilder(
      listenable: storage,
      builder: (context, _) {
        final now = DateTime.now();
        final name = storage.profile?.firstName ?? S.t('common.student');
        final totalMinutes =
            storage.tasks.fold<int>(0, (s, t) => s + t.estimatedMinutes);
        final studyProgress =
            totalMinutes == 0 ? 0.0 : storage.completedMinutes / totalMinutes;
        final taskProgress = storage.totalTasks == 0
            ? 0.0
            : storage.completedTasks / storage.totalTasks;

        final quotes = S.quotes;
        final quote = quotes[
            now.difference(DateTime(now.year, 1, 1)).inDays % quotes.length];

        final upcomingTasks = storage.upcomingTasks(limit: 3);
        final upcomingEvents = storage.upcomingEvents(limit: 2);

        final me = storage.profile?.fullName.trim().toLowerCase();
        final buddies = <String>[];
        for (final g in storage.groups) {
          for (final m in g.members) {
            if (m.trim().toLowerCase() != me && !buddies.contains(m)) {
              buddies.add(m);
            }
          }
        }

        return Column(
          children: [
            ScreenTopBar(title: S.t('nav.dashboard')),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              S.t('dash.hello', {'name': name}),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              formatFullDate(now),
                              style: TextStyle(
                                  color: p.textSecondary, fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      PrimaryActionButton(
                        label: S.t('dash.addTask'),
                        onPressed: () => showTaskFormSheet(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _StatCard(
                          icon: Icons.task_alt,
                          color: AppColors.primary,
                          label: S.t('dash.tasksCompleted'),
                          value:
                              '${storage.completedTasks}/${storage.totalTasks}',
                          progress: taskProgress,
                        ),
                        const SizedBox(width: 12),
                        _StatCard(
                          icon: Icons.pie_chart_outline,
                          color: AppColors.purple,
                          label: S.t('dash.studyHours'),
                          value: '${storage.studyHours.toStringAsFixed(1)}${S.t('common.hoursUnit')}',
                          progress: studyProgress,
                        ),
                        const SizedBox(width: 12),
                        _StatCard(
                          icon: Icons.menu_book_outlined,
                          color: AppColors.low,
                          label: S.t('dash.courses'),
                          value: '${storage.courseCount}',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _QuoteCard(text: quote),
                  const SizedBox(height: 20),
                  _SectionCard(
                    title: S.t('dash.upcomingAssignments'),
                    onSeeAll: () => MainShell.goToTab(MainShell.tabTasks),
                    emptyText: S.t('dash.noAssignments'),
                    rows: [
                      for (final t in upcomingTasks)
                        _InfoRow(
                          color: AppColors.priority(t.priority),
                          title: t.title,
                          subtitle: t.course,
                          trailing: t.dueLabel,
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _SectionCard(
                    title: S.t('dash.upcomingEvents'),
                    onSeeAll: () => MainShell.goToTab(MainShell.tabCalendar),
                    emptyText: S.t('dash.noEvents'),
                    rows: [
                      for (final e in upcomingEvents)
                        _InfoRow(
                          color: Color(e.colorValue),
                          title: e.title,
                          subtitle: e.subtitle,
                          trailing: e.whenLabel,
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    S.t('dash.studyBuddies'),
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      for (final b in buddies.take(4)) ...[
                        _Avatar(name: b),
                        const SizedBox(width: 8),
                      ],
                      InkWell(
                        onTap: () => MainShell.goToTab(MainShell.tabGroups),
                        customBorder: const CircleBorder(),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.tint(AppColors.primary, 0.15),
                          ),
                          child: const Icon(Icons.add,
                              color: AppColors.primary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  OutlinedButton(
                    onPressed: () => MainShell.goToTab(MainShell.tabGroups),
                    child: Text(S.t('dash.studyGroups')),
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

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final double? progress;

  const _StatCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: 156,
      height: 112,
      padding: const EdgeInsets.all(14),
      decoration: AppTheme.cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.tint(color, 0.18),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: p.textSecondary, fontSize: 12),
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (progress != null) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress!.clamp(0.0, 1.0),
                minHeight: 5,
                color: color,
                backgroundColor: p.border,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _QuoteCard extends StatelessWidget {
  final String text;
  const _QuoteCard({required this.text});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        color: AppColors.tint(AppColors.primary, 0.10),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 4, color: AppColors.primary),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Text(
                    '"$text"',
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      fontStyle: FontStyle.italic,
                      height: 1.35,
                    ),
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

class _InfoRow extends StatelessWidget {
  final Color color;
  final String title;
  final String subtitle;
  final String trailing;

  const _InfoRow({
    required this.color,
    required this.title,
    required this.subtitle,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: p.textSecondary, fontSize: 12),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            trailing,
            style: TextStyle(color: p.textSecondary, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final VoidCallback onSeeAll;
  final String emptyText;
  final List<Widget> rows;

  const _SectionCard({
    required this.title,
    required this.onSeeAll,
    required this.emptyText,
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
      decoration: AppTheme.cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              InkWell(
                onTap: onSeeAll,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    S.t('common.seeAll'),
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (rows.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Text(
                emptyText,
                style: TextStyle(color: p.textSecondary, fontSize: 13),
              ),
            )
          else
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) Divider(color: p.border, height: 1),
              rows[i],
            ],
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String name;
  const _Avatar({required this.name});

  String get _initials {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final color = _avatarColors[name.hashCode.abs() % _avatarColors.length];
    return CircleAvatar(
      radius: 22,
      backgroundColor: color,
      child: Text(
        _initials,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
      ),
    );
  }
}
