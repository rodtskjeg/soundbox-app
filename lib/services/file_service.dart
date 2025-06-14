import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import '../models/sound_model.dart';

class FileService {
  static Future<Sound?> pickAudioFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.audio,
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        PlatformFile file = result.files.first;
        String fileName = file.name;

        // Remove file extension for cleaner display name
        if (fileName.contains('.')) {
          fileName = fileName.substring(0, fileName.lastIndexOf('.'));
        }

        return Sound.fromFile(fileName, file.path!);
      }
    } catch (e) {
      debugPrint('Error picking audio file: $e');
    }
    return null;
  }

  static Sound? createSoundFromUrl(String name, String url) {
    if (name.trim().isEmpty || url.trim().isEmpty) {
      return null;
    }

    // Basic URL validation - accept any valid HTTP/HTTPS URL
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      return null;
    }

    // Clean the URL - remove extra spaces and ensure it's properly formatted
    String cleanUrl = url.trim();

    // Special handling for myinstants.com URLs
    if (cleanUrl.contains('myinstants.com')) {
      cleanUrl = _handleMyInstantsUrl(cleanUrl);
    }

    debugPrint('Creating sound from URL: $cleanUrl');
    return Sound.fromUrl(name.trim(), cleanUrl);
  } // Helper method to handle myinstants.com URLs

  static String _handleMyInstantsUrl(String url) {
    // For myinstants.com, we need to extract the actual audio file URL
    // This is a simplified approach - in a real app you might want to
    // scrape the page or use their API if available

    debugPrint('Handling myinstants URL: $url');

    // If it's already a direct media URL, return as-is
    if (url.contains('/media/')) {
      return url;
    }

    // For page URLs, try to construct the media URL
    // Example: https://www.myinstants.com/instant/button-name/
    // Should become: https://www.myinstants.com/media/sounds/button-name.mp3

    // Extract button name from URL - improved regex to handle query parameters
    RegExp exp = RegExp(r'/instant/([^/?]+)');
    Match? match = exp.firstMatch(url);

    if (match != null) {
      String buttonName = match.group(1)!;
      // Construct potential media URL
      String mediaUrl =
          'https://www.myinstants.com/media/sounds/$buttonName.mp3';
      debugPrint('Converted to media URL: $mediaUrl');
      return mediaUrl;
    }

    // If we can't convert it, return the original URL
    return url;
  }

  // Method to get sample working audio URLs for testing
  static List<Map<String, String>> getSampleUrls() {
    return [
      {
        'name': 'Sample Beep',
        'url': 'https://www.soundjay.com/misc/sounds/beep-07a.mp3',
      },
      {
        'name': 'Sample Ding',
        'url': 'https://www.soundjay.com/misc/sounds/beep-09.mp3',
      },
      {
        'name': 'Sample Alert',
        'url': 'https://www.soundjay.com/misc/sounds/bell-ringing-05.mp3',
      },
      {
        'name': 'Sample Horn',
        'url': 'https://www2.cs.uic.edu/~i101/SoundFiles/CantinaBand3.wav',
      },
      {
        'name': 'Sample Tada',
        'url': 'https://www2.cs.uic.edu/~i101/SoundFiles/taunt.wav',
      },
    ];
  }
}
