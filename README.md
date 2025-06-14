# Sound Collection Manager - Flutter App

A beautiful iOS-style Flutter app for managing sound collections with Cupertino design.

## 🎵 Features

### Core Functionality

- ✅ **Create Collections**: Organize your sounds into custom collections
- ✅ **Add Sounds**: Support for both remote URLs and local MP3 files
- ✅ **Play Individual Sounds**: Tap to play/pause any sound
- ✅ **Play All**: Play entire collections sequentially
- ✅ **Instant Sounds**: Quick access to your top 3 favorite sounds
- ✅ **Delete Sounds**: Remove sounds from collections or instant sounds

### Sound Sources

- 🌐 **Remote URLs**: Add sounds directly from web URLs (like myinstants.com)
- 📱 **Local Files**: Pick MP3 files from your device storage
- 🎧 **Streaming**: Remote sounds are streamed, local files are played directly

### User Interface

- 🍎 **iOS Design**: Native Cupertino styling throughout
- 🎨 **Beautiful Cards**: Modern card-based layout with shadows
- ⚡ **Smooth Animations**: Fluid navigation and interactions
- 📱 **Responsive**: Works great on all screen sizes

## 🏗️ Technical Architecture

### State Management

- **Provider Pattern**: Clean and efficient state management
- **Real-time Updates**: UI automatically updates when data changes
- **Audio State**: Tracks currently playing sounds and playback status

### File Structure

```
lib/
├── controllers/
│   └── app_state.dart          # Main state management
├── models/
│   └── sound_model.dart        # Data models for Sound and Collection
├── screens/
│   ├── home_screen.dart        # Main screen with collections and instant sounds
│   └── collection_screen.dart  # Individual collection management
├── services/
│   └── file_service.dart       # File picking and URL validation
├── widgets/
│   ├── collection_card.dart    # Collection display widget
│   ├── instant_sound_card.dart # Instant sound display widget
│   └── sound_tile.dart         # Individual sound item widget
└── main.dart                   # App entry point
```

### Dependencies

- **flutter**: SDK
- **cupertino_icons**: iOS-style icons
- **audioplayers**: Audio playback support
- **file_picker**: Local file selection
- **path_provider**: Path management
- **provider**: State management

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (>= 3.7.2)
- Android Studio / VS Code
- Android device or iOS device for testing

### Installation

1. Clone the repository
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Run the app:
   ```bash
   flutter run
   ```

## 📱 How to Use

### Creating Collections

1. Tap the "+" button in the navigation bar
2. Enter a collection name
3. Tap "Add" to create

### Adding Sounds

1. **To a Collection**: Open a collection and tap "+" or "Add Sound"
2. **As Instant Sound**: From home screen, scroll to "Instant Sounds" and tap "Add Sound"

Choose from:

- **From URL**: Enter a name and direct URL to an audio file
- **From File**: Select an MP3 file from your device

### Playing Sounds

- **Individual**: Tap the play button on any sound
- **Collection**: Use the "Play All" button on collection cards
- **Pause**: Tap the pause button while playing

### Managing Sounds

- **Delete**: Tap the delete (trash) icon on any sound
- **View Details**: See if a sound is "Remote URL" or "Local File"

## 🎯 Features in Detail

### Instant Sounds Section

- Displays your top 3 most recently added individual sounds
- Quick access without navigating to collections
- Perfect for frequently used sound effects

### Collection Cards

- Beautiful card design with sound count
- "Add Sound" and "Play All" buttons for quick actions
- Tap anywhere on the card to open the collection

### Audio Playback

- Streams remote audio without downloading
- Plays local files directly from device storage
- Visual feedback for currently playing sounds
- Automatic progression through collection playlists

## 🔧 Customization

The app uses Cupertino design principles and can be easily customized:

- **Colors**: Modify the theme in `main.dart`
- **Layouts**: Update individual widget files
- **Audio Behavior**: Modify playback logic in `app_state.dart`

## 🐛 Known Issues

- Minor TextStyle interpolation warnings in debug mode (cosmetic only)
- Some Android devices may show buffer acquisition warnings (doesn't affect functionality)

## 🚀 Future Enhancements

- [ ] Persistent storage (save collections between app restarts)
- [ ] Categories and tags for sounds
- [ ] Export/import collections
- [ ] Dark mode support
- [ ] Search functionality
- [ ] Cloud sync capabilities

## 📄 License

This project is created for educational purposes. Feel free to modify and use as needed.

---

**Developed with ❤️ using Flutter and Cupertino Design**
