import 'dart:async';
import 'dart:io';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_soloud/flutter_soloud.dart';

import 'audio_engine.dart';

class SoLoudAudioEngine implements AudioEngine {
  SoLoudAudioEngine(this._soloud);

  final SoLoud _soloud;
  final Map<String, Future<AudioSource>> _sources = {};
  final Map<int, (SoundHandle, Duration)> _voices = {};
  AudioSession? _session;
  Future<void>? _starting;

  /// Short enough to feel instant, long enough to avoid a click.
  static const _fade = Duration(milliseconds: 15);

  /// Bigger files are read while they play, because unpacking a file takes a
  /// lot of memory: a minute of stereo sound needs about 20 MB. An mp3 grows to
  /// roughly 20 times its size, a wav file only doubles.
  static bool _fitsInMemory(String path, int bytes) =>
      bytes <= (path.toLowerCase().endsWith('.wav') ? 2 << 20 : 256 << 10);

  Future<void> _start() => _starting ??= _init().catchError((Object error) {
    _starting = null;
    throw error;
  });

  Future<void> _init() async {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());
    if (!_soloud.isInitialized) {
      // A smaller buffer than the default makes pads react faster.
      await _soloud.init(bufferSize: 1024);
    }
    _soloud.setMaxActiveVoiceCount(32);
    session.interruptionEventStream.listen(_onInterruption);
    // Headphones pulled out: do not blast the room.
    session.becomingNoisyEventStream.listen((_) => stopAll());
    _session = session;
  }

  void _onInterruption(AudioInterruptionEvent event) {
    if (event.begin && event.type == AudioInterruptionType.duck) {
      _soloud.setGlobalVolume(0.3);
      return;
    }
    // Android sends "unknown" when another app took over for good. No "end"
    // follows, so paused pads would look like they play but stay silent.
    if (event.begin &&
        event.type == AudioInterruptionType.unknown &&
        Platform.isAndroid) {
      stopAll();
      return;
    }
    if (!event.begin) _soloud.setGlobalVolume(1);
    for (final (handle, _) in _voices.values) {
      if (_soloud.getIsValidVoiceHandle(handle)) {
        _soloud.setPause(handle, event.begin);
      }
    }
  }

  Future<AudioSource> _source(String path) {
    final existing = _sources[path];
    if (existing != null) return existing;
    final loading = _load(path);
    _sources[path] = loading;
    // Forget failures, so a repaired file can be tried again.
    loading.then<void>(
      (_) {},
      onError: (Object _) {
        if (identical(_sources[path], loading)) _sources.remove(path);
      },
    );
    return loading;
  }

  Future<AudioSource> _load(String path) async {
    try {
      await _start();
    } on Exception catch (error) {
      debugPrint('Could not start the audio engine: $error');
      throw const AudioUnavailableException();
    }
    final file = File(path);
    if (!await file.exists()) throw SoundLoadException(path);
    final small = _fitsInMemory(path, await file.length());
    try {
      return await _soloud.loadFile(
        path,
        mode: small ? LoadMode.memory : LoadMode.disk,
      );
    } on SoLoudException catch (error) {
      debugPrint('Could not load a sound: $error');
      throw SoundLoadException(path);
    }
  }

  @override
  Future<void> load(String path) => _source(path);

  @override
  Future<void> unload(String path) async {
    final loading = _sources.remove(path);
    if (loading == null) return;
    try {
      await _soloud.disposeSource(await loading);
    } on Exception {
      // Nothing was loaded, so there is nothing to free.
    }
  }

  @override
  Future<int> play(
    String path, {
    required double volume,
    required bool loop,
  }) async {
    final source = await _source(path);
    var allowed = false;
    try {
      allowed = await _session?.setActive(true) ?? true;
    } on Exception catch (error) {
      debugPrint('Could not activate audio: $error');
    }
    if (!allowed) throw const AudioUnavailableException();
    try {
      final handle = _soloud.play(source, volume: volume, looping: loop);
      final length = _soloud.getLength(source);
      _voices[handle.id] = (handle, length);
      _lengths[path] = length;
      return handle.id;
    } on Exception catch (error) {
      // Long files are read while they play, so they can also vanish now.
      debugPrint('Could not play a sound: $error');
      await unload(path);
      throw SoundLoadException(path);
    }
  }

  final Map<String, Duration> _lengths = {};

  @override
  Duration length(String path) => _lengths[path] ?? Duration.zero;

  @override
  Future<void> stop(int voice) async {
    final entry = _voices.remove(voice);
    if (entry == null || !_soloud.getIsValidVoiceHandle(entry.$1)) return;
    await _soloud.stop(entry.$1, fadeOut: _fade);
  }

  @override
  Future<void> stopAll() async {
    await Future.wait([for (final voice in _voices.keys.toList()) stop(voice)]);
  }

  @override
  void setVolume(int voice, double volume) {
    final entry = _voices[voice];
    if (entry != null && _soloud.getIsValidVoiceHandle(entry.$1)) {
      _soloud.setVolume(entry.$1, volume);
    }
  }

  @override
  double? progress(int voice) {
    final entry = _voices[voice];
    if (entry == null) return null;
    final (handle, length) = entry;
    if (!_soloud.getIsValidVoiceHandle(handle)) {
      _voices.remove(voice);
      return null;
    }
    if (length == Duration.zero) return 0;
    final position = _soloud.getPosition(handle).inMicroseconds;
    return (position / length.inMicroseconds).clamp(0.0, 1.0);
  }
}
