import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../models/user_profile.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/field_label.dart';
import '../widgets/screen_top_bar.dart';
import 'auth/login_screen.dart';
import 'schedule_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _editProfile(BuildContext context) async {
    final profile = StorageService.instance.profile;
    if (profile == null) return;
    await showDialog<void>(
      context: context,
      builder: (_) => _EditProfileDialog(profile: profile),
    );
  }

  void _privacy(BuildContext context) {
    final p = context.palette;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: p.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              S.t('set.privacy'),
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              S.t('set.privacyBody'),
              style: TextStyle(
                  color: p.textSecondary, fontSize: 14, height: 1.45),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                final nav = Navigator.of(sheetCtx);
                final ok = await showDialog<bool>(
                  context: sheetCtx,
                  builder: (ctx) => AlertDialog(
                    title: Text(S.t('set.resetTitle')),
                    content: Text(S.t('set.resetBody')),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: Text(S.t('common.cancel')),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: Text(S.t('common.reset'),
                            style: const TextStyle(color: AppColors.high)),
                      ),
                    ],
                  ),
                );
                if (ok != true) return;
                await StorageService.instance.resetAllData();
                nav.pop();
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(S.t('set.resetDone')),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              icon: const Icon(Icons.restart_alt),
              label: Text(S.t('set.resetButton')),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    final nav = Navigator.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(S.t('set.logoutTitle')),
        content: Text(S.t('set.logoutBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(S.t('common.cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(S.t('set.logout'),
                style: const TextStyle(color: AppColors.high)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await StorageService.instance.logout();
    nav.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final storage = StorageService.instance;

    return ListenableBuilder(
      listenable: storage,
      builder: (context, _) {
        final s = storage.settings;
        final profile = storage.profile;

        return Column(
          children: [
            ScreenTopBar(title: S.t('set.title')),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                children: [
                  Text(
                    S.t('set.title'),
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _SectionTitle(S.t('set.theme')),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: AppTheme.cardDecoration(context),
                    child: Column(
                      children: [
                        _ThemeTile(
                          icon: Icons.light_mode_outlined,
                          label: S.t('set.light'),
                          selected: s.themeMode == ThemeMode.light,
                          onTap: () => storage.setThemeMode(ThemeMode.light),
                        ),
                        _ThemeTile(
                          icon: Icons.dark_mode_outlined,
                          label: S.t('set.dark'),
                          selected: s.themeMode == ThemeMode.dark,
                          onTap: () => storage.setThemeMode(ThemeMode.dark),
                        ),
                        _ThemeTile(
                          icon: Icons.settings_suggest_outlined,
                          label: S.t('set.system'),
                          selected: s.themeMode == ThemeMode.system,
                          onTap: () => storage.setThemeMode(ThemeMode.system),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _SectionTitle(S.t('set.language')),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: AppTheme.cardDecoration(context),
                    child: Column(
                      children: [
                        for (final lang in AppLang.values)
                          _ThemeTile(
                            icon: Icons.language,
                            label: lang.nativeName,
                            selected: s.language == lang,
                            onTap: () => storage.setLanguage(lang),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _SectionTitle(S.t('set.notifications')),
                  Container(
                    decoration: AppTheme.cardDecoration(context),
                    child: Column(
                      children: [
                        _SwitchTile(
                          icon: Icons.notifications_none,
                          title: S.t('set.push'),
                          subtitle: S.t('set.pushSub'),
                          value: s.pushNotifications,
                          onChanged: (v) => storage.updateSettings(
                              s.copyWith(pushNotifications: v)),
                        ),
                        Divider(color: p.border, height: 1),
                        _SwitchTile(
                          icon: Icons.mail_outline,
                          title: S.t('set.email'),
                          subtitle: S.t('set.emailSub'),
                          value: s.emailNotifications,
                          onChanged: (v) => storage.updateSettings(
                              s.copyWith(emailNotifications: v)),
                        ),
                        Divider(color: p.border, height: 1),
                        _SwitchTile(
                          icon: Icons.volume_up_outlined,
                          title: S.t('set.sound'),
                          subtitle: S.t('set.soundSub'),
                          value: s.soundEffects,
                          onChanged: (v) => storage
                              .updateSettings(s.copyWith(soundEffects: v)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _SectionTitle(S.t('set.account')),
                  Container(
                    decoration: AppTheme.cardDecoration(context),
                    child: Column(
                      children: [
                        _NavTile(
                          icon: Icons.school_outlined,
                          title: S.t('set.schedule'),
                          subtitle: S.t('set.scheduleSub'),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => const ScheduleScreen()),
                          ),
                        ),
                        Divider(color: p.border, height: 1),
                        _NavTile(
                          icon: Icons.person_outline,
                          title: S.t('set.editProfile'),
                          subtitle: profile == null
                              ? null
                              : '${profile.fullName}  •  ${profile.email}',
                          onTap: () => _editProfile(context),
                        ),
                        Divider(color: p.border, height: 1),
                        _NavTile(
                          icon: Icons.lock_outline,
                          title: S.t('set.privacy'),
                          onTap: () => _privacy(context),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: () => _logout(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.high,
                      side: const BorderSide(color: AppColors.high),
                    ),
                    icon: const Icon(Icons.logout),
                    label: Text(S.t('set.logout')),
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

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 0, 10),
      child: Text(
        text,
        style: TextStyle(
          color: context.palette.textPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _ThemeTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fg = selected ? AppColors.primary : p.textPrimary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.tint(AppColors.primary, 0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(icon, color: fg),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: fg,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (selected)
              const Icon(Icons.check, color: AppColors.primary, size: 20),
          ],
        ),
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      child: Row(
        children: [
          Icon(icon, color: p.textPrimary),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                      color: p.textSecondary, fontSize: 13, height: 1.3),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: AppColors.primary,
          ),
        ],
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const _NavTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Icon(icon, color: p.textPrimary),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          TextStyle(color: p.textSecondary, fontSize: 12),
                    ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: p.textPrimary),
          ],
        ),
      ),
    );
  }
}

class _EditProfileDialog extends StatefulWidget {
  final UserProfile profile;
  const _EditProfileDialog({required this.profile});

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.profile.fullName);
    _emailCtrl = TextEditingController(text: widget.profile.email);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final nav = Navigator.of(context);
    await StorageService.instance.updateProfile(
      fullName: _nameCtrl.text,
      email: _emailCtrl.text,
    );
    nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(S.t('set.editProfile')),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FieldLabel(S.t('field.fullName')),
              TextFormField(
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration:
                    AppTheme.inputDecoration(context, hint: S.t('set.fullNameHint')),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? S.t('val.fullNameRequired')
                    : null,
              ),
              const SizedBox(height: 16),
              FieldLabel(S.t('field.email')),
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: AppTheme.inputDecoration(context, hint: S.t('field.email')),
                validator: (v) {
                  final t = v?.trim() ?? '';
                  if (t.isEmpty) return S.t('val.emailRequired');
                  if (!t.contains('@')) return S.t('val.emailInvalid');
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(S.t('common.cancel')),
        ),
        TextButton(onPressed: _save, child: Text(S.t('common.save'))),
      ],
    );
  }
}
