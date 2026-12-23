/// Icons a pad or cover can use. The key is stored in the database and is also
/// the file name in `assets/icons/`; the value is read out by screen readers.
///
/// Artwork: Lorc and Delapouite, https://game-icons.net, CC BY 3.0.
const Map<String, String> padIcons = {
  'rain': 'Rain',
  'drip': 'Dripping water',
  'storm': 'Thunderstorm',
  'thunder': 'Thunder',
  'wind': 'Wind',
  'waves': 'Waves',
  'campfire': 'Campfire',
  'torch': 'Torch',
  'sun': 'Sun',
  'moon': 'Moon',
  'forest': 'Forest',
  'pine': 'Pine tree',
  'cave': 'Cave',
  'castle': 'Castle',
  'village': 'Village',
  'tavern': 'Beer mug',
  'door': 'Door',
  'key': 'Key',
  'chest': 'Chest',
  'coins': 'Coins',
  'bell': 'Bell',
  'anchor': 'Anchor',
  'gears': 'Gears',
  'clock': 'Clockwork',
  'hourglass': 'Hourglass',
  'sword': 'Crossed swords',
  'clash': 'Sword clash',
  'arrow': 'Bow and arrow',
  'axe': 'Axe',
  'hammer': 'War hammer',
  'anvil': 'Anvil',
  'cannon': 'Cannon',
  'explosion': 'Explosion',
  'spell': 'Magic wand',
  'swirl': 'Magic swirl',
  'potion': 'Potion',
  'flask': 'Round flask',
  'spellbook': 'Spell book',
  'book': 'Open book',
  'scroll': 'Scroll',
  'map': 'Treasure map',
  'dragon': 'Dragon',
  'wolf': 'Wolf',
  'horse': 'Horse',
  'raven': 'Raven',
  'owl': 'Owl',
  'bat': 'Bat',
  'snake': 'Snake',
  'frog': 'Frog',
  'ghost': 'Ghost',
  'skull': 'Skull',
  'goblin': 'Goblin',
  'orc': 'Orc',
  'vampire': 'Vampire',
  'minion': 'Demon',
  'scream': 'Scream',
  'shout': 'Shout',
  'heartbeat': 'Heartbeat',
  'boots': 'Boots',
  'drums': 'Drum',
  'trumpet': 'Trumpet',
  'harp': 'Harp',
  'lyre': 'Lyre',
  'notes': 'Musical notes',
  'speaker': 'Speaker',
  'crown': 'Crown',
  'trophy': 'Trophy',
  'party': 'Party popper',
  'd20': 'Twenty-sided die',
  'd6': 'Six-sided die',
};

const String fallbackPadIcon = 'speaker';

String padIconAsset(String key) =>
    'assets/icons/${padIcons.containsKey(key) ? key : fallbackPadIcon}.svg';

/// Picks an icon that fits a sound's name, such as the door for "Door creak".
String suggestPadIcon(String name) {
  final words = name.toLowerCase().split(RegExp('[^a-z0-9]+')).toSet();
  bool has(String word) => words.contains(word) || words.contains('${word}s');
  for (final MapEntry(:key, :value) in padIcons.entries) {
    if (has(key) || value.toLowerCase().split(' ').any(_isTelling(has))) {
      return key;
    }
  }
  return fallbackPadIcon;
}

bool Function(String) _isTelling(bool Function(String) has) =>
    (word) => !_vague.contains(word) && has(word);

const _vague = {
  'and',
  'water',
  'round',
  'open',
  'sided',
  'tree',
  'war',
  'magic',
};
