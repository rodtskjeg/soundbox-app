import 'dart:io';
import 'dart:math';

import 'package:path/path.dart' as p;

/// Keeps the app's own copies of audio files and cover photos.
///
/// Callers only ever see paths relative to [root].
class MediaStore {
  MediaStore(this.root);

  final Directory root;
  final Random _random = Random.secure();

  File resolve(String relativePath) => File(p.join(root.path, relativePath));

  Future<String> importSound(File source) => _import(source, 'sounds');

  Future<String> importCover(File source) => _import(source, 'covers');

  Future<String> _import(File source, String folder) async {
    final extension = p.extension(source.path).toLowerCase();
    final name = List.generate(
      16,
      (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    final relative = p.posix.join(folder, '$name$extension');
    final target = resolve(relative);
    await target.parent.create(recursive: true);
    await source.copy(target.path);
    return relative;
  }

  Future<void> delete(String relativePath) async {
    final file = resolve(relativePath);
    if (await file.exists()) await file.delete();
  }
}
