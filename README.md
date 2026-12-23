# SoundBox

A soundboard for tabletop games. Put your sounds on a 4×4 grid of pads, let the
rain loop, and hit the dragon roar on top of it.

<p>
  <img src="docs/screenshots/01-collections.png" width="190" alt="List of collections, each with its own cover">
  <img src="docs/screenshots/05-pads-playing.png" width="190" alt="Pads of one collection with three sounds playing">
  <img src="docs/screenshots/07-editing.png" width="190" alt="Pads in edit mode">
  <img src="docs/screenshots/12-freesound.png" width="190" alt="Freesound search results">
  <img src="docs/screenshots/light-05-pads-playing.png" width="190" alt="The same pads in the light theme">
</p>

## What it does

- **Collections** for each place or scene, with a drawn scene, your own photo, or
  a color and icon as the cover.
- **Pads that play together.** Loops keep running while effects play over them.
  Each long sound gets its own volume slider, and one button stops everything.
- **Three ways to add sounds:** a file from your phone, a direct audio link, or a
  search on [Freesound](https://freesound.org).
- **Credits built in.** The creator, license and source of every Freesound sound
  are saved and listed in the app.
- **Works offline** once a sound is on a pad. No account, no ads, no tracking.
- Light and dark theme, tablet layout, screen reader labels and large text.

## Run it

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.47 or newer.
The app is built for Android and iOS.

```sh
flutter pub get
flutter run
```

To search Freesound, the app asks for your own free API key and shows how to get
one. The key is kept in the phone's secure storage and only sent to Freesound.

## How it is built

| Folder | What is in it |
|---|---|
| `lib/data` | Database, stored files, downloads, Freesound client |
| `lib/audio` | A small audio interface and its [SoLoud](https://pub.dev/packages/flutter_soloud) implementation |
| `lib/state` | What is playing, and the settings |
| `lib/ui` | Theme, widgets and screens |

Some decisions, and why:

- **SoLoud instead of a media player package**, because pads need many voices at
  once and must react the moment a finger lands.
- **An audio interface**, so the tests can check mixing, loops and "Stop all"
  without a sound card.
- **Files are copied into the app and stored with relative paths**, because the
  original can disappear and iOS changes the app's folder path on updates.

## Tests

```sh
flutter test                               # logic and screens
flutter test integration_test -d <device>  # the real app with real audio
```

The second command deletes all collections on that device first, so use a
simulator. After changing `lib/data/database.dart`, run
`dart run build_runner build`.

## License

[MIT](LICENSE). Icons and fonts have their own licenses, see
[CREDITS.md](CREDITS.md). Only add sounds you are allowed to use.
