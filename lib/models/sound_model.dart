class Sound {
  final String name;
  final String source; // Either URL or local file path
  final bool isRemote; // true if URL, false if local file

  Sound({required this.name, required this.source, required this.isRemote});

  // Factory constructor for URL sounds
  factory Sound.fromUrl(String name, String url) {
    return Sound(name: name, source: url, isRemote: true);
  }

  // Factory constructor for local file sounds
  factory Sound.fromFile(String name, String filePath) {
    return Sound(name: name, source: filePath, isRemote: false);
  }
}

class SoundCollection {
  final String name;
  final List<Sound> sounds;

  SoundCollection({required this.name, List<Sound>? sounds})
    : sounds = sounds ?? [];

  void addSound(Sound sound) {
    sounds.add(sound);
  }

  void removeSound(Sound sound) {
    sounds.remove(sound);
  }
}
