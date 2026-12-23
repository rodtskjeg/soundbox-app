import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../audio/audio_engine.dart';
import '../data/database.dart';
import '../data/media_store.dart';
import '../data/sound_repository.dart';

/// A pad that is making sound right now.
class PlayingPad {
  PlayingPad._(this.pad, this._path, this._voice, this.length);

  Pad pad;
  final String _path;
  final int _voice;
  final Duration length;

  /// From 0 to 1. Changes many times per second, so listen to this directly
  /// instead of rebuilding a whole screen.
  final ValueNotifier<double> progress = ValueNotifier(0);

  /// Quick effects are over before anyone could reach a slider.
  bool get showInMixer => pad.loop || length >= const Duration(seconds: 10);
}

enum PlayResult {
  ok,

  /// The file is gone or is not a sound.
  broken,

  /// The phone plays nothing right now, for example during a call.
  unavailable,
}

/// Knows which pads are playing. Sounds keep going when the user switches to
/// another collection, so rain does not stop in the middle of a scene.
class Player extends ChangeNotifier {
  Player(this._engine, this._media);

  final AudioEngine _engine;
  final MediaStore _media;

  final Map<int, PlayingPad> _playing = {};
  final Set<int> _starting = {};

  /// Files that are being loaded for playback. They must not be freed.
  final List<String> _loading = [];
  final Set<int> _broken = {};
  Set<String> _wanted = {};
  Timer? _ticker;

  /// Goes up with every "stop all", so a sound that was still loading at that
  /// moment does not start afterwards.
  int _stopCount = 0;

  /// Goes up whenever pads are shown, so an older, slower call gives up.
  int _showCount = 0;

  Object? _previewKey;
  String? _previewPath;
  int? _previewVoice;
  int _previewCount = 0;

  List<PlayingPad> get playing => List.unmodifiable(_playing.values);

  /// What is being tried out, for example a search result.
  Object? get previewKey => _previewKey;

  PlayingPad? playingPad(int padId) => _playing[padId];

  /// True if the pad's file is gone or cannot be played.
  bool isBroken(int padId) => _broken.contains(padId);

  String _pathOf(Sound sound) => _media.resolve(sound.filePath).path;

  /// Call when a collection is shown and whenever its pads change.
  Future<void> showCollection(int collectionId, List<PadWithSound> pads) async {
    final showCount = ++_showCount;
    final byId = {for (final item in pads) item.pad.id: item};
    for (final entry in _playing.values.toList()) {
      if (entry.pad.collectionId != collectionId) continue;
      final now = byId[entry.pad.id];
      if (now == null ||
          _pathOf(now.sound) != entry._path ||
          now.pad.loop != entry.pad.loop) {
        await stopPad(entry.pad.id);
      } else {
        if (now.pad.volume != entry.pad.volume) {
          _engine.setVolume(entry._voice, now.pad.volume);
        }
        entry.pad = now.pad;
      }
    }

    if (showCount != _showCount) return;

    final wanted = {for (final item in pads) _pathOf(item.sound)};
    final old = _wanted.difference(wanted);
    _wanted = wanted;
    old.forEach(_releaseIfUnused);
    await Future.wait([for (final item in pads) _check(item, showCount)]);
    if (showCount == _showCount) notifyListeners();
  }

  Future<void> _check(PadWithSound item, int showCount) async {
    if (showCount != _showCount) return;
    try {
      await _engine.load(_pathOf(item.sound));
      _broken.remove(item.pad.id);
    } on SoundLoadException {
      _broken.add(item.pad.id);
    } on AudioUnavailableException {
      // Says nothing about the file. Tapping the pad tells the user.
    }
  }

  /// Plays the pad. A running loop stops; a running effect starts over.
  Future<PlayResult> tap(PadWithSound item) async {
    final id = item.pad.id;
    final running = _playing[id];
    if (running != null && item.pad.loop) {
      await stopPad(id);
      return PlayResult.ok;
    }
    if (!_starting.add(id)) return PlayResult.ok;
    final stopCount = _stopCount;
    final path = _pathOf(item.sound);
    _loading.add(path);
    try {
      if (running != null) unawaited(_engine.stop(running._voice));
      final voice = await _engine.play(
        path,
        volume: item.pad.volume,
        loop: item.pad.loop,
      );
      if (stopCount != _stopCount) {
        await _engine.stop(voice);
        return PlayResult.ok;
      }
      _playing[id] = PlayingPad._(item.pad, path, voice, _engine.length(path));
      _broken.remove(id);
      _ticker ??= Timer.periodic(const Duration(milliseconds: 50), _tick);
      notifyListeners();
      return PlayResult.ok;
    } on SoundLoadException {
      _playing.remove(id);
      _broken.add(id);
      notifyListeners();
      return PlayResult.broken;
    } on AudioUnavailableException {
      _playing.remove(id);
      notifyListeners();
      return PlayResult.unavailable;
    } finally {
      _starting.remove(id);
      _loading.remove(path);
      _releaseIfUnused(path);
    }
  }

  Future<void> stopPad(int padId) async {
    final entry = _playing.remove(padId);
    if (entry == null) return;
    notifyListeners();
    await _engine.stop(entry._voice);
    _releaseIfUnused(entry._path);
  }

  Future<void> stopCollection(int collectionId) => Future.wait([
    for (final entry in playing)
      if (entry.pad.collectionId == collectionId) stopPad(entry.pad.id),
  ]);

  Future<void> stopAll() async {
    _stopCount++;
    final paths = {for (final entry in _playing.values) entry._path};
    _playing.clear();
    await stopPreview();
    notifyListeners();
    await _engine.stopAll();
    paths.forEach(_releaseIfUnused);
  }

  /// Changes the volume of a playing pad at once. Saving it is up to the
  /// repository.
  void setVolume(int padId, double volume) {
    final entry = _playing[padId];
    if (entry == null) return;
    entry.pad = entry.pad.copyWith(volume: volume);
    _engine.setVolume(entry._voice, volume);
    notifyListeners();
  }

  /// Plays [file] once, outside of any pad.
  Future<PlayResult> preview(
    Object key,
    File file, {
    double volume = 0.8,
  }) async {
    await stopPreview();
    final count = ++_previewCount;
    final path = file.path;
    _previewKey = key;
    notifyListeners();
    _loading.add(path);
    try {
      final voice = await _engine.play(path, volume: volume, loop: false);
      if (count != _previewCount) {
        await _engine.stop(voice);
        return PlayResult.ok;
      }
      _previewVoice = voice;
      _previewPath = path;
      _ticker ??= Timer.periodic(const Duration(milliseconds: 50), _tick);
      return PlayResult.ok;
    } on Exception catch (error) {
      if (count == _previewCount) {
        _previewKey = null;
        notifyListeners();
      }
      return error is AudioUnavailableException
          ? PlayResult.unavailable
          : PlayResult.broken;
    } finally {
      _loading.remove(path);
      _releaseIfUnused(path);
    }
  }

  Future<void> stopPreview() async {
    _previewCount++;
    final voice = _previewVoice;
    final path = _previewPath;
    final wasActive = _previewKey != null;
    _previewKey = null;
    _previewVoice = null;
    _previewPath = null;
    if (wasActive) notifyListeners();
    if (voice != null) await _engine.stop(voice);
    if (path != null) _releaseIfUnused(path);
  }

  /// Checks that [file] is a sound before it is added to a pad.
  Future<bool> canPlay(File file) async {
    try {
      await _engine.load(file.path);
      _releaseIfUnused(file.path);
      return true;
    } on SoundLoadException {
      return false;
    } on AudioUnavailableException {
      // Cannot be checked now. The pad reports it later if the file is bad.
      return true;
    }
  }

  void _releaseIfUnused(String path) {
    final inUse =
        _wanted.contains(path) ||
        _previewPath == path ||
        _loading.contains(path) ||
        _playing.values.any((entry) => entry._path == path);
    if (!inUse) unawaited(_engine.unload(path));
  }

  void _tick(Timer _) {
    var changed = false;
    for (final entry in _playing.values.toList()) {
      final progress = _engine.progress(entry._voice);
      if (progress == null) {
        _playing.remove(entry.pad.id);
        _releaseIfUnused(entry._path);
        changed = true;
      } else {
        entry.progress.value = progress;
      }
    }
    final preview = _previewVoice;
    if (preview != null && _engine.progress(preview) == null) {
      unawaited(stopPreview());
    }
    if (_playing.isEmpty && _previewVoice == null) {
      _ticker?.cancel();
      _ticker = null;
    }
    if (changed) notifyListeners();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
