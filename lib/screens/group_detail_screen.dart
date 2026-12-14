import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// Detail grup (lokal): anggota, agenda pertemuan, dan catatan bersama.
/// Tidak ada chat / video call.
class GroupDetailScreen extends StatefulWidget {
  final String groupId;
  const GroupDetailScreen({super.key, required this.groupId});

  @override
  State<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends State<GroupDetailScreen> {
  final TextEditingController _noteCtrl = TextEditingController();

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<String?> _promptText(String title, String hint,
      {String? confirm}) async {
    final ctrl = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: AppTheme.inputDecoration(ctx, hint: hint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(S.t('common.cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: Text(confirm ?? S.t('common.add')),
          ),
        ],
      ),
    );
    if (result == null || result.isEmpty) return null;
    return result;
  }

  Future<void> _addMember() async {
    final name = await _promptText(S.t('gd.addMember'), S.t('gd.fullName'));
    if (name == null) return;
    await StorageService.instance.addGroupMember(widget.groupId, name);
  }

  Future<void> _addAgenda() async {
    final title = await _promptText(S.t('gd.newAgenda'), S.t('gd.agendaHint'));
    if (title == null || !mounted) return;
    final date = await showDatePicker(
      context: context,
      helpText: S.t('picker.date'),
      cancelText: S.t('common.cancel'),
      confirmText: S.t('picker.ok'),
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      helpText: S.t('picker.time'),
      cancelText: S.t('common.cancel'),
      confirmText: S.t('picker.ok'),
      initialTime: const TimeOfDay(hour: 19, minute: 0),
    );
    if (time == null || !mounted) return;
    await StorageService.instance.addGroupAgenda(
      widget.groupId,
      title,
      DateTime(date.year, date.month, date.day, time.hour, time.minute),
    );
  }

  Future<void> _addNote() async {
    final text = _noteCtrl.text.trim();
    if (text.isEmpty) return;
    _noteCtrl.clear();
    FocusScope.of(context).unfocus();
    await StorageService.instance.addGroupNote(widget.groupId, text);
  }

  Future<void> _deleteGroup(String name) async {
    final nav = Navigator.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(S.t('gd.deleteTitle')),
        content: Text(S.t('gd.deleteBody', {'name': name})),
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
    await StorageService.instance.deleteGroup(widget.groupId);
    nav.pop();
  }

  String _stamp(DateTime d) =>
      '${formatShortDate(d)}, ${formatMinutesOfDay(d.hour * 60 + d.minute)}';

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final storage = StorageService.instance;

    return ListenableBuilder(
      listenable: storage,
      builder: (context, _) {
        final g = storage.groupById(widget.groupId);
        if (g == null) {
          return Scaffold(
            backgroundColor: p.background,
            appBar: AppBar(
              backgroundColor: p.background,
              foregroundColor: p.textPrimary,
              elevation: 0,
            ),
            body: Center(
              child: Text(S.t('gd.notFound'),
                  style: TextStyle(color: p.textSecondary)),
            ),
          );
        }

        return Scaffold(
          backgroundColor: p.background,
          appBar: AppBar(
            backgroundColor: p.background,
            foregroundColor: p.textPrimary,
            elevation: 0,
            scrolledUnderElevation: 0,
            title: Text(
              g.name,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            actions: [
              IconButton(
                tooltip: S.t('gd.deleteTooltip'),
                onPressed: () => _deleteGroup(g.name),
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Text(
                '${g.courseCode}  •  ${g.lastActiveLabel}',
                style: TextStyle(color: p.textSecondary, fontSize: 14),
              ),
              const SizedBox(height: 24),
              _SectionHeader(
                title: S.t('gd.members', {'n': '${g.memberCount}'}),
                actionLabel: S.t('common.add'),
                onAction: _addMember,
              ),
              const SizedBox(height: 8),
              if (g.members.isEmpty)
                Text(S.t('gd.noMembers'),
                    style: TextStyle(color: p.textSecondary))
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final m in g.members)
                      Chip(
                        label: Text(m),
                        onDeleted: () => StorageService.instance
                            .removeGroupMember(g.id, m),
                      ),
                  ],
                ),
              const SizedBox(height: 28),
              _SectionHeader(
                title: S.t('gd.agenda'),
                actionLabel: S.t('common.add'),
                onAction: _addAgenda,
              ),
              const SizedBox(height: 8),
              if (g.agendas.isEmpty)
                Text(S.t('gd.noAgenda'),
                    style: TextStyle(color: p.textSecondary))
              else
                for (final a in g.agendas)
                  _ItemCard(
                    icon: Icons.event_outlined,
                    title: a.title,
                    subtitle: _stamp(a.dateTime),
                    onDelete: () => StorageService.instance
                        .deleteGroupAgenda(g.id, a.id),
                  ),
              const SizedBox(height: 28),
              _SectionHeader(title: S.t('gd.notes')),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _noteCtrl,
                      minLines: 1,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: AppTheme.inputDecoration(
                        context,
                        hint: S.t('gd.noteHint'),
                      ).copyWith(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _addNote,
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(52, 52),
                    ),
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (g.notes.isEmpty)
                Text(S.t('gd.noNotes'),
                    style: TextStyle(color: p.textSecondary))
              else
                for (final n in g.notes)
                  _ItemCard(
                    icon: Icons.sticky_note_2_outlined,
                    title: n.text,
                    subtitle: _stamp(n.createdAt),
                    onDelete: () =>
                        StorageService.instance.deleteGroupNote(g.id, n.id),
                  ),
            ],
          ),
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _SectionHeader({required this.title, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        if (actionLabel != null)
          TextButton.icon(
            onPressed: onAction,
            icon: const Icon(Icons.add, size: 18),
            label: Text(actionLabel!),
          ),
      ],
    );
  }
}

class _ItemCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onDelete;

  const _ItemCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
      decoration: AppTheme.cardDecoration(context, radius: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 20, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(color: p.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onDelete,
            icon: Icon(Icons.close, size: 18, color: p.textSecondary),
          ),
        ],
      ),
    );
  }
}
