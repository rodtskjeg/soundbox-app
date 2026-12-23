import 'package:soundbox/audio/audio_engine.dart';
import 'package:soundbox/state/settings.dart';

class FakeVoice {
  FakeVoice(this.path, this.volume, this.loop);

  final String path;
  double volume;
  final bool loop;
  double progress = 0;
}

class FakeAudioEngine implements AudioEngine {
  final Map<int, FakeVoice> voices = {};
  final Set<String> loaded = {};
  final Set<String> broken = {};
  Duration soundLength = const Duration(seconds: 2);

  /// As during a phone call.
  bool unavailable = false;

  /// Set to hold back loading until it completes.
  Future<void>? loadGate;
  final Map<String, int> _unloads = {};
  int _next = 1;

  Iterable<String> get playingPaths => voices.values.map((v) => v.path);

  void finish(String path) => voices.removeWhere((_, v) => v.path == path);

  @override
  Future<void> load(String path) async {
    final unloads = _unloads[path];
    await loadGate;
    // Like the real engine: freed while loading means not usable afterwards.
    if (unloads != _unloads[path]) return;
    if (broken.any(path.endsWith)) throw SoundLoadException(path);
    loaded.add(path);
  }

  @override
  Future<void> unload(String path) async {
    _unloads[path] = (_unloads[path] ?? 0) + 1;
    loaded.remove(path);
    finish(path);
  }

  @override
  Future<int> play(
    String path, {
    required double volume,
    required bool loop,
  }) async {
    await load(path);
    if (unavailable) throw const AudioUnavailableException();
    if (!loaded.contains(path)) throw StateError('$path was freed');
    voices[_next] = FakeVoice(path, volume, loop);
    return _next++;
  }

  @override
  Future<void> stop(int voice) async => voices.remove(voice);

  @override
  Future<void> stopAll() async => voices.clear();

  @override
  void setVolume(int voice, double volume) => voices[voice]?.volume = volume;

  @override
  double? progress(int voice) => voices[voice]?.progress;

  @override
  Duration length(String path) => soundLength;
}

class MemoryKeyStore implements KeyStore {
  MemoryKeyStore([this.key]);

  String? key;

  @override
  Future<String?> read() async => key;

  @override
  Future<void> write(String? value) async => key = value;
}
