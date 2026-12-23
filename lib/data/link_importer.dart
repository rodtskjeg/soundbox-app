import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

enum LinkProblem {
  invalid,
  notAudio,
  notFound,
  tooLarge,
  offline,
  storage,
  cancelled,
}

class LinkException implements Exception {
  const LinkException(this.problem);

  final LinkProblem problem;

  @override
  String toString() => 'LinkException($problem)';
}

/// Lets the user stop a running download.
class CancelToken {
  final Completer<void> _completer = Completer<void>();

  bool get isCancelled => _completer.isCompleted;

  Future<void> get whenCancelled => _completer.future;

  void cancel() {
    if (!isCancelled) _completer.complete();
  }
}

/// Downloads one sound from a link the user pasted.
class LinkImporter {
  LinkImporter(this._client, this._tempFolder, {this.maxBytes = 50 << 20});

  final http.Client _client;
  final Future<Directory> Function() _tempFolder;
  final int maxBytes;

  static const _timeout = Duration(seconds: 20);

  static const _extensions = {
    '.mp3',
    '.wav',
    '.ogg',
    '.oga',
    '.opus',
    '.flac',
    '.m4a',
    '.aac',
  };

  static const _extensionByType = {
    'audio/mpeg': '.mp3',
    'audio/mp3': '.mp3',
    'audio/wav': '.wav',
    'audio/x-wav': '.wav',
    'audio/wave': '.wav',
    'audio/vnd.wave': '.wav',
    'audio/ogg': '.ogg',
    'application/ogg': '.ogg',
    'audio/opus': '.opus',
    'audio/flac': '.flac',
    'audio/x-flac': '.flac',
    'audio/mp4': '.m4a',
    'audio/x-m4a': '.m4a',
    'audio/aac': '.aac',
  };

  /// Turns what the user typed into a link, or null if it is not one.
  static Uri? parse(String input) {
    final text = input.trim();
    if (text.isEmpty || text.contains(RegExp(r'\s'))) return null;
    final uri = Uri.tryParse(text.contains('://') ? text : 'https://$text');
    if (uri == null || !uri.host.contains('.')) return null;
    if (uri.scheme != 'http' && uri.scheme != 'https') return null;
    return uri;
  }

  /// A readable name taken from the end of the link.
  static String suggestName(Uri uri) {
    final parts = uri.pathSegments.where((s) => s.isNotEmpty);
    if (parts.isEmpty) return '';
    final words = p
        .basenameWithoutExtension(parts.last)
        .replaceAll(RegExp(r'[-_+\s]+'), ' ')
        .trim();
    if (words.isEmpty) return '';
    return words[0].toUpperCase() + words.substring(1);
  }

  Future<File> download(
    Uri uri, {
    void Function(double? progress)? onProgress,
    CancelToken? cancel,
  }) async {
    final token = cancel ?? CancelToken();
    // Without this, "Cancel" would wait until a slow server answers.
    Future<T> orCancelled<T>(Future<T> work) => Future.any([
      work,
      token.whenCancelled.then<T>(
        (_) => throw const LinkException(LinkProblem.cancelled),
      ),
    ]);
    try {
      final target = await orCancelled(_resolve(uri));
      final response = await orCancelled(
        _client.send(http.Request('GET', target)).timeout(_timeout),
      );
      return await _save(target, response, onProgress, token);
    } on FileSystemException {
      throw const LinkException(LinkProblem.storage);
    } on SocketException {
      throw const LinkException(LinkProblem.offline);
    } on http.ClientException {
      throw const LinkException(LinkProblem.offline);
    } on TimeoutException {
      throw const LinkException(LinkProblem.offline);
    } on HandshakeException {
      throw const LinkException(LinkProblem.offline);
    }
  }

  /// A myinstants page is a web page, not a sound. This looks up the sound on
  /// the one page the user pasted; it never searches or lists the site.
  Future<Uri> _resolve(Uri uri) async {
    final isMyInstants =
        uri.host == 'myinstants.com' || uri.host.endsWith('.myinstants.com');
    if (!isMyInstants || !uri.path.contains('/instant/')) return uri;
    final page = await _client.get(uri).timeout(_timeout);
    if (page.statusCode == 404) {
      throw const LinkException(LinkProblem.notFound);
    }
    final match = RegExp(
      r'''/media/sounds/[^"'\s<>]+?\.(?:mp3|wav|ogg)''',
      caseSensitive: false,
    ).firstMatch(page.body);
    if (page.statusCode != 200 || match == null) {
      throw const LinkException(LinkProblem.notAudio);
    }
    return uri.resolve(match.group(0)!);
  }

  Future<File> _save(
    Uri uri,
    http.StreamedResponse response,
    void Function(double?)? onProgress,
    CancelToken cancel,
  ) async {
    if (response.statusCode == 404 || response.statusCode == 410) {
      throw const LinkException(LinkProblem.notFound);
    }
    final extension = _audioExtension(uri, response.headers['content-type']);
    if (response.statusCode != 200 || extension == null) {
      throw const LinkException(LinkProblem.notAudio);
    }
    final total = response.contentLength;
    if (total != null && total > maxBytes) {
      throw const LinkException(LinkProblem.tooLarge);
    }

    final folder = await (await _tempFolder()).createTemp('sound');
    final file = File(p.join(folder.path, 'sound$extension'));
    final sink = file.openWrite();
    final done = Completer<void>();
    var received = 0;
    late final StreamSubscription<List<int>> subscription;
    void fail(Object error) {
      if (!done.isCompleted) done.completeError(error);
    }

    subscription = response.stream
        .timeout(_timeout)
        .listen(
          (chunk) {
            received += chunk.length;
            if (received > maxBytes) {
              fail(const LinkException(LinkProblem.tooLarge));
              return;
            }
            sink.add(chunk);
            onProgress?.call(
              total == null || total == 0
                  ? null
                  : (received / total).clamp(0.0, 1.0),
            );
          },
          onError: fail,
          onDone: () {
            if (!done.isCompleted) done.complete();
          },
          cancelOnError: true,
        );
    unawaited(
      cancel.whenCancelled.then(
        (_) => fail(const LinkException(LinkProblem.cancelled)),
      ),
    );
    try {
      await done.future;
      await sink.close();
      if (received == 0) throw const LinkException(LinkProblem.notAudio);
      return file;
    } catch (_) {
      await subscription.cancel();
      await sink.close();
      await folder.delete(recursive: true);
      rethrow;
    }
  }

  static String? _audioExtension(Uri uri, String? contentType) {
    final type = contentType?.split(';').first.trim().toLowerCase() ?? '';
    final fromLink = p.extension(uri.path).toLowerCase();
    final known = _extensions.contains(fromLink) ? fromLink : null;
    if (type.startsWith('audio/') || type == 'application/ogg') {
      return known ?? _extensionByType[type];
    }
    // Some servers do not say what a file is; then the link has to.
    const vague = {'', 'application/octet-stream', 'binary/octet-stream'};
    return vague.contains(type) ? known : null;
  }
}
