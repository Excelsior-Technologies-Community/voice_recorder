import 'package:flutter_test/flutter_test.dart';
import 'package:voice_recorder_example/main.dart';

void main() {
  testWidgets('Verify Voice Recorder Example loads', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const VoiceRecorderApp());

    // Verify that the title is present.
    expect(find.text('Voice Recorder'), findsOneWidget);
  });
}
