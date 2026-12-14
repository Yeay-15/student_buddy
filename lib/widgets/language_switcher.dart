import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

/// Pemilih bahasa kecil (ID | EN) untuk layar sebelum login.
/// [onChanged] dipakai layar pemanggil untuk setState agar teks langsung berganti.
class LanguageSwitcher extends StatelessWidget {
  final VoidCallback onChanged;
  const LanguageSwitcher({super.key, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final storage = StorageService.instance;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final lang in AppLang.values)
            InkWell(
              onTap: () async {
                await storage.setLanguage(lang);
                onChanged();
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                color: storage.language == lang
                    ? AppColors.tint(AppColors.primary, 0.2)
                    : Colors.transparent,
                child: Text(
                  lang.code.toUpperCase(),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: storage.language == lang
                        ? AppColors.primary
                        : p.textSecondary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
