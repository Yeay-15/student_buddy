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
    final p = context.palette;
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
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: p.border)),
            ),
            child: BottomNavigationBar(
              currentIndex: index,
              onTap: (i) => MainShell.tabNotifier.value = i,
              items: [
                BottomNavigationBarItem(
                  icon: const Icon(Icons.blur_circular_outlined),
                  activeIcon: const Icon(Icons.blur_circular),
                  label: S.t('nav.dashboard'),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.calendar_today_outlined),
                  activeIcon: const Icon(Icons.calendar_today),
                  label: S.t('nav.calendar'),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.assignment_outlined),
                  activeIcon: const Icon(Icons.assignment),
                  label: S.t('nav.tasks'),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.people_outline),
                  activeIcon: const Icon(Icons.people),
                  label: S.t('nav.groups'),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.bar_chart_outlined),
                  activeIcon: const Icon(Icons.bar_chart),
                  label: S.t('nav.analytics'),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.settings_outlined),
                  activeIcon: const Icon(Icons.settings),
                  label: S.t('nav.settings'),
                ),
              ],
            ),
          ),
        );
      },
      ),
    );
  }
}
