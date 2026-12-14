import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../models/event_item.dart';
import '../theme/app_theme.dart';

/// Pilihan kategori acara.
///
/// Semua pill berukuran sama dan tersusun rapi dalam grid 3 kolom; baris
/// terakhir melebar mengisi sisa ruang sehingga tidak ada celah kosong.
/// Pill terpilih memakai warna kategorinya (border, latar, dan ikon centang).
class CategoryPicker extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;

  const CategoryPicker({
    super.key,
    required this.value,
    required this.onChanged,
  });

  static const int _perRow = 3;
  static const double _gap = 8;

  @override
  Widget build(BuildContext context) {
    final entries = kEventCategories.entries.toList();
    final rows = <List<MapEntry<String, int>>>[];
    for (var i = 0; i < entries.length; i += _perRow) {
      final end = i + _perRow > entries.length ? entries.length : i + _perRow;
      rows.add(entries.sublist(i, end));
    }

    return Column(
      children: [
        for (var r = 0; r < rows.length; r++) ...[
          if (r > 0) const SizedBox(height: _gap),
          Row(
            children: [
              for (var i = 0; i < rows[r].length; i++) ...[
                if (i > 0) const SizedBox(width: _gap),
                Expanded(
                  child: _CategoryPill(
                    label: S.t('cat.${rows[r][i].key}'),
                    color: Color(rows[r][i].value),
                    selected: value == rows[r][i].key,
                    onTap: () => onChanged(rows[r][i].key),
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _CategoryPill extends StatelessWidget {
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryPill({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: 46,
        decoration: BoxDecoration(
          color: selected ? AppColors.tint(color, 0.14) : p.inputFill,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? color : p.border,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (selected)
                        Icon(Icons.check_circle, size: 16, color: color)
                      else
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                        ),
                      const SizedBox(width: 6),
                      Text(
                        label,
                        style: TextStyle(
                          color: selected ? color : p.textPrimary,
                          fontSize: 13.5,
                          fontWeight:
                              selected ? FontWeight.w800 : FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
