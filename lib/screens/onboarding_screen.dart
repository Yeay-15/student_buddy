import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../services/storage_service.dart';
import '../widgets/language_switcher.dart';
import '../theme/app_theme.dart';
import 'auth/create_account_screen.dart';

class _Slide {
  final String image;
  final String title;
  final String subtitle;
  final IconData icon;

  const _Slide({
    required this.image,
    required this.title,
    required this.subtitle,
    required this.icon,
  });
}

List<_Slide> get _slides => [
  _Slide(
    image: 'assets/images/intro_1.png',
    title: S.t('onb.1.title'),
    subtitle: S.t('onb.1.sub'),
    icon: Icons.school_outlined,
  ),
  _Slide(
    image: 'assets/images/intro_2.png',
    title: S.t('onb.2.title'),
    subtitle: S.t('onb.2.sub'),
    icon: Icons.alarm_on_outlined,
  ),
  _Slide(
    image: 'assets/images/intro_3.png',
    title: S.t('onb.3.title'),
    subtitle: S.t('onb.3.sub'),
    icon: Icons.groups_outlined,
  ),
  _Slide(
    image: 'assets/images/intro_4.png',
    title: S.t('onb.4.title'),
    subtitle: S.t('onb.4.sub'),
    icon: Icons.emoji_events_outlined,
  ),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _index = 0;

  bool get _isLast => _index == _slides.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final nav = Navigator.of(context);
    await StorageService.instance.markOnboardingSeen();
    nav.pushReplacement(
      MaterialPageRoute(builder: (_) => const CreateAccountScreen()),
    );
  }

  void _next() {
    if (_isLast) {
      _finish();
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Scaffold(
      backgroundColor: p.background,
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _slides.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) => _SlideView(slide: _slides[i]),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (i) {
                  final active = i == _index;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: active
                          ? AppColors.primary
                          : p.textSecondary.withAlpha(110),
                    ),
                  );
                }),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
                child: SafeArea(
                  top: false,
                  child: ElevatedButton(
                    onPressed: _next,
                    child: Text(_isLast ? S.t('onb.getStarted') : S.t('onb.next')),
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            top: 0,
            left: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(left: 16, top: 8),
                child: LanguageSwitcher(onChanged: () => setState(() {})),
              ),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: SafeArea(
              child: TextButton(
                onPressed: _finish,
                child: Text(
                  S.t('onb.skip'),
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SlideView extends StatelessWidget {
  final _Slide slide;
  const _SlideView({required this.slide});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      children: [
        Expanded(
          flex: 11,
          child: SizedBox(
            width: double.infinity,
            child: Image.asset(
              slide.image,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorBuilder: (context, error, stack) => Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1E3A8A), Color(0xFF0F1115)],
                  ),
                ),
                child: Center(
                  child: Icon(slide.icon, size: 96, color: Colors.white70),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          flex: 7,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  slide.title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  slide.subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: p.textSecondary,
                    fontSize: 16,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
