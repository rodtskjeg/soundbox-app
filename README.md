<img src="docs/cover.png" alt="SoundBox, a soundboard app for tabletop games, in front of a castle at night">

# SoundBox

**Soundboard for DnD and other tabletop games. Loop the rain, hit the dragon roar.**

SoundBox is made for the person running the game. Your party walks into
the keep, and you start the rain and the dungeon drip. When they open the wrong
door, you hit the dragon roar on top of both.

You build a board for each place in your campaign, put up to 16 sounds on it,
and play them from your phone or tablet.

<p>
  <img src="docs/screenshots/01-collections.png" width="24%" alt="List of collections, each with its own cover">
  <img src="docs/screenshots/05-pads-playing.png" width="24%" alt="Pads of one collection with three sounds playing">
  <img src="docs/screenshots/07-editing.png" width="24%" alt="Pads in edit mode">
  <img src="docs/screenshots/12-freesound.png" width="24%" alt="Freesound search results">
</p>

## At the table

- **Layer your sounds.** Loop the rain, add the tavern crowd, then drop a sword
  hit over both. Each loop and long sound has its own volume slider.
- **Find the right pad fast.** Give each pad a name, a color and one of 70 icons.
- **Go quiet at once.** "Stop all" ends each sound with one tap.
- **Play offline.** SoundBox keeps your sounds on the phone, so you can run a
  session in a cellar with no signal.
- **Keep your focus.** You need no account, and you see no ads.
- **Match the room.** Choose a dark or light theme. On a tablet the pads grow with
  the screen.

## Ideas for your game

| You are playing | Try a board with |
|---|---|
| Dungeons & Dragons, Pathfinder | A tavern, a forest at night, the final boss |
| Call of Cthulhu, horror one-shots | A creaking door, a heartbeat, a scream |
| Board games | A round timer, a fanfare for the winner |
| Improv, quiz nights, parties | Drum rolls, buzzers, the group's running jokes |

## Add your sounds

The app comes without sounds, so you choose what your world sounds like:

1. **Pick a file** from your phone.
2. **Paste a link** to an audio file or to a single myinstants sound.
3. **Search [Freesound](https://freesound.org)** inside the app. You need a free
   API key, and the app shows you how to get one. SoundBox saves the creator and
   license of each sound and lists them under Credits.

Then choose a cover for the board: a drawn scene, your own photo, or a color
with an icon.

## Install it

SoundBox runs on Android and iOS. There is no store version or download yet, so
you build it yourself with [Flutter](https://docs.flutter.dev/get-started/install)
3.47 or newer. Connect your phone and run:

```sh
git clone https://github.com/rodtskjeg/soundbox-app.git
cd soundbox-app
flutter pub get
flutter run --release
```

For an iPhone you also need a Mac with Xcode and your own signing team.

## For developers

| Folder | Contents |
|---|---|
| `lib/data` | Database, stored files, downloads, Freesound client |
| `lib/audio` | A small audio interface and its [SoLoud](https://pub.dev/packages/flutter_soloud) implementation |
| `lib/state` | Playback state and settings |
| `lib/ui` | Theme, widgets and screens |

Three decisions shaped the code:

- **SoLoud plays the audio.** Pads need many voices at once and have to react
  when a finger lands. SoLoud is a game audio engine built for that.
- **The app talks to an audio interface.** Tests can check mixing, loops and
  "Stop all" on a machine without a sound card.
- **The app copies each file and stores a relative path.** You can delete the
  original, and iOS can move the app's folder during an update.

Run the tests:

```sh
flutter test                               # logic and screens
flutter test integration_test -d <device>  # the real app with real audio
```

The second command deletes all collections on that device, so use a simulator.
After you change `lib/data/database.dart`, run `dart run build_runner build`.

## License

[MIT](LICENSE) covers the code. The icons and fonts have their own licenses,
listed in [CREDITS.md](CREDITS.md). Add only sounds you are allowed to use.

SoundBox is an independent project. It has no connection to the publishers of
the games named here.
