import 'package:flutter_test/flutter_test.dart';
import 'package:voice_recorder/voice_recorder.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('VoiceRecorder initial state is initial', () {
    final recorder = VoiceRecorder();
    expect(recorder.state, RecorderState.initial);
  });
}
