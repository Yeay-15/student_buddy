import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Kotak pemilih tanggal / jam (tap untuk membuka picker). Bila [onClear]
/// diberikan, tombol "x" kecil muncul untuk mengosongkan nilai.
class PickerBox extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onTap;
  final VoidCallback? onClear;
  final bool dimmed;

  const PickerBox({
    super.key,
    required this.icon,
    required this.text,
    required this.onTap,
    this.onClear,
    this.dimmed = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.fromLTRB(14, onClear == null ? 16 : 10, 6, onClear == null ? 16 : 10),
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
                  color: dimmed ? p.textSecondary : p.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (onClear != null)
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: onClear,
                icon: Icon(Icons.close, size: 18, color: p.textSecondary),
              )
            else
              const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }
}
