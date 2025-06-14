import 'package:flutter/foundation.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/sound_model.dart';

class AppState extends ChangeNotifier {
  final List<SoundCollection> _collections = [];
  final List<Sound> _instantSounds = [];
  final AudioPlayer _player = AudioPlayer();

  String? _currentlyPlayingSource;
  bool _isPlaying = false;

  List<SoundCollection> get collections => List.unmodifiable(_collections);
  List<Sound> get instantSounds => List.unmodifiable(_instantSounds);
  String? get currentlyPlayingSource => _currentlyPlayingSource;
  bool get isPlaying => _isPlaying;

  AppState() {
    _setupAudioPlayer();
  }

  void _setupAudioPlayer() {
    _player.onPlayerStateChanged.listen((PlayerState state) {
      _isPlaying = state == PlayerState.playing;
      if (state == PlayerState.completed || state == PlayerState.stopped) {
        _currentlyPlayingSource = null;
        _isPlaying = false;
      }
      notifyListeners();
    });
  }

  // Collection management
  void addCollection(SoundCollection collection) {
    _collections.add(collection);
    notifyListeners();
  }

  void removeCollection(SoundCollection collection) {
    _collections.remove(collection);
    notifyListeners();
  }

  // Sound management
  void addSoundToCollection(SoundCollection collection, Sound sound) {
    collection.addSound(sound);
    notifyListeners();
  }

  void removeSoundFromCollection(SoundCollection collection, Sound sound) {
    collection.removeSound(sound);
    notifyListeners();
  }

  void addInstantSound(Sound sound) {
    // Keep only the latest 3 instant sounds
    if (_instantSounds.length >= 3) {
      _instantSounds.removeAt(0);
    }
    _instantSounds.add(sound);
    notifyListeners();
  }

  void removeInstantSound(Sound sound) {
    _instantSounds.remove(sound);
    notifyListeners();
  } // Audio playback

  Future<bool> playSound(Sound sound) async {
    try {
      await _player.stop();

      debugPrint('=== Playing sound ===');
      debugPrint('Name: ${sound.name}');
      debugPrint('Source: ${sound.source}');
      debugPrint('Is remote: ${sound.isRemote}');

      if (sound.isRemote) {
        // For remote URLs, try to play with better error handling
        debugPrint('Attempting to play remote URL...');
        await _player.play(UrlSource(sound.source));
      } else {
        debugPrint('Attempting to play local file...');
        await _player.play(DeviceFileSource(sound.source));
      }

      _currentlyPlayingSource = sound.source;
      notifyListeners();

      debugPrint('Audio playback initiated successfully');
      return true;
    } catch (e) {
      debugPrint('=== Audio playback error ===');
      debugPrint('Error: $e');
      debugPrint('Sound: ${sound.name}');
      debugPrint('Source: ${sound.source}');
      debugPrint('Is remote: ${sound.isRemote}');

      // Reset state on error
      _currentlyPlayingSource = null;
      _isPlaying = false;
      notifyListeners();

      return false;
    }
  }

  Future<void> playCollection(SoundCollection collection) async {
    if (collection.sounds.isEmpty) return;

    // Play all sounds in the collection sequentially
    for (Sound sound in collection.sounds) {
      await playSound(sound);
      // Wait for the current sound to finish before playing the next
      await _waitForSoundToFinish();
    }
  }

  Future<void> _waitForSoundToFinish() async {
    while (_isPlaying) {
      await Future.delayed(const Duration(milliseconds: 100));
    }
  }

  Future<void> stopSound() async {
    await _player.stop();
    _currentlyPlayingSource = null;
    _isPlaying = false;
    notifyListeners();
  }

  bool isCurrentlyPlaying(String source) {
    return _currentlyPlayingSource == source && _isPlaying;
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}
