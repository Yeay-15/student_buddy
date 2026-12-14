import 'package:material_ui/material_ui.dart';

import '../models/study_group_item.dart';
import '../l10n/app_strings.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/field_label.dart';
import '../widgets/primary_action_button.dart';
import '../widgets/screen_top_bar.dart';
import 'group_detail_screen.dart';

class GroupsScreen extends StatelessWidget {
  const GroupsScreen({super.key});

  void _create(BuildContext context) {
    final p = context.palette;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: p.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _CreateGroupSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final storage = StorageService.instance;

    return ListenableBuilder(
      listenable: storage,
      builder: (context, _) {
        final groups = storage.groups;
        return Column(
          children: [
            ScreenTopBar(title: S.t('nav.groups')),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            S.t('grp.title'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        PrimaryActionButton(
                          label: S.t('grp.create'),
                          onPressed: () => _create(context),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (groups.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 48),
                      child: Column(
                        children: [
                          Icon(Icons.groups_outlined,
                              size: 56, color: p.textSecondary),
                          const SizedBox(height: 12),
                          Text(
                            S.t('grp.emptyTitle'),
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            S.t('grp.emptyHint'),
                            style: TextStyle(color: p.textSecondary),
                          ),
                        ],
                      ),
                    )
                  else
                    for (final g in groups) _GroupCard(group: g),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _GroupCard extends StatelessWidget {
  final StudyGroupItem group;
  const _GroupCard({required this.group});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: p.surface,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => GroupDetailScreen(groupId: group.id),
            ),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 130,
                  width: double.infinity,
                  child: Image.asset(
                    group.bannerAsset,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) => Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF1E3A8A), Color(0xFF6D28D9)],
                        ),
                      ),
                      child: const Center(
                        child: Icon(Icons.groups,
                            size: 52, color: Colors.white54),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  group.name,
                                  style: TextStyle(
                                    color: p.textPrimary,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  group.courseCode,
                                  style: TextStyle(
                                      color: p.textSecondary, fontSize: 14),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.tint(AppColors.primary, 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.people_alt_outlined,
                                    size: 14, color: AppColors.primary),
                                const SizedBox(width: 4),
                                Text(
                                  '${group.memberCount}',
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          _InfoIcon(
                            icon: Icons.sticky_note_2_outlined,
                            count: group.notes.length,
                          ),
                          const SizedBox(width: 18),
                          _InfoIcon(
                            icon: Icons.event_outlined,
                            count: group.agendas.length,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        group.lastActiveLabel,
                        style:
                            TextStyle(color: p.textSecondary, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoIcon extends StatelessWidget {
  final IconData icon;
  final int count;
  const _InfoIcon({required this.icon, required this.count});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Icon(icon, size: 20, color: p.textPrimary),
        const SizedBox(width: 6),
        Text(
          '$count',
          style: TextStyle(color: p.textSecondary, fontSize: 13),
        ),
      ],
    );
  }
}

class _CreateGroupSheet extends StatefulWidget {
  const _CreateGroupSheet();

  @override
  State<_CreateGroupSheet> createState() => _CreateGroupSheetState();
}

class _CreateGroupSheetState extends State<_CreateGroupSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  final _membersCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    _membersCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final nav = Navigator.of(context);
    final storage = StorageService.instance;

    final members = <String>[];
    final me = storage.profile?.fullName.trim();
    if (me != null && me.isNotEmpty) members.add(me);
    for (final raw in _membersCtrl.text.split(',')) {
      final n = raw.trim();
      if (n.isNotEmpty &&
          !members.any((m) => m.toLowerCase() == n.toLowerCase())) {
        members.add(n);
      }
    }

    await storage.addGroup(StudyGroupItem(
      id: newId(),
      name: _nameCtrl.text.trim(),
      courseCode: _codeCtrl.text.trim().toUpperCase(),
      members: members,
      lastActive: DateTime.now(),
    ));
    nav.pop();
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
                      S.t('grp.create'),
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
              FieldLabel(S.t('grp.name')),
              TextFormField(
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: AppTheme.inputDecoration(
                  context,
                  hint: S.t('grp.nameHint'),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? S.t('grp.nameRequired')
                    : null,
              ),
              const SizedBox(height: 16),
              FieldLabel(S.t('grp.code')),
              TextFormField(
                controller: _codeCtrl,
                textCapitalization: TextCapitalization.characters,
                textInputAction: TextInputAction.next,
                decoration: AppTheme.inputDecoration(
                  context,
                  hint: S.t('grp.codeHint'),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? S.t('grp.codeRequired')
                    : null,
              ),
              const SizedBox(height: 16),
              FieldLabel(S.t('grp.members')),
              TextFormField(
                controller: _membersCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: AppTheme.inputDecoration(
                  context,
                  hint: S.t('grp.membersHint'),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _save,
                child: Text(S.t('grp.create')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
