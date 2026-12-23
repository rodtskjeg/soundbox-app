import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'audio/audio_engine.dart';
import 'data/freesound_api.dart';
import 'data/link_importer.dart';
import 'data/pickers.dart';
import 'data/sound_repository.dart';
import 'state/player.dart';
import 'state/settings.dart';
import 'ui/screens/collections_screen.dart';
import 'ui/theme.dart';

/// Everything the screens need. Tests pass in fakes here.
class SoundBoxApp extends StatelessWidget {
  const SoundBoxApp({
    super.key,
    required this.repository,
    required this.engine,
    required this.settings,
    required this.links,
    required this.freesound,
    required this.pickers,
    this.keepScreenOn,
  });

  final SoundRepository repository;
  final AudioEngine engine;
  final Settings settings;
  final LinkImporter links;
  final FreesoundApi freesound;
  final Pickers pickers;

  /// Called with true while sounds play. A phone that locks itself in the
  /// middle of a scene would stop the rain.
  final void Function(bool)? keepScreenOn;

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      Provider.value(value: repository),
      Provider.value(value: links),
      Provider.value(value: freesound),
      Provider.value(value: pickers),
      ChangeNotifierProvider.value(value: settings),
      ChangeNotifierProvider(
        create: (_) {
          final player = Player(engine, repository.media);
          var on = false;
          player.addListener(() {
            if (player.playing.isNotEmpty == on) return;
            on = !on;
            keepScreenOn?.call(on);
          });
          return player;
        },
      ),
    ],
    child: Selector<Settings, ThemeMode>(
      selector: (_, settings) => settings.themeMode,
      builder: (context, mode, _) => MaterialApp(
        title: 'SoundBox',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        themeMode: mode,
        home: const CollectionsScreen(),
      ),
    ),
  );
}
