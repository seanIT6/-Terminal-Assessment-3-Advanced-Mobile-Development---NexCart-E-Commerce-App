import 'package:flutter_test/flutter_test.dart';
import 'package:mobdev_final_app/main.dart';
import 'package:mobdev_final_app/services/preferences_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Login screen is shown when logged out', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await PreferencesService.create();
    await tester.pumpWidget(NexCartApp(prefs: prefs));
    await tester.pumpAndSettle();
    expect(find.text('NexCart'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
  });
}
