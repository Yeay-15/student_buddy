import 'package:material_ui/material_ui.dart';

import '../models/task_item.dart';
import '../l10n/app_strings.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/primary_action_button.dart';
import '../widgets/screen_top_bar.dart';
import '../widgets/task_form_sheet.dart';

enum _Filter { all, notStarted, inProgress, completed }

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';
  _Filter _filter = _Filter.all;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  bool _matchesFilter(TaskItem t) {
    switch (_filter) {
      case _Filter.all:
        return true;
      case _Filter.notStarted:
        return t.status == TaskStatus.notStarted;
      case _Filter.inProgress:
        return t.status == TaskStatus.inProgress;
      case _Filter.completed:
        return t.status == TaskStatus.completed;
    }
  }

  bool _matchesQuery(TaskItem t) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return t.title.toLowerCase().contains(q) ||
        t.course.toLowerCase().contains(q);
  }

  void _onDismissed(TaskItem task) {
    final storage = StorageService.instance;
    final messenger = ScaffoldMessenger.of(context);
    storage.deleteTask(task.id);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(S.t('task.deleted', {'title': task.title})),
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: S.t('task.undo'),
            onPressed: () => storage.addTask(task),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final storage = StorageService.instance;

    return ListenableBuilder(
      listenable: storage,
      builder: (context, _) {
        final all = storage.tasks;
        int count(TaskStatus s) => all.where((t) => t.status == s).length;

        final visible = all.where(_matchesFilter).where(_matchesQuery).toList()
          ..sort((a, b) {
            if (a.isCompleted != b.isCompleted) return a.isCompleted ? 1 : -1;
            return a.dueDate.compareTo(b.dueDate);
          });

        return Column(
          children: [
            ScreenTopBar(title: S.t('nav.tasks')),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      S.t('nav.tasks'),
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  PrimaryActionButton(
                    label: S.t('dash.addTask'),
                    onPressed: () => showTaskFormSheet(context),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => _query = v),
                decoration: AppTheme.inputDecoration(
                  context,
                  hint: S.t('task.search'),
                  prefixIcon: Icon(Icons.search, color: p.textSecondary),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          icon: Icon(Icons.close, color: p.textSecondary),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() => _query = '');
                          },
                        ),
                ).copyWith(
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  _FilterChip(
                    label: S.t('task.filterAll', {'n': '${all.length}'}),
                    selected: _filter == _Filter.all,
                    onTap: () => setState(() => _filter = _Filter.all),
                  ),
                  _FilterChip(
                    label: S.t('task.filterNotStarted', {'n': '${count(TaskStatus.notStarted)}'}),
                    icon: Icons.error_outline,
                    selected: _filter == _Filter.notStarted,
                    onTap: () => setState(() => _filter = _Filter.notStarted),
                  ),
                  _FilterChip(
                    label: S.t('task.filterInProgress', {'n': '${count(TaskStatus.inProgress)}'}),
                    icon: Icons.schedule,
                    selected: _filter == _Filter.inProgress,
                    onTap: () => setState(() => _filter = _Filter.inProgress),
                  ),
                  _FilterChip(
                    label: S.t('task.filterCompleted', {'n': '${count(TaskStatus.completed)}'}),
                    icon: Icons.check_circle_outline,
                    selected: _filter == _Filter.completed,
                    onTap: () => setState(() => _filter = _Filter.completed),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: visible.isEmpty
                  ? _EmptyState(hasTasks: all.isNotEmpty)
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                      itemCount: visible.length,
                      itemBuilder: (context, i) {
                        final task = visible[i];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Dismissible(
                            key: ValueKey(task.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 24),
                              decoration: BoxDecoration(
                                color: AppColors.high,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(
                                Icons.delete_outline,
                                color: Colors.white,
                              ),
                            ),
                            onDismissed: (_) => _onDismissed(task),
                            child: _TaskCard(task: task),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fg = selected ? Colors.white : p.textPrimary;
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(21),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(21),
            border: Border.all(
              color: selected ? AppColors.primary : p.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: fg),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  color: fg,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final TaskItem task;
  const _TaskCard({required this.task});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final done = task.isCompleted;
    final overdue = !done && daysBetween(DateTime.now(), task.dueDate) < 0;
    final dateColor = overdue ? AppColors.high : p.textSecondary;

    return Material(
      color: p.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => showTaskFormSheet(context, task: task),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.border),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () =>
                    StorageService.instance.toggleTaskCompleted(task.id),
                child: Padding(
                  padding: const EdgeInsets.only(top: 2, right: 14),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: done ? AppColors.primary : Colors.transparent,
                      border: Border.all(
                        color: done ? AppColors.primary : p.textSecondary,
                        width: 1.5,
                      ),
                    ),
                    child: done
                        ? const Icon(Icons.check, size: 16, color: Colors.white)
                        : null,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        color: done ? p.textSecondary : p.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        decoration:
                            done ? TextDecoration.lineThrough : null,
                        decorationColor: p.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      task.course,
                      style: TextStyle(color: p.textSecondary, fontSize: 14),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 16,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.calendar_month_outlined,
                                size: 16, color: dateColor),
                            const SizedBox(width: 6),
                            Text(
                              task.dueDateLabel,
                              style: TextStyle(color: dateColor, fontSize: 13),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.access_time,
                                size: 16, color: p.textSecondary),
                            const SizedBox(width: 6),
                            Text(
                              task.durationLabel,
                              style: TextStyle(
                                  color: p.textSecondary, fontSize: 13),
                            ),
                          ],
                        ),
                        if (task.status == TaskStatus.inProgress)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.tint(AppColors.primary, 0.18),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              S.t('status.inProgress'),
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.star_rounded,
                size: 26,
                color: AppColors.priority(task.priority),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool hasTasks;
  const _EmptyState({required this.hasTasks});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inbox_outlined, size: 56, color: p.textSecondary),
            const SizedBox(height: 12),
            Text(
              hasTasks ? S.t('task.emptySearch') : S.t('task.emptyNone'),
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              hasTasks
                  ? S.t('task.emptySearchHint')
                  : S.t('task.emptyNoneHint'),
              textAlign: TextAlign.center,
              style: TextStyle(color: p.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
