import 'package:material_ui/material_ui.dart';

import '../models/event_item.dart';
import '../l10n/app_strings.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'category_picker.dart';
import 'course_form_sheet.dart';
import 'field_label.dart';

/// Bottom sheet tambah acara (event == null) atau edit acara.
Future<void> showEventFormSheet(
  BuildContext context, {
  EventItem? event,
  DateTime? initialDate,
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
    builder: (ctx) => EventFormSheet(event: event, initialDate: initialDate),
  );
}

class EventFormSheet extends StatefulWidget {
  final EventItem? event;
  final DateTime? initialDate;
  const EventFormSheet({super.key, this.event, this.initialDate});

  @override
  State<EventFormSheet> createState() => _EventFormSheetState();
}

class _EventFormSheetState extends State<EventFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _subCtrl;
  late DateTime _date;
  late int _startMinutes;
  late String _category;

  bool get _isEdit => widget.event != null;

  @override
  void initState() {
    super.initState();
    final e = widget.event;
    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _subCtrl = TextEditingController(text: e?.subtitle ?? '');
    _date = dateOnly(e?.date ?? widget.initialDate ?? DateTime.now());
    _startMinutes = e?.startMinutes ?? 9 * 60;
    _category = e?.category ?? 'Class';
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _subCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      helpText: S.t('picker.date'),
      cancelText: S.t('common.cancel'),
      confirmText: S.t('picker.ok'),
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) setState(() => _date = dateOnly(picked));
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      helpText: S.t('picker.time'),
      cancelText: S.t('common.cancel'),
      confirmText: S.t('picker.ok'),
      initialTime:
          TimeOfDay(hour: _startMinutes ~/ 60, minute: _startMinutes % 60),
    );
    if (picked != null && mounted) {
      setState(() => _startMinutes = picked.hour * 60 + picked.minute);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final nav = Navigator.of(context);
    final storage = StorageService.instance;
    final color = kEventCategories[_category] ?? 0xFF3B82F6;
    final e = widget.event;

    if (e == null) {
      await storage.addEvent(EventItem(
        id: newId(),
        title: _titleCtrl.text.trim(),
        subtitle: _subCtrl.text.trim(),
        date: _date,
        startMinutes: _startMinutes,
        colorValue: color,
        category: _category,
      ));
    } else {
      await storage.updateEvent(e.copyWith(
        title: _titleCtrl.text.trim(),
        subtitle: _subCtrl.text.trim(),
        date: _date,
        startMinutes: _startMinutes,
        colorValue: color,
        category: _category,
        // Jam selesai (dari jadwal kuliah) dibuang bila jam mulai digeser
        // sampai melewatinya.
        clearEnd: e.endMinutes != null && _startMinutes >= e.endMinutes!,
      ));
    }
    nav.pop();
  }

  /// Tutup form ini lalu buka form mata kuliah asli supaya perubahan
  /// berlaku untuk semua minggu, bukan hanya tanggal ini.
  Future<void> _editSchedule() async {
    final e = widget.event;
    final semId = e?.semesterId;
    final slotId = e?.slotId;
    if (semId == null || slotId == null) return;
    final course = StorageService.instance.courseForSlot(semId, slotId);
    if (course == null) return;
    final nav = Navigator.of(context);
    final hostContext = nav.context;
    nav.pop();
    await showCourseFormSheet(hostContext, semesterId: semId, course: course);
  }

  Future<void> _delete() async {
    final nav = Navigator.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(S.t('ev.deleteTitle')),
        content: Text(S.t(
          widget.event!.isRoster ? 'ev.deleteRosterBody' : 'ev.deleteBody',
          {'title': widget.event!.title},
        )),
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
    await StorageService.instance.deleteEvent(widget.event!.id);
    nav.pop();
  }

  Widget _pickerBox(BuildContext context,
      {required IconData icon,
      required String text,
      required VoidCallback onTap}) {
    final p = context.palette;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        decoration: BoxDecoration(
          color: p.inputFill,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: p.border),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: p.textSecondary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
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
                      _isEdit ? S.t('ev.edit') : S.t('ev.add'),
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
              if (widget.event?.isRoster ?? false) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.tint(AppColors.primary, 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.repeat,
                              size: 18, color: AppColors.primary),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              S.t('ev.rosterNote'),
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 13,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _editSchedule,
                          icon: const Icon(Icons.edit_calendar_outlined,
                              size: 20),
                          label: Text(S.t('ev.editSchedule')),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(46),
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(
                                color: AppColors.primary, width: 1.4),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        S.t('ev.editScheduleHint'),
                        style: TextStyle(
                          color: p.textSecondary,
                          fontSize: 12,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ] else
                const SizedBox(height: 12),
              FieldLabel(S.t('ev.title')),
              TextFormField(
                controller: _titleCtrl,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                decoration: AppTheme.inputDecoration(
                  context,
                  hint: S.t('ev.titleHint'),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? S.t('ev.titleRequired')
                    : null,
              ),
              const SizedBox(height: 16),
              FieldLabel(S.t('ev.details')),
              TextFormField(
                controller: _subCtrl,
                textCapitalization: TextCapitalization.sentences,
                decoration: AppTheme.inputDecoration(
                  context,
                  hint: S.t('ev.detailsHint'),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 6,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FieldLabel(S.t('ev.date')),
                        _pickerBox(
                          context,
                          icon: Icons.calendar_today_outlined,
                          text: formatLongDate(_date),
                          onTap: _pickDate,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FieldLabel(S.t('ev.startTime')),
                        _pickerBox(
                          context,
                          icon: Icons.access_time,
                          text: formatMinutesOfDay(_startMinutes),
                          onTap: _pickTime,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              FieldLabel(S.t('ev.category')),
              CategoryPicker(
                value: _category,
                onChanged: (c) => setState(() => _category = c),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _save,
                child: Text(_isEdit ? S.t('ev.saveChanges') : S.t('ev.add')),
              ),
              if (_isEdit) ...[
                const SizedBox(height: 8),
                Center(
                  child: TextButton.icon(
                    onPressed: _delete,
                    icon: const Icon(Icons.delete_outline,
                        color: AppColors.high),
                    label: Text(S.t('ev.delete'),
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
