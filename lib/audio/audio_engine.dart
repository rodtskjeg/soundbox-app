/// Plays sound files. Several voices can run at once, also of the same file.
///
/// The app only talks to this interface, so tests can use a fake.
abstract interface class AudioEngine {
  /// Gets [path] ready for instant playback. Throws [SoundLoadException] if
  /// the file is missing or is not a sound this phone can play, and
  /// [AudioUnavailableException] if the phone cannot play anything.
  Future<void> load(String path);

  /// Frees the memory of a loaded file and stops its voices.
  Future<void> unload(String path);

  /// Starts a new voice and returns its id. Loads the file if needed.
  Future<int> play(String path, {required double volume, required bool loop});

  Future<void> stop(int voice);

  Future<void> stopAll();

  void setVolume(int voice, double volume);

  /// From 0 to 1, or null once the voice has ended.
  double? progress(int voice);

  /// The length of a loaded file.
  Duration length(String path);
}

/// The phone does not let the app play sound right now, for example during a
/// call. The files themselves are fine.
class AudioUnavailableException implements Exception {
  const AudioUnavailableException();
}

class SoundLoadException implements Exception {
  const SoundLoadException(this.path);

  final String path;

  @override
  String toString() => 'SoundLoadException($path)';
}
