import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:student_buddy/main.dart';
import 'package:student_buddy/services/storage_service.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await StorageService.instance.init();
  });

  testWidgets('install bersih menampilkan onboarding', (tester) async {
    await tester.pumpWidget(const StudyBuddyApp());
    await tester.pump();

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
  });

  testWidgets('Skip membawa ke layar Create Account', (tester) async {
    await tester.pumpWidget(const StudyBuddyApp());
    await tester.pump();

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Join StudyBuddy to boost your academic success'),
        findsOneWidget);
  });
}
