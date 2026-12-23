import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/database.dart';
import '../../data/link_importer.dart';
import '../../data/sound_repository.dart';
import '../../state/player.dart';
import '../theme.dart';
import '../widgets/controls.dart';
import '../widgets/glass.dart';

/// Downloads one pasted link. Returns the sound once it is ready.
class LinkScreen extends StatefulWidget {
  const LinkScreen({super.key});

  @override
  State<LinkScreen> createState() => _LinkScreenState();
}

class _LinkScreenState extends State<LinkScreen> {
  final _link = TextEditingController();
  final _name = TextEditingController();
  bool _nameTouched = false;
  String? _error;
  double? _progress;
  CancelToken? _download;

  @override
  void dispose() {
    _download?.cancel();
    _link.dispose();
    _name.dispose();
    super.dispose();
  }

  void _onLinkChanged(String text) {
    final uri = LinkImporter.parse(text);
    if (uri != null && !_nameTouched) {
      _name.text = LinkImporter.suggestName(uri);
    }
    if (_error != null) setState(() => _error = null);
  }

  Future<void> _start() async {
    final uri = LinkImporter.parse(_link.text);
    if (uri == null) {
      setState(() => _error = _explain(LinkProblem.invalid));
      return;
    }
    final cancel = CancelToken();
    final player = context.read<Player>();
    FocusScope.of(context).unfocus();
    setState(() {
      _download = cancel;
      _progress = null;
      _error = null;
    });
    LinkProblem? problem;
    try {
      final file = await context.read<LinkImporter>().download(
        uri,
        cancel: cancel,
        onProgress: (value) {
          if (mounted) setState(() => _progress = value);
        },
      );
      if (await player.canPlay(file)) {
        if (!mounted || cancel.isCancelled) return;
        final name = _name.text.trim();
        finishScreen(
          context,
          NewSound(
            name: name.isEmpty ? 'Sound' : name,
            file: file,
            source: SoundSource.link,
            sourceUrl: uri.toString(),
          ),
        );
        return;
      }
      problem = LinkProblem.notAudio;
    } on LinkException catch (error) {
      problem = error.problem;
    } on Exception catch (error) {
      debugPrint('Could not store the download: $error');
      problem = LinkProblem.storage;
    }
    if (!mounted) return;
    setState(() {
      _download = null;
      _error = problem == LinkProblem.cancelled ? null : _explain(problem!);
    });
  }

  static String _explain(LinkProblem problem) => switch (problem) {
    LinkProblem.invalid =>
      'This isn’t a complete link. It should look like '
          'https://example.com/thunder.mp3.',
    LinkProblem.notAudio =>
      'This page isn’t an audio file. Open the sound itself and copy a link '
          'that ends in .mp3, .wav or .ogg.',
    LinkProblem.notFound =>
      'There’s nothing at this link anymore. Check that you copied all of it.',
    LinkProblem.tooLarge =>
      'This sound is larger than 50 MB. Choose a shorter one.',
    LinkProblem.storage =>
      'The sound can’t be saved. Check that your phone has free space.',
    LinkProblem.offline || LinkProblem.cancelled =>
      'The download stopped. Check your internet connection and try again.',
  };

  @override
  Widget build(BuildContext context) {
    final downloading = _download != null;
    final muted = AppText.small.copyWith(color: context.colors.muted);
    return AppPage(
      title: 'Paste a link',
      bottom: downloading
          ? AppButton(
              'Cancel download',
              icon: Icons.close_rounded,
              kind: ButtonKind.plain,
              onPressed: () => _download?.cancel(),
            )
          : AppButton('Add to pad', onPressed: _start),
      children: [
        AppField(
          label: 'Link',
          controller: _link,
          hint: 'https://',
          keyboardType: TextInputType.url,
          enabled: !downloading,
          error: _error,
          onChanged: _onLinkChanged,
        ),
        AppField(
          label: 'Name on the pad',
          controller: _name,
          maxLength: 30,
          capitalize: true,
          onChanged: (_) => _nameTouched = true,
        ),
        const SizedBox(height: 16),
        if (downloading)
          Glass(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text('Downloading', style: AppText.bodyStrong),
                      ),
                      if (_progress case final value?)
                        Text(
                          '${(value * 100).round()}%',
                          style: AppText.bodyStrong,
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: _progress,
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(3),
                    color: context.colors.control,
                    backgroundColor: context.colors.field,
                    semanticsLabel: 'Downloading',
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'After this, the sound also works offline.',
                    style: muted,
                  ),
                ],
              ),
            ),
          )
        else
          Text('Only add sounds you’re allowed to use.', style: muted),
      ],
    );
  }
}
