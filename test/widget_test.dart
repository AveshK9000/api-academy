import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:api_academy/main.dart';

void main() {
  testWidgets('shows API Academy home and learning paths', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ApiAcademyApp());
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('API Academy'), findsWidgets);
    expect(find.text('Your API journey'), findsOneWidget);
    expect(find.text('Learn with Byte'), findsOneWidget);
    expect(find.text('Byte — your learning buddy'), findsOneWidget);
  });
}
