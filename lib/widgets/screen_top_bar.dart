import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Bar judul tipis di atas tiap tab (sesuai mockup), dengan garis bawah.
class ScreenTopBar extends StatelessWidget {
  final String title;
  const ScreenTopBar({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: double.infinity,
      height: 56,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: p.border)),
      ),
      child: Text(
        title,
        style: TextStyle(
          color: p.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
