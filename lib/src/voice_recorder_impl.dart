import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:record/record.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'recorder_state.dart';

/// A simplified voice recorder library.
class VoiceRecorder {
  final AudioRecorder _recorder = AudioRecorder();
  
  RecorderState _state = RecorderState.initial;
  final _stateController = StreamController<RecorderState>.broadcast();
  final _durationController = StreamController<Duration>.broadcast();
  
  Timer? _timer;
  Duration _duration = Duration.zero;

  /// Returns the current state of the recorder.
  RecorderState get state => _state;

  /// Stream that emits the current state of the recorder.
  Stream<RecorderState> get onStateChanged => _stateController.stream;

  /// Stream that emits the current recording duration.
  Stream<Duration> get onDurationChanged => _durationController.stream;

  /// Stream that emits the current amplitude.
  Stream<Amplitude> onAmplitudeChanged(Duration interval) => 
      _recorder.onAmplitudeChanged(interval);

  /// Checks and requests microphone permission.
  Future<bool> hasPermission() async {
    final status = await Permission.microphone.status;
    if (status.isGranted) return true;
    
    final result = await Permission.microphone.request();
    return result.isGranted;
  }

  /// Starts recording.
  /// 
  /// If [path] is not provided, a temporary file will be created.
  Future<void> start({String? path}) async {
    if (await _recorder.isRecording()) return;
    if (!await hasPermission()) {
      throw Exception('Microphone permission not granted');
    }

    String recordPath = path ?? await _generateDefaultPath();
    
    final config = kIsWeb 
        ? const RecordConfig(encoder: AudioEncoder.wav) 
        : const RecordConfig(); // Default configuration (AAC)
    
    if (kIsWeb) {
      print('VoiceRecorder: Starting web recording (WAV)');
    } else {
      print('VoiceRecorder: Starting recording at $recordPath');
    }

    await _recorder.start(config, path: recordPath);
    
    _state = RecorderState.recording;
    _stateController.add(_state);
    
    _startTimer();
  }

  /// Stops the current recording and returns the file path.
  Future<String?> stop() async {
    final path = await _recorder.stop();
    print('VoiceRecorder: Stopped recording. Path: $path');
    _stopTimer();
    _duration = Duration.zero;
    _durationController.add(_duration);
    
    _state = RecorderState.stopped;
    _stateController.add(_state);
    
    return path;
  }

  /// Pauses the current recording.
  Future<void> pause() async {
    await _recorder.pause();
    _timer?.cancel();
    
    _state = RecorderState.paused;
    _stateController.add(_state);
  }

  /// Resumes a paused recording.
  Future<void> resume() async {
    await _recorder.resume();
    _startTimer();
    
    _state = RecorderState.recording;
    _stateController.add(_state);
  }

  /// Disposes the recorder and closes streams.
  Future<void> dispose() async {
    _timer?.cancel();
    await _recorder.dispose();
    await _stateController.close();
    await _durationController.close();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _duration += const Duration(seconds: 1);
      _durationController.add(_duration);
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  Future<String> _generateDefaultPath() async {
    if (kIsWeb) return '';
    final directory = await getTemporaryDirectory();
    return '${directory.path}/recording_${DateTime.now().millisecondsSinceEpoch}.m4a';
  }
}
