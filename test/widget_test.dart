import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:api_academy/app.dart';
import 'package:api_academy/widgets/byte_story_stage.dart';
import 'package:flutter/material.dart';

void main() {
  testWidgets('v2 app opens the Byte-led learning home', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ApiAcademyApp());
    await tester.pumpAndSettle();
    expect(find.text('API ACADEMY'), findsOneWidget);
    expect(find.textContaining('Become an'), findsOneWidget);
    expect(find.text('PICK UP WHERE YOU LEFT OFF'), findsOneWidget);
  });

  testWidgets('API story Lottie asset loads without a rendering exception', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: ByteStoryStage(
          lessonId: 'api',
          title: 'What is an API?',
          beats: [
            StoryBeat('ORDER', 'A customer places an order', 'The request begins here.'),
            StoryBeat('KITCHEN', 'The kitchen prepares it', 'The server processes the request.'),
            StoryBeat('REPLY', 'The answer comes back', 'The response reaches the customer.'),
          ],
          ),
        ),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    expect(find.text('BYTE’S STORY'), findsOneWidget);
  });
}
