import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/database.dart';
import '../../data/sound_repository.dart';
import '../links.dart';
import '../theme.dart';
import '../widgets/controls.dart';

class CreditsScreen extends StatefulWidget {
  const CreditsScreen({super.key});

  @override
  State<CreditsScreen> createState() => _CreditsScreenState();
}

class _CreditsScreenState extends State<CreditsScreen> {
  late final Stream<List<Sound>> _sounds = context
      .read<SoundRepository>()
      .watchCredits();

  static const _openIcon = Icon(Icons.open_in_new_rounded, size: 20);

  static String _describe(Sound sound) {
    if (sound.source == SoundSource.freesound) {
      return '${sound.creator}, Freesound, ${sound.license}';
    }
    final host = Uri.tryParse(sound.sourceUrl ?? '')?.host ?? '';
    return host.isEmpty ? 'Added from a link' : 'Added from $host';
  }

  Widget _heading(String text) => Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 8),
    child: Semantics(header: true, child: Text(text, style: AppText.heading)),
  );

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Credits',
    children: [
      StreamBuilder(
        stream: _sounds,
        builder: (context, snapshot) {
          final sounds = snapshot.data ?? const <Sound>[];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _heading('Sounds'),
              if (sounds.isEmpty)
                Text(
                  'Sounds you add from Freesound or a link are listed here.',
                  style: AppText.body.copyWith(color: context.colors.muted),
                ),
              for (final sound in sounds)
                ListCard(
                  title: sound.name,
                  subtitle: _describe(sound),
                  trailing: _openIcon,
                  onTap: () => openLink(context, sound.sourceUrl ?? ''),
                ),
            ],
          );
        },
      ),
      _heading('Icons'),
      ListCard(
        title: 'Pad icons',
        subtitle: 'Lorc and Delapouite, game-icons.net, CC BY 3.0',
        trailing: _openIcon,
        onTap: () => openLink(context, 'https://game-icons.net'),
      ),
      _heading('Software'),
      ListCard(
        title: 'Open source licenses',
        subtitle: 'Flutter, the packages and the fonts in this app',
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () =>
            showLicensePage(context: context, applicationName: 'SoundBox'),
      ),
    ],
  );
}
