# Voice Recorder
A powerful, professional-grade voice recording library for Flutter with a focus on cross-platform reliability and high-quality audio capture. Perfect for voice notes, interview apps, and any application requiring robust audio recording capabilities.

Supports real-time amplitude monitoring, customizable recording paths, and out-of-the-box compatibility with Web, Android, and iOS.

## ✨ Features
- 🎙️ **Multi-Platform Support**: Seamless recording on Android, iOS, and Web with zero configuration.
- 🌊 **Real-time Visualization**: Stream amplitude data for building beautiful waveforms.
- 🔊 **Web-Optimized Playback**: Built-in support for Blob URL playback using modern audio engines.
- ⚡ **Reactive State Management**: Streams for recording state, duration, and volume levels.
- 🏗️ **Clean Architecture**: A simplified `VoiceRecorder` controller that abstracts away complex platform-specific logic.
- 🎨 **Material 3 & Web Ready**: Includes a professional example app with pulsing animations and intuitive controls.
- 🛠️ **Error Handling**: Comprehensive error catching for permissions, hardware failures, and browser restrictions.

## ✨ Preview
![voice_recorder.gif](assets/voice_recorder.gif)
## ✨ Installation
Add this to your package's `pubspec.yaml` file:

```yaml
dependencies:
  voice_recorder:
    path: ../voice_recorder
```

From git:

```yaml
dependencies:
  voice_recorder:
    git:
      url: https://github.com/yourusername/voice_recorder.git
```

Then Run:
```bash
flutter pub get
```

## 📁 Folder Structure
```text
voice_recorder/
│
├── lib/
│   ├── voice_recorder.dart
│   └── src/
│       ├── voice_recorder_impl.dart
│       └── recorder_state.dart
│
├── example/
│   └── lib/main.dart
│
└── README.md
```

## 🚀 Usage
```dart
import 'package:flutter/material.dart';
import 'package:voice_recorder/voice_recorder.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: RecorderScreen(),
    );
  }
}

class RecorderScreen extends StatefulWidget {
  const RecorderScreen({super.key});

  @override
  State<RecorderScreen> createState() => _RecorderScreenState();
}

class _RecorderScreenState extends State<RecorderScreen> {
  final VoiceRecorder _recorder = VoiceRecorder();
  String? _lastPath;

  @override
  void dispose() {
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    try {
      await _recorder.start();
    } catch (e) {
      print('Error starting: $e');
    }
  }

  Future<void> _stopRecording() async {
    final path = await _recorder.stop();
    setState(() => _lastPath = path);
    print('Saved to: $path');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Voice Recorder Pro")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            StreamBuilder<Duration>(
              stream: _recorder.onDurationChanged,
              builder: (context, snapshot) {
                final duration = snapshot.data ?? Duration.zero;
                return Text(
                  '${duration.inSeconds}s',
                  style: Theme.of(context).textTheme.headlineLarge,
                );
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _startRecording,
              child: const Text('Start Recording'),
            ),
            ElevatedButton(
              onPressed: _stopRecording,
              child: const Text('Stop Recording'),
            ),
          ],
        ),
      ),
    );
  }
}
```

## 📜 License
MIT License

Copyright (c) 2025 Excelsior Technologies

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
