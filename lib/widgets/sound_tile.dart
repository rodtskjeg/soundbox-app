import 'package:flutter/cupertino.dart';

class SoundTile extends StatelessWidget {
  final String soundName;
  final bool isPlaying;
  final VoidCallback onTap;

  const SoundTile({
    super.key,
    required this.soundName,
    required this.isPlaying,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoListTile(
      title: Text(soundName),
      leading: Icon(isPlaying ? CupertinoIcons.pause : CupertinoIcons.play),
      onTap: onTap,
    );
  }
}
