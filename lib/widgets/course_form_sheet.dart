import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../models/semester.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'field_label.dart';
import 'picker_box.dart';

/// Bottom sheet tambah mata kuliah (course == null) atau ubah mata kuliah
/// dalam sebuah semester. Satu mata kuliah bisa punya beberapa jam mingguan.
Future<void> showCourseFormSheet(
  BuildContext context, {
  required String semesterId,
  ScheduleCourse? course,
}) {
  final p = context.palette;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: p.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => CourseFormSheet(semesterId: semesterId, course: course),
  );
}

/// Data sementara satu jam mingguan selama form dibuka.
class _SlotDraft {
  final String id;
  int weekday;
  int startMinutes;
  int? endMinutes;
  final TextEditingController room;

  _SlotDraft({
    required this.id,
    required this.weekday,
    required this.startMinutes,
    this.endMinutes,
    String roomText = '',
  }) : room = TextEditingController(text: roomText);
}

class CourseFormSheet extends StatefulWidget {
  final String semesterId;
  final ScheduleCourse? course;
  const CourseFormSheet({super.key, required this.semesterId, this.course});

  @override
  State<CourseFormSheet> createState() => _CourseFormSheetState();
}

class _CourseFormSheetState extends State<CourseFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _codeCtrl;
  late final TextEditingController _lecturerCtrl;
  late final List<_SlotDraft> _slots;

  /// Controller slot yang sudah dihapus; baru di-dispose saat sheet ditutup
  /// supaya tidak dipakai setelah dibuang selama frame berjalan.
  final List<TextEditingController> _discarded = [];
  String? _slotError;

  bool get _isEdit => widget.course != null;

  @override
  void initState() {
    super.initState();
    final c = widget.course;
    _nameCtrl = TextEditingController(text: c?.name ?? '');
    _codeCtrl = TextEditingController(text: c?.code ?? '');
    _lecturerCtrl = TextEditingController(text: c?.lecturer ?? '');
    _slots = [
      if (c != null)
        for (final s in c.slots)
          _SlotDraft(
            id: s.id,
            weekday: s.weekday,
            startMinutes: s.startMinutes,
            endMinutes: s.endMinutes,
            roomText: s.room,
          ),
    ];
    if (_slots.isEmpty) _slots.add(_newSlot());
  }

  _SlotDraft _newSlot() => _SlotDraft(
        id: newId(),
        weekday: DateTime.monday,
        startMinutes: 8 * 60,
      );

  @override
  void dispose() {
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    _lecturerCtrl.dispose();
    for (final s in _slots) {
      s.room.dispose();
    }
    for (final c in _discarded) {
      c.dispose();
    }
    super.dispose();
  }

  Future<int?> _pickTime(int initial) async {
    final picked = await showTimePicker(
      context: context,
      helpText: S.t('picker.time'),
      cancelText: S.t('common.cancel'),
      confirmText: S.t('picker.ok'),
      initialTime: TimeOfDay(hour: initial ~/ 60, minute: initial % 60),
    );
    return picked == null ? null : picked.hour * 60 + picked.minute;
  }

  Future<void> _pickStart(_SlotDraft slot) async {
    final v = await _pickTime(slot.startMinutes);
    if (v == null || !mounted) return;
    setState(() {
      slot.startMinutes = v;
      _slotError = null;
    });
  }

  Future<void> _pickEnd(_SlotDraft slot) async {
    final suggestion = (slot.startMinutes + 100).clamp(0, 23 * 60 + 59).toInt();
    final v = await _pickTime(slot.endMinutes ?? suggestion);
    if (v == null || !mounted) return;
    setState(() {
      slot.endMinutes = v;
      _slotError = null;
    });
  }

  void _addSlot() => setState(() => _slots.add(_newSlot()));

  void _removeSlot(_SlotDraft slot) {
    if (_slots.length <= 1) return;
    setState(() {
      _slots.remove(slot);
      _discarded.add(slot.room);
      _slotError = null;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    for (final s in _slots) {
      final end = s.endMinutes;
      if (end != null && end <= s.startMinutes) {
        setState(() => _slotError = S.t('sch.endAfterStart'));
        return;
      }
    }

    final nav = Navigator.of(context);
    await StorageService.instance.saveCourse(
      widget.semesterId,
      ScheduleCourse(
        id: widget.course?.id ?? newId(),
        name: _nameCtrl.text.trim(),
        code: _codeCtrl.text.trim(),
        lecturer: _lecturerCtrl.text.trim(),
        slots: [
          for (final s in _slots)
            ScheduleSlot(
              id: s.id,
              weekday: s.weekday,
              startMinutes: s.startMinutes,
              endMinutes: s.endMinutes,
              room: s.room.text.trim(),
            ),
        ],
      ),
    );
    nav.pop();
  }

  Future<void> _delete() async {
    final nav = Navigator.of(context);
    final c = widget.course!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(S.t('sch.deleteCourseTitle')),
        content: Text(S.t('sch.deleteCourseBody', {'name': c.name})),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(S.t('common.cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(S.t('common.delete'),
                style: const TextStyle(color: AppColors.high)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await StorageService.instance.deleteCourse(widget.semesterId, c.id);
    nav.pop();
  }

  Widget _slotCard(BuildContext context, int index, _SlotDraft slot) {
    final p = context.palette;
    return Container(
      key: ValueKey(slot.id),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
      decoration: AppTheme.cardDecoration(context, radius: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  S.t('sch.slotN', {'n': '${index + 1}'}),
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (_slots.length > 1)
                IconButton(
                  tooltip: S.t('sch.removeSlot'),
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _removeSlot(slot),
                  icon: const Icon(Icons.delete_outline,
                      size: 20, color: AppColors.high),
                ),
            ],
          ),
          FieldLabel(S.t('sch.day')),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (var w = 1; w <= 7; w++)
                ChoiceChip(
                  label: Text(S.weekdaysShortSun[w % 7]),
                  selected: slot.weekday == w,
                  showCheckmark: false,
                  selectedColor: AppColors.tint(AppColors.primary, 0.25),
                  onSelected: (_) => setState(() => slot.weekday = w),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FieldLabel(S.t('sch.start')),
                    PickerBox(
                      icon: Icons.access_time,
                      text: formatMinutesOfDay(slot.startMinutes),
                      onTap: () => _pickStart(slot),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FieldLabel(S.t('sch.end')),
                    PickerBox(
                      icon: Icons.access_time_filled,
                      text: slot.endMinutes == null
                          ? S.t('sch.endNone')
                          : formatMinutesOfDay(slot.endMinutes!),
                      dimmed: slot.endMinutes == null,
                      onTap: () => _pickEnd(slot),
                      onClear: slot.endMinutes == null
                          ? null
                          : () => setState(() => slot.endMinutes = null),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FieldLabel(S.t('sch.room')),
          TextFormField(
            controller: slot.room,
            textCapitalization: TextCapitalization.sentences,
            decoration: AppTheme.inputDecoration(
              context,
              hint: S.t('sch.roomHint'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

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
                      _isEdit ? S.t('sch.courseEdit') : S.t('sch.courseAdd'),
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
              FieldLabel(S.t('sch.courseName')),
              TextFormField(
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: AppTheme.inputDecoration(
                  context,
                  hint: S.t('sch.courseNameHint'),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? S.t('sch.courseNameRequired')
                    : null,
              ),
              const SizedBox(height: 16),
              FieldLabel(S.t('sch.courseCode')),
              TextFormField(
                controller: _codeCtrl,
                textCapitalization: TextCapitalization.characters,
                textInputAction: TextInputAction.next,
                decoration: AppTheme.inputDecoration(context, hint: 'INF3253'),
              ),
              const SizedBox(height: 16),
              FieldLabel(S.t('sch.lecturer')),
              TextFormField(
                controller: _lecturerCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: AppTheme.inputDecoration(context, hint: ''),
              ),
              const SizedBox(height: 20),
              Text(
                S.t('sch.slots'),
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              for (var i = 0; i < _slots.length; i++)
                _slotCard(context, i, _slots[i]),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _addSlot,
                  icon: const Icon(Icons.add),
                  label: Text(S.t('sch.addSlot')),
                ),
              ),
              if (_slotError != null) ...[
                const SizedBox(height: 4),
                Text(
                  _slotError!,
                  style: const TextStyle(color: AppColors.high, fontSize: 13),
                ),
              ],
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _save,
                child: Text(S.t('sch.saveCourse')),
              ),
              if (_isEdit) ...[
                const SizedBox(height: 8),
                Center(
                  child: TextButton.icon(
                    onPressed: _delete,
                    icon: const Icon(Icons.delete_outline,
                        color: AppColors.high),
                    label: Text(S.t('sch.deleteCourse'),
                        style: const TextStyle(color: AppColors.high)),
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
