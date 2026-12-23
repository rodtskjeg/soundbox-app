import 'dart:async';
import 'dart:io';

import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_soloud/flutter_soloud.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'app.dart';
import 'audio/soloud_audio_engine.dart';
import 'data/database.dart';
import 'data/freesound_api.dart';
import 'data/link_importer.dart';
import 'data/media_store.dart';
import 'data/pickers.dart';
import 'data/sound_repository.dart';
import 'state/settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(await createApp());
}

/// Builds the app with its real storage, audio and network.
Future<SoundBoxApp> createApp({http.Client? client}) async {
  LicenseRegistry.addLicense(_fontLicenses);

  final support = await getApplicationSupportDirectory();
  final downloads = Directory(
    p.join((await getTemporaryDirectory()).path, 'downloads'),
  );
  // Leftovers from the last run; everything in use was copied elsewhere.
  if (await downloads.exists()) await downloads.delete(recursive: true);
  Future<Directory> temp() => downloads.create(recursive: true);

  final database = AppDatabase(
    driftDatabase(
      name: 'soundbox',
      native: DriftNativeOptions(databaseDirectory: () async => support),
    ),
  );
  final web = client ?? http.Client();
  return SoundBoxApp(
    repository: SoundRepository(
      database,
      MediaStore(Directory(p.join(support.path, 'media'))),
    ),
    engine: SoLoudAudioEngine(SoLoud.instance),
    settings: await Settings.load(
      await SharedPreferences.getInstance(),
      SecureKeyStore(),
    ),
    links: LinkImporter(web, temp),
    freesound: FreesoundApi(web),
    pickers: Pickers(temp),
    keepScreenOn: (on) => unawaited(
      WakelockPlus.toggle(enable: on).catchError(
        (Object error) => debugPrint('Could not keep the screen on: $error'),
      ),
    ),
  );
}

Stream<LicenseEntry> _fontLicenses() async* {
  for (final (font, file) in const [
    ('Alegreya Sans', 'AlegreyaSans-OFL.txt'),
    ('Grenze Gotisch', 'GrenzeGotisch-OFL.txt'),
  ]) {
    yield LicenseEntryWithLineBreaks([
      font,
    ], await rootBundle.loadString('assets/fonts/$file'));
  }
}
