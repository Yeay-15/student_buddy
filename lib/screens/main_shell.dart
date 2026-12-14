import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'analytics_screen.dart';
import 'calendar_screen.dart';
import 'dashboard_screen.dart';
import 'groups_screen.dart';
import 'settings_screen.dart';
import 'tasks_screen.dart';

/// Shell utama dengan 6 tab.
///
/// Pindah tab dari layar mana pun (mis. "See all >" di Dashboard):
///   MainShell.goToTab(MainShell.tabTasks);
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  static const int tabDashboard = 0;
  static const int tabCalendar = 1;
  static const int tabTasks = 2;
  static const int tabGroups = 3;
  static const int tabAnalytics = 4;
  static const int tabSettings = 5;

  static final ValueNotifier<int> tabNotifier = ValueNotifier<int>(0);

  static void goToTab(int index) => tabNotifier.value = index;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final List<Widget> _tabs = const [
    DashboardScreen(),
    CalendarScreen(),
    TasksScreen(),
    GroupsScreen(),
    AnalyticsScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    MainShell.tabNotifier.value = 0;
  }

  @override
  Widget build(BuildContext context) {
    // Dengarkan storage supaya label navigasi ikut berganti saat bahasa diubah.
    return ListenableBuilder(
      listenable: StorageService.instance,
      builder: (context, _) => ValueListenableBuilder<int>(
      valueListenable: MainShell.tabNotifier,
      builder: (context, index, _) {
        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: IndexedStack(index: index, children: _tabs),
          ),
          bottomNavigationBar: _BottomBar(
            currentIndex: index,
            onTap: (i) => MainShell.tabNotifier.value = i,
            items: [
              _NavItem(Icons.blur_circular_outlined, Icons.blur_circular,
                  S.t('nav.dashboard')),
              _NavItem(Icons.calendar_today_outlined, Icons.calendar_today,
                  S.t('nav.calendar')),
              _NavItem(Icons.assignment_outlined, Icons.assignment,
                  S.t('nav.tasks')),
              _NavItem(Icons.people_outline, Icons.people,
                  S.t('nav.groups')),
              _NavItem(Icons.bar_chart_outlined, Icons.bar_chart,
                  S.t('nav.analytics')),
              _NavItem(Icons.settings_outlined, Icons.settings,
                  S.t('nav.settings')),
            ],
          ),
        );
      },
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const _NavItem(this.icon, this.activeIcon, this.label);
}

/// Bar navigasi bawah dengan 6 slot sama lebar.
/// Label dikecilkan otomatis (FittedBox) bila tidak muat, jadi teks panjang
/// seperti "Pengaturan" tidak menempel ke tepi layar atau tergeser.
class _BottomBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<_NavItem> items;

  const _BottomBar({
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(top: BorderSide(color: p.border)),
      ),
      child: SafeArea(
        top: false,
        child: MediaQuery(
          // Jangan ikut membesar saat ukuran font sistem dibesarkan.
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
          child: SizedBox(
            height: 62,
            child: Row(
              children: [
                for (int i = 0; i < items.length; i++)
                  Expanded(
                    child: _BarButton(
                      item: items[i],
                      selected: i == currentIndex,
                      onTap: () => onTap(i),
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

class _BarButton extends StatelessWidget {
  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  const _BarButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final color = selected ? AppColors.primary : p.textSecondary;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(selected ? item.activeIcon : item.icon,
                  size: 24, color: color),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  item.label,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}