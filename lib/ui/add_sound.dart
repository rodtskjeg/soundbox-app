import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/database.dart';
import '../data/link_importer.dart';
import '../data/pickers.dart';
import '../data/sound_repository.dart';
import '../state/player.dart';
import '../state/settings.dart';
import 'screens/freesound_key_screen.dart';
import 'screens/freesound_screen.dart';
import 'screens/link_screen.dart';
import 'widgets/controls.dart';

/// Lets the user choose a sound from one of the three sources.
/// Returns null if they changed their mind.
Future<NewSound?> chooseSound(BuildContext context) async {
  final source = await showAppSheet<SoundSource>(
    context,
    title: 'Add a sound',
    builder: (context) {
      Widget option(
        SoundSource source,
        IconData icon,
        String title,
        String text,
      ) => ListCard(
        leading: Icon(icon),
        title: title,
        subtitle: text,
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => Navigator.pop(context, source),
      );
      return Column(
        children: [
          option(
            SoundSource.freesound,
            Icons.search_rounded,
            'Search Freesound',
            'Free sounds from other creators',
          ),
          option(
            SoundSource.file,
            Icons.insert_drive_file_outlined,
            'Choose a file',
            'An audio file on this phone',
          ),
          option(
            SoundSource.link,
            Icons.link_rounded,
            'Paste a link',
            'A direct audio link or one myinstants sound',
          ),
        ],
      );
    },
  );
  if (source == null || !context.mounted) return null;
  switch (source) {
    case SoundSource.file:
      return chooseSoundFile(context);
    case SoundSource.link:
      return Navigator.push(
        context,
        MaterialPageRoute<NewSound>(builder: (_) => const LinkScreen()),
      );
    case SoundSource.freesound:
      if (context.read<Settings>().freesoundKey == null) {
        final saved = await Navigator.push(
          context,
          MaterialPageRoute<bool>(builder: (_) => const FreesoundKeyScreen()),
        );
        if (saved != true || !context.mounted) return null;
      }
      return Navigator.push(
        context,
        MaterialPageRoute<NewSound>(builder: (_) => const FreesoundScreen()),
      );
  }
}

Future<NewSound?> chooseSoundFile(BuildContext context) async {
  final player = context.read<Player>();
  try {
    final file = await context.read<Pickers>().audio();
    if (file == null) return null;
    if (await player.canPlay(file)) {
      final name = LinkImporter.suggestName(file.uri);
      return NewSound(
        name: name.isEmpty ? 'Sound' : name,
        file: file,
        source: SoundSource.file,
      );
    }
  } on Exception catch (error) {
    debugPrint('Could not open the chosen file: $error');
  }
  if (context.mounted) {
    showMessage(
      context,
      'This file can’t be played. Choose an mp3, wav, ogg, flac or m4a file.',
    );
  }
  return null;
}
