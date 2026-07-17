/// The state of the voice recorder.
enum RecorderState {
  /// The recorder is initial and not recording.
  initial,

  /// The recorder is currently recording.
  recording,

  /// The recorder is paused.
  paused,

  /// The recorder has stopped recording.
  stopped,
}
