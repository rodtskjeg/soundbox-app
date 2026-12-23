import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;

/// Opens the phone's own file and photo pickers.
class Pickers {
  Pickers(this._tempFolder);

  final Future<Directory> Function() _tempFolder;

  /// Returns null if the user closed the picker.
  Future<File?> audio() async {
    // Android knows some of these extensions under another type than the files
    // themselves have, and would grey out every m4a file. On iOS, asking for
    // audio would open the music library instead of the files.
    final picked = Platform.isAndroid
        ? await FilePicker.pickFile(type: FileType.audio)
        : await FilePicker.pickFile(
            type: FileType.custom,
            allowedExtensions: const [
              'mp3',
              'wav',
              'ogg',
              'opus',
              'flac',
              'm4a',
              'aac',
            ],
          );
    if (picked == null) return null;
    final path = picked.path;
    if (path != null) return File(path);
    // Android can hand over a file from a cloud drive that has no path.
    final folder = await (await _tempFolder()).createTemp('picked');
    final file = File(p.join(folder.path, p.basename(picked.name)));
    return file.writeAsBytes(await picked.readAsBytes());
  }

  Future<File?> photo() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 2400,
      maxHeight: 2400,
      requestFullMetadata: false,
    );
    return picked == null ? null : File(picked.path);
  }
}
