import 'package:material_ui/material_ui.dart';

import '../models/task_item.dart';
import '../l10n/app_strings.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'field_label.dart';

/// Membuka bottom sheet tambah tugas (task == null) atau edit tugas.
Future<void> showTaskFormSheet(BuildContext context, {TaskItem? task}) {
  final p = context.palette;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: p.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => TaskFormSheet(task: task),
  );
}

class TaskFormSheet extends StatefulWidget {
  final TaskItem? task;
  const TaskFormSheet({super.key, this.task});

  @override
  State<TaskFormSheet> createState() => _TaskFormSheetState();
}

class _TaskFormSheetState extends State<TaskFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _courseCtrl;
  late TaskPriority _priority;
  late DateTime _due;
  late int _minutes;
  late TaskStatus _status;

  bool get _isEdit => widget.task != null;

  @override
  void initState() {
    super.initState();
    final t = widget.task;
    _titleCtrl = TextEditingController(text: t?.title ?? '');
    _courseCtrl = TextEditingController(text: t?.course ?? '');
    _priority = t?.priority ?? TaskPriority.medium;
    _due = t?.dueDate ?? dateOnly(DateTime.now().add(const Duration(days: 1)));
    _minutes = t?.estimatedMinutes ?? 60;
    _status = t?.status ?? TaskStatus.notStarted;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _courseCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      helpText: S.t('picker.date'),
      cancelText: S.t('common.cancel'),
      confirmText: S.t('picker.ok'),
      initialDate: _due,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() => _due = dateOnly(picked));
    }
  }

  void _changeMinutes(int delta) {
    setState(() => _minutes = (_minutes + delta).clamp(15, 24 * 60));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final nav = Navigator.of(context);
    final storage = StorageService.instance;
    final t = widget.task;

    if (t == null) {
      await storage.addTask(TaskItem(
        id: newId(),
        title: _titleCtrl.text.trim(),
        course: _courseCtrl.text.trim(),
        priority: _priority,
        dueDate: dateOnly(_due),
        estimatedMinutes: _minutes,
        status: _status,
      ));
    } else {
      await storage.updateTask(t.copyWith(
        title: _titleCtrl.text.trim(),
        course: _courseCtrl.text.trim(),
        priority: _priority,
        dueDate: dateOnly(_due),
        estimatedMinutes: _minutes,
        status: _status,
      ));
    }
    nav.pop();
  }

  Future<void> _delete() async {
    final nav = Navigator.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(S.t('tf.deleteTitle')),
        content: Text(S.t('tf.deleteBody', {'title': widget.task!.title})),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(S.t('common.cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              S.t('common.delete'),
              style: const TextStyle(color: AppColors.high),
            ),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await StorageService.instance.deleteTask(widget.task!.id);
    nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    // Mata kuliah semester berjalan + yang pernah dipakai di tugas.
    final courses = StorageService.instance.knownCourseNames.take(12).toList();

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _isEdit ? S.t('tf.edit') : S.t('tf.add'),
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              FieldLabel(S.t('tf.title')),
              TextFormField(
                controller: _titleCtrl,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                decoration: AppTheme.inputDecoration(
                  context,
                  hint: S.t('tf.titleHint'),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? S.t('tf.titleRequired')
                    : null,
              ),
              const SizedBox(height: 16),
              FieldLabel(S.t('tf.course')),
              TextFormField(
                controller: _courseCtrl,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
                decoration: AppTheme.inputDecoration(
                  context,
                  hint: S.t('tf.courseHint'),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? S.t('tf.courseRequired')
                    : null,
              ),
              if (courses.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 0,
                  children: [
                    for (final c in courses)
                      ActionChip(
                        label: Text(c, style: const TextStyle(fontSize: 12)),
                        onPressed: () => setState(() => _courseCtrl.text = c),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              FieldLabel(S.t('tf.priority')),
              Row(
                children: [
                  for (final pr in TaskPriority.values) ...[
                    Expanded(
                      child: _PriorityChoice(
                        priority: pr,
                        selected: _priority == pr,
                        onTap: () => setState(() => _priority = pr),
                      ),
                    ),
                    if (pr != TaskPriority.values.last)
                      const SizedBox(width: 8),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              FieldLabel(S.t('tf.dueDate')),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(
                    color: p.inputFill,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: p.border),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.calendar_today_outlined,
                          size: 20, color: p.textSecondary),
                      const SizedBox(width: 12),
                      Text(
                        formatLongDate(_due),
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FieldLabel(S.t('tf.estimate')),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: p.inputFill,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.border),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => _changeMinutes(-15),
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    Expanded(
                      child: Text(
                        formatDuration(_minutes),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => _changeMinutes(15),
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FieldLabel(S.t('tf.status')),
              Wrap(
                spacing: 8,
                children: [
                  for (final s in TaskStatus.values)
                    ChoiceChip(
                      label: Text(s.label),
                      selected: _status == s,
                      showCheckmark: false,
                      selectedColor: AppColors.tint(AppColors.primary, 0.25),
                      onSelected: (_) => setState(() => _status = s),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _save,
                child: Text(_isEdit ? S.t('tf.saveChanges') : S.t('tf.add')),
              ),
              if (_isEdit) ...[
                const SizedBox(height: 8),
                Center(
                  child: TextButton.icon(
                    onPressed: _delete,
                    icon: const Icon(Icons.delete_outline,
                        color: AppColors.high),
                    label: Text(
                      S.t('tf.delete'),
                      style: const TextStyle(color: AppColors.high),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PriorityChoice extends StatelessWidget {
  final TaskPriority priority;
  final bool selected;
  final VoidCallback onTap;

  const _PriorityChoice({
    required this.priority,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final color = AppColors.priority(priority);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.tint(color, 0.15) : p.inputFill,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? color : p.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.star_rounded, size: 18, color: color),
            const SizedBox(width: 6),
            Text(
              priority.label,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
