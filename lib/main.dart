import 'package:material_ui/material_ui.dart';

import 'l10n/app_strings.dart';
import 'screens/auth/login_screen.dart';
import 'screens/main_shell.dart';
import 'screens/onboarding_screen.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.instance.init();
  runApp(const StudyBuddyApp());
}

class StudyBuddyApp extends StatefulWidget {
  const StudyBuddyApp({super.key});

  @override
  State<StudyBuddyApp> createState() => _StudyBuddyAppState();
}

class _StudyBuddyAppState extends State<StudyBuddyApp> {
  // Layar awal ditentukan sekali saat start. Perpindahan layar berikutnya
  // ditangani navigasi eksplisit (login, register, logout).
  late final Widget _home = _resolveHome();

  Widget _resolveHome() {
    final storage = StorageService.instance;
    if (storage.isLoggedIn) return const MainShell();
    if (!storage.settings.onboardingSeen) return const OnboardingScreen();
    return const LoginScreen();
  }

  @override
  Widget build(BuildContext context) {
    final storage = StorageService.instance;
    return ListenableBuilder(
      listenable: storage,
      builder: (context, _) {
        return MaterialApp(
          title: 'StudyBuddy',
          // Locale mengikuti pilihan bahasa agar date/time picker bawaan
          // (nama bulan/hari) ikut berbahasa Indonesia / Inggris.
          locale: Locale(storage.language.code),
          supportedLocales: const [Locale('id'), Locale('en')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: storage.themeMode,
          home: _home,
        );
      },
    );
  }
}
