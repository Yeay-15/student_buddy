import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../models/semester.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'field_label.dart';
import 'picker_box.dart';

/// Batas panjang satu semester (hari) agar jumlah acara tetap wajar.
const int kMaxSemesterDays = 400;

/// Bottom sheet tambah semester (semester == null) atau ubah semester.
/// Mengembalikan true jika semester dihapus dari sheet ini.
Future<bool?> showSemesterFormSheet(
  BuildContext context, {
  Semester? semester,
}) {
  final p = context.palette;
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: p.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => SemesterFormSheet(semester: semester),
  );
}

class SemesterFormSheet extends StatefulWidget {
  final Semester? semester;
  const SemesterFormSheet({super.key, this.semester});

  @override
  State<SemesterFormSheet> createState() => _SemesterFormSheetState();
}

class _SemesterFormSheetState extends State<SemesterFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late DateTime _start;
  late DateTime _end;
  String? _dateError;

  bool get _isEdit => widget.semester != null;

  @override
  void initState() {
    super.initState();
    final s = widget.semester;
    _nameCtrl = TextEditingController(text: s?.name ?? '');
    final today = dateOnly(DateTime.now());
    _start = s?.startDate ?? today;
    // Default 16 minggu (satu semester perkuliahan umum).
    _end = s?.endDate ??
        DateTime(today.year, today.month, today.day + 16 * 7 - 1);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<DateTime?> _pick(DateTime initial) {
    return showDatePicker(
      context: context,
      helpText: S.t('picker.date'),
      cancelText: S.t('common.cancel'),
      confirmText: S.t('picker.ok'),
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
  }

  Future<void> _pickStart() async {
    final picked = await _pick(_start);
    if (picked == null || !mounted) return;
    setState(() {
      _start = dateOnly(picked);
      _dateError = null;
      // Jaga agar tanggal selesai tidak lebih awal dari tanggal mulai.
      if (_end.isBefore(_start)) {
        _end = DateTime(_start.year, _start.month, _start.day + 16 * 7 - 1);
      }
    });
  }

  Future<void> _pickEnd() async {
    final picked = await _pick(_end);
    if (picked == null || !mounted) return;
    setState(() {
      _end = dateOnly(picked);
      _dateError = null;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final span = daysBetween(_start, _end);
    String? error;
    if (span < 0) {
      error = S.t('sch.dateOrder');
    } else if (span + 1 > kMaxSemesterDays) {
      error = S.t('sch.dateSpan', {'n': '$kMaxSemesterDays'});
    }
    if (error != null) {
      setState(() => _dateError = error);
      return;
    }

    final nav = Navigator.of(context);
    final storage = StorageService.instance;
    final name = _nameCtrl.text.trim();
    final existing = widget.semester;
    final current =
        existing == null ? null : (storage.semesterById(existing.id) ?? existing);

    await storage.saveSemester(
      current == null
          ? Semester(
              id: newId(),
              name: name,
              startDate: _start,
              endDate: _end,
            )
          : current.copyWith(name: name, startDate: _start, endDate: _end),
    );
    nav.pop(false);
  }

  Future<void> _delete() async {
    final nav = Navigator.of(context);
    final s = widget.semester!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(S.t('sch.deleteSemTitle')),
        content: Text(S.t('sch.deleteSemBody', {'name': s.name})),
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
    await StorageService.instance.deleteSemester(s.id);
    nav.pop(true);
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
                      _isEdit ? S.t('sch.semEdit') : S.t('sch.semAdd'),
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              FieldLabel(S.t('sch.semName')),
              TextFormField(
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.sentences,
                decoration: AppTheme.inputDecoration(
                  context,
                  hint: S.t('sch.semNameHint'),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? S.t('sch.semNameRequired')
                    : null,
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FieldLabel(S.t('sch.startDate')),
                        PickerBox(
                          icon: Icons.calendar_today_outlined,
                          text: formatLongDate(_start),
                          onTap: _pickStart,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FieldLabel(S.t('sch.endDate')),
                        PickerBox(
                          icon: Icons.event_outlined,
                          text: formatLongDate(_end),
                          onTap: _pickEnd,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (_dateError != null) ...[
                const SizedBox(height: 8),
                Text(
                  _dateError!,
                  style: const TextStyle(color: AppColors.high, fontSize: 13),
                ),
              ],
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _save,
                child: Text(S.t('sch.saveSemester')),
              ),
              if (_isEdit) ...[
                const SizedBox(height: 8),
                Center(
                  child: TextButton.icon(
                    onPressed: _delete,
                    icon: const Icon(Icons.delete_outline,
                        color: AppColors.high),
                    label: Text(S.t('sch.deleteSemester'),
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
