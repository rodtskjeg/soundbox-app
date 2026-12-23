# SoundBox: product and delivery plan

Status: version 1 is built, 2026-12-23.

## Goal

A soundboard for DnD campaigns, board games and other live situations. You find or import sounds,
attach them to an EDM-style pad grid, and play several at once. It is published as a portfolio
project on GitHub.

**Main situation to design for:** a game master in a dim room, phone on the table, attention on the
players. They need the right sound within a second, without reading much.

## Version 1

| # | Feature | Done when |
|---|---|---|
| F1 | Collections | You can create, rename, reorder and delete them, and they survive a restart |
| F2 | Collection covers | A new collection has a default scene; you can switch scene, or use your own photo or a color and icon |
| F3 | Pad grid | Tapping an empty pad attaches a sound; tapping a filled pad plays it |
| F4 | Layered playback | A loop keeps running while one-shots play over it; "Stop all" is always reachable |
| F5 | Pad settings | Name, color, icon, volume, and mode (one-shot or loop) are saved per pad |
| F6 | Import a file | The audio is copied into app storage and plays offline |
| F7 | Add from a link | A direct audio link, or a link to one myinstants sound, is downloaded once |
| F8 | Freesound search | You can search, preview and add; the creator and license are saved with the sound |
| F9 | Credits | A screen lists the creator, source and license of every sound that has them |
| F10 | Accessibility | Pads have labels and 48 dp targets, state is not shown by color alone, and text works at 200% (labels on pads stop at 130%, because a pad can't grow) |

**Not in version 1:** recording, trimming, backup and sharing, cloud sync, app stores, web demo,
a myinstants scraper or in-app myinstants search.

## Decisions

| Topic | Decision | Why |
|---|---|---|
| Name | SoundBox | Matches the repo |
| App ID | `io.github.rodtskjeg.soundbox` | Based on the GitHub account, so it needs no own domain |
| Platforms | Android and iOS | Other platform folders stay until you agree to remove them |
| Audio | `flutter_soloud` + `audio_session` | Pads must overlap and restart instantly. Test the delay on a real phone first |
| Storage | `drift` for data, audio files in app storage | Typed data, migrations, and testable in memory |
| State | `provider` + `ChangeNotifier` | Already used in the app and recommended by Flutter |
| Freesound key | Each user enters their own free key | Freesound requires keys to stay secret, and the repo and APK are public |
| Pad icons | [game-icons.net](https://game-icons.net) set | Made for tabletop games. CC BY 3.0, so the artists must be listed in the credits |
| Code license | MIT | Simple, and common for portfolio projects |

## Data

- **Collection:** id, name, cover (scene, photo path, or color and icon), position
- **Pad:** id, collection id, position, sound id, label, color, icon, volume, mode
- **Sound:** id, name, relative file path, source type, source URL, creator, license

Removing a pad also deletes its sound file once no other pad uses it. There is no screen for unused
sounds, so they would only fill up the phone.

Design: [SoundBox in Figma](https://www.figma.com/design/TMtderpJ3puDDGFnQgWBky)
(page 2 dark, page 3 light, page 4 components).

**Chosen direction (2026-12-23):** the "Game master's table" look with a square 4×4 pad grid. Every
collection starts with a default cover that can be replaced.

- A collection has 16 pads in version 1. Make another collection for more sounds.
- A cover is one of four built-in scenes, the user's own photo, or a color with an icon.
- A playing pad turns gold. A bar shows how far a one-shot has played; loops show a full bar.
- Playing loops get volume sliders under the grid.
- Light glass effect: cards, fields, bars and sheets are slightly see-through with a blurred background
  and a thin bright edge. Pads stay solid with a soft shine, so labels remain readable. In Flutter this
  is `BackdropFilter` plus gradients. Only bars and sheets need real blur; test speed on a cheap phone.
- Fonts: Grenze Gotisch for titles, Alegreya Sans for everything else.

## Screens

1. Collections (start screen)
2. Pad grid (one collection, play mode)
3. Edit mode for the grid (move, remove)
4. Add sound: file, link, Freesound
5. Freesound search with preview
6. Pad settings
7. Create or edit a collection, including its cover
8. Settings, Freesound key and credits
9. Empty, loading and error states
10. Tablet and landscape version of the pad grid

## Stages

| Stage | Result | Ends with |
|---|---|---|
| 1. Three designs | The pad grid in three clearly different styles, in Figma | **You choose one** |
| 2. Full design | All screens and states above, in light and dark | **You approve** |
| 3. Technical plan | Exact files, interfaces and tests for stages 4-7 | **You approve** |
| 4. Must-fix | Blocking bugs from the report fixed, tests and analyzer clean | Green checks |
| 5. Core | Storage, audio engine, CI | Data survives a restart and sounds overlap on a real phone |
| 6. New UI | The approved design built screen by screen, F1-F10 | Widget tests, and a comparison with Figma |
| 7. Publish | README, screenshots, license, APK | **You approve** before anything is pushed or released |

The technical plan comes after the design because the approved screens decide the widgets, pad
fields and tests. No app code changes before stage 4.

## Open questions and risks

| Question or risk | How we handle it |
|---|---|
| May the app keep Freesound sounds offline permanently? Their API terms clearly allow only limited temporary copies | Ask Freesound before building F8. Fallback: open the sound on freesound.org and import the downloaded file |
| myinstants permission is unclear: no terms page was found | Only single links pasted by the user. No bundled clips, no promotion in the README |
| Audio delay on cheap Android phones is unknown | Small test on a real device at the start of stage 5 |
| Flutter version | The installed 3.47.9 is used as it is, because other projects share it |
