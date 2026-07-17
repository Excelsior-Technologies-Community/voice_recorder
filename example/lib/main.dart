import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:voice_recorder/voice_recorder.dart' as vr;
import 'package:audio_waveforms/audio_waveforms.dart' hide PlayerState;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'dart:async';
import 'app_colors.dart';

void main() {
  runApp(const VoiceRecorderApp());
}

class VoiceRecorderApp extends StatelessWidget {
  const VoiceRecorderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: AppColors.background,
        textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
      ),
      home: const RecorderScreen(),
    );
  }
}

class RecorderScreen extends StatefulWidget {
  const RecorderScreen({super.key});

  @override
  State<RecorderScreen> createState() => _RecorderScreenState();
}

class _RecorderScreenState extends State<RecorderScreen> {
  final vr.VoiceRecorder _recorder = vr.VoiceRecorder();
  final RecorderController _waveformController = RecorderController();
  final AudioPlayer _audioPlayer = AudioPlayer();
  
  StreamSubscription? _amplitudeSub;
  String? _lastPath;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() => _isPlaying = state == PlayerState.playing);
      }
    });
  }

  @override
  void dispose() {
    _amplitudeSub?.cancel();
    _waveformController.dispose();
    _audioPlayer.dispose();
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _handleStart() async {
    try {
      if (_isPlaying) await _audioPlayer.stop();
      await _recorder.start();
      if (!kIsWeb) {
        _waveformController.record(); // Visual only start
      }
      _amplitudeSub = _recorder.onAmplitudeChanged(const Duration(milliseconds: 100)).listen((amp) {
        // In a real scenario, you'd feed this into the waveform controller
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error),
      );
    }
  }

  Future<void> _handleStop() async {
    try {
      final path = await _recorder.stop();
      if (!kIsWeb) {
        await _waveformController.stop();
      }
      setState(() => _lastPath = path);
      _amplitudeSub?.cancel();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Stop Error: $e'), backgroundColor: AppColors.error),
      );
    }
  }

  Future<void> _handleDelete() async {
    try {
      if (_isPlaying) await _audioPlayer.stop();
      if (_recorder.state == vr.RecorderState.recording || _recorder.state == vr.RecorderState.paused) {
        await _recorder.stop();
      }
      setState(() {
        _lastPath = null;
      });
      _amplitudeSub?.cancel();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Delete Error: $e'), backgroundColor: AppColors.error),
      );
    }
  }

  Future<void> _togglePlayback() async {
    if (_lastPath == null || _lastPath!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No recording found to play')),
      );
      return;
    }
    
    try {
      if (_isPlaying) {
        await _audioPlayer.pause();
      } else {
        print('Example: Playing $_lastPath');
        await _audioPlayer.play(UrlSource(_lastPath!));
      }
    } catch (e) {
      print('Example: Playback error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Playback error: $e'), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 40),
              _buildHeader(),
              const Spacer(),
              _buildWaveformArea(),
              const Spacer(),
              _buildTimerArea(),
              const SizedBox(height: 40),
              _buildControls(),
              const SizedBox(height: 60),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Voice Recorder',
              style: GoogleFonts.inter(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              'High Quality Audio',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const FaIcon(FontAwesomeIcons.gear, color: AppColors.textSecondary, size: 20),
        ),
      ],
    ).animate().fadeIn(duration: 600.ms).slideY(begin: -0.2);
  }

  Widget _buildWaveformArea() {
    return StreamBuilder<vr.RecorderState>(
      stream: _recorder.onStateChanged,
      initialData: _recorder.state,
      builder: (context, snapshot) {
        final isRecording = snapshot.data == vr.RecorderState.recording;
        
        return Container(
          height: 200,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white10),
          ),
          child: Center(
            child: isRecording
                ? (kIsWeb ? _buildWebWaveform() : AudioWaveforms(
                    size: const Size(double.infinity, 100),
                    recorderController: _waveformController,
                    enableGesture: false,
                    waveStyle: const WaveStyle(
                      waveColor: AppColors.primary,
                      spacing: 8.0,
                      showMiddleLine: false,
                      extendWaveform: true,
                    ),
                  ))
                : FaIcon(
                    FontAwesomeIcons.microphone,
                    size: 64,
                    color: AppColors.textSecondary.withValues(alpha: 0.2),
                  ),
          ),
        ).animate(target: isRecording ? 1 : 0)
         .shimmer(duration: 2.seconds, color: AppColors.primary.withValues(alpha: 0.1))
         .scale(begin: const Offset(0.95, 0.95), end: const Offset(1, 1));
      },
    );
  }

  Widget _buildWebWaveform() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(15, (index) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          width: 4,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ).animate(onPlay: (controller) => controller.repeat(reverse: true))
         .scaleY(
           begin: 0.3, 
           end: 1.5, 
           duration: Duration(milliseconds: 400 + (index * 50)),
           curve: Curves.easeInOut,
         );
      }),
    );
  }

  Widget _buildTimerArea() {
    return StreamBuilder<Duration>(
      stream: _recorder.onDurationChanged,
      initialData: Duration.zero,
      builder: (context, snapshot) {
        final duration = snapshot.data ?? Duration.zero;
        final minutes = duration.inMinutes.toString().padLeft(2, '0');
        final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
        
        String displayPath = '';
        if (_lastPath != null) {
          if (kIsWeb) {
            displayPath = 'Web Recording Captured';
          } else {
            displayPath = 'Saved: ${_lastPath!.split('/').last}';
          }
        }

        return Column(
          children: [
            Text(
              '$minutes:$seconds',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 64,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
            if (_lastPath != null)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  displayPath,
                  style: const TextStyle(color: AppColors.accent, fontSize: 12),
                ),
              ).animate().fadeIn(),
          ],
        );
      },
    );
  }

  Widget _buildControls() {
    return StreamBuilder<vr.RecorderState>(
      stream: _recorder.onStateChanged,
      initialData: _recorder.state,
      builder: (context, snapshot) {
        final state = snapshot.data ?? vr.RecorderState.initial;
        
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildSmallFab(
              icon: FontAwesomeIcons.trash,
              onPressed: _lastPath != null || state == vr.RecorderState.recording || state == vr.RecorderState.paused ? () => _handleDelete() : null,
              color: Colors.white10,
            ),
            _buildMainFab(state),
            _buildSmallFab(
              icon: _isPlaying ? FontAwesomeIcons.pause : FontAwesomeIcons.play,
              onPressed: _lastPath != null && (state == vr.RecorderState.initial || state == vr.RecorderState.stopped) ? _togglePlayback : null,
              color: _lastPath != null ? AppColors.primary.withValues(alpha: 0.2) : Colors.white10,
            ),
          ],
        );
      },
    );
  }

  Widget _buildMainFab(vr.RecorderState state) {
    final isRecording = state == vr.RecorderState.recording;
    final isPaused = state == vr.RecorderState.paused;

    return GestureDetector(
      onTap: () {
        if (isRecording) {
          _handleStop();
        } else if (isPaused) {
          _recorder.resume();
          if (!kIsWeb) {
            _waveformController.record();
          }
        } else {
          _handleStart();
        }
      },
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          gradient: AppColors.gradientPrimary,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.3),
              blurRadius: 20,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Center(
          child: FaIcon(
            isRecording ? FontAwesomeIcons.stop : FontAwesomeIcons.microphone,
            color: Colors.white,
            size: 32,
          ),
        ),
      ).animate(target: isRecording ? 1 : 0)
       .scale(begin: const Offset(1, 1), end: const Offset(1.1, 1.1))
       .then()
       .shake(hz: 2, curve: Curves.easeInOut),
    );
  }

  Widget _buildSmallFab({
    required dynamic icon,
    required VoidCallback? onPressed,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
      child: IconButton(
        icon: FaIcon(icon),
        color: AppColors.textPrimary,
        iconSize: 20,
        onPressed: onPressed,
      ),
    );
  }
}
