import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:api_academy/main.dart';

void main() {
  testWidgets('v2 app opens the Byte-led learning home', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ApiAcademyApp());
    await tester.pumpAndSettle();
    expect(find.text('API ACADEMY'), findsOneWidget);
    expect(find.textContaining('Become an'), findsOneWidget);
    expect(find.text('PICK UP WHERE YOU LEFT OFF'), findsOneWidget);
  });
}
