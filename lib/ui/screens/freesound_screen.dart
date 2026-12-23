import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/database.dart';
import '../../data/freesound_api.dart';
import '../../data/link_importer.dart';
import '../../data/sound_repository.dart';
import '../../state/player.dart';
import '../../state/settings.dart';
import '../theme.dart';
import '../widgets/controls.dart';
import '../widgets/glass.dart';
import 'freesound_key_screen.dart';

/// Search, listen and add. Returns the chosen sound.
class FreesoundScreen extends StatefulWidget {
  const FreesoundScreen({super.key});

  @override
  State<FreesoundScreen> createState() => _FreesoundScreenState();
}

class _FreesoundScreenState extends State<FreesoundScreen> {
  final _query = TextEditingController();
  final _scroll = ScrollController();
  late final Player _player;
  final Map<int, Future<File>> _files = {};
  final _cancel = CancelToken();

  SoundLength _length = SoundLength.any;
  List<FreesoundResult> _results = [];
  FreesoundProblem? _problem;
  String _searched = '';
  int _page = 0;
  bool _hasMore = false;
  bool _loading = false;
  int? _busyId;
  int? _addingId;

  /// Goes up with every search, so a slow old answer cannot replace a new one.
  int _searchCount = 0;

  @override
  void initState() {
    super.initState();
    _player = context.read();
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 300 && _hasMore && !_loading) _more();
    });
  }

  @override
  void dispose() {
    _cancel.cancel();
    if (_player.previewKey is FreesoundResult) {
      Future.microtask(_player.stopPreview);
    }
    _query.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _search() {
    final query = _query.text.trim();
    if (query.isEmpty) return;
    _player.stopPreview();
    setState(() {
      _searched = query;
      _results = [];
      _page = 0;
      _hasMore = false;
    });
    _more();
  }

  Future<void> _more() async {
    final count = ++_searchCount;
    setState(() {
      _loading = true;
      _problem = null;
    });
    try {
      final page = await context.read<FreesoundApi>().search(
        _searched,
        key: context.read<Settings>().freesoundKey ?? '',
        length: _length,
        page: _page + 1,
      );
      if (!mounted || count != _searchCount) return;
      setState(() {
        _page++;
        _results = [..._results, ...page.results];
        _hasMore = page.hasMore;
        _loading = false;
      });
    } on FreesoundException catch (error) {
      if (!mounted || count != _searchCount) return;
      setState(() {
        _problem = error.problem;
        _hasMore = false;
        _loading = false;
      });
    }
  }

  Future<File> _file(FreesoundResult result) {
    final file = _files[result.id] ??= context.read<LinkImporter>().download(
      result.previewUrl,
      cancel: _cancel,
    );
    // Forget a failed download, so the next tap tries again.
    file.then<void>(
      (_) {},
      onError: (Object _) {
        _files.remove(result.id);
      },
    );
    return file;
  }

  Future<void> _listen(FreesoundResult result) async {
    if (_player.previewKey == result) return _player.stopPreview();
    await _player.stopPreview();
    if (!mounted) return;
    setState(() => _busyId = result.id);
    try {
      final file = await _file(result);
      // The user may have tapped another sound while this one was loading.
      if (!mounted || _busyId != result.id) return;
      final played = await _player.preview(result, file);
      if (played == PlayResult.broken) _tellFailed();
      if (played == PlayResult.unavailable && mounted) {
        showMessage(context, noAudioMessage);
      }
    } on Exception catch (error) {
      _tellFailed(error);
    } finally {
      if (mounted && _busyId == result.id) setState(() => _busyId = null);
    }
  }

  Future<void> _add(FreesoundResult result) async {
    setState(() => _addingId = result.id);
    try {
      final file = await _file(result);
      if (await _player.canPlay(file)) {
        if (!mounted) return;
        finishScreen(
          context,
          NewSound(
            name: result.name,
            file: file,
            source: SoundSource.freesound,
            sourceUrl: result.pageUrl,
            creator: result.creator,
            license: result.license,
          ),
        );
        return;
      }
      _tellFailed();
    } on Exception catch (error) {
      _tellFailed(error);
    }
    if (mounted) setState(() => _addingId = null);
  }

  void _tellFailed([Exception? error]) {
    if (!mounted) return;
    showMessage(
      context,
      error is LinkException && error.problem == LinkProblem.storage
          ? 'The sound can’t be saved. Check that your phone has free space.'
          : 'This sound can’t be loaded. Check your internet connection.',
    );
  }

  Future<void> _changeKey() async {
    final saved = await Navigator.push(
      context,
      MaterialPageRoute<bool>(builder: (_) => const FreesoundKeyScreen()),
    );
    if (saved == true && mounted) _search();
  }

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Search Freesound',
    controller: _scroll,
    children: [
      _searchField(),
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (length, label) in const [
            (SoundLength.any, 'Any length'),
            (SoundLength.short, 'Under 5 s'),
            (SoundLength.long, 'Over 30 s'),
          ])
            _chip(length, label),
        ],
      ),
      const SizedBox(height: 12),
      for (final result in _results) _resultCard(result),
      if (_loading)
        const Padding(
          padding: EdgeInsets.all(24),
          child: Center(
            child: CircularProgressIndicator(semanticsLabel: 'Searching'),
          ),
        )
      else if (_problem case final problem?)
        _problemView(problem)
      else if (_searched.isEmpty)
        _note(
          'What should it sound like?',
          'Search in English for the best results, for example “door creak” '
              'or “tavern crowd”.',
        )
      else if (_results.isEmpty)
        _note(
          'No sounds found',
          'Try a shorter or more general word, or choose “Any length”.',
        ),
    ],
  );

  Widget _searchField() {
    final c = context.colors;
    return Glass(
      radius: BorderRadius.circular(27),
      color: c.field.withValues(alpha: 0.65),
      shadow: false,
      child: TextField(
        controller: _query,
        autofocus: true,
        textInputAction: TextInputAction.search,
        style: AppText.body.copyWith(color: c.text),
        cursorColor: c.control,
        onSubmitted: (_) => _search(),
        decoration: InputDecoration(
          hintText: 'Search sounds',
          hintStyle: AppText.body.copyWith(color: c.muted),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
          prefixIcon: Icon(Icons.search_rounded, color: c.text),
          suffixIcon: IconButton(
            tooltip: 'Clear',
            onPressed: _query.clear,
            icon: Icon(Icons.close_rounded, color: c.text),
          ),
        ),
      ),
    );
  }

  Widget _chip(SoundLength length, String label) {
    final c = context.colors;
    final selected = length == _length;
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Glass(
        radius: BorderRadius.circular(24),
        color: selected ? c.bar : null,
        shadow: false,
        child: InkWell(
          onTap: () {
            if (selected) return;
            setState(() => _length = length);
            if (_searched.isNotEmpty) _search();
          },
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Text(
                label,
                style: AppText.button.copyWith(
                  color: selected ? c.onBar : c.text,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _resultCard(FreesoundResult result) {
    final c = context.colors;
    final playing = context.select<Player, bool>(
      (player) => player.previewKey == result,
    );
    final seconds = result.duration.inMilliseconds / 1000;
    final total = seconds < 1 ? 1 : seconds.round();
    final time = '${total ~/ 60}:${(total % 60).toString().padLeft(2, '0')}';
    final credit = result.needsCredit ? 'credit needed' : 'free to use';
    return ListCard(
      title: result.name,
      subtitle: '$time, $credit (${result.license})',
      leading: Semantics(
        button: true,
        label: playing ? 'Stop ${result.name}' : 'Listen to ${result.name}',
        excludeSemantics: true,
        onTap: () => _listen(result),
        child: InkResponse(
          onTap: () => _listen(result),
          radius: 28,
          child: CircleAvatar(
            radius: 24,
            backgroundColor: playing ? AppColors.accent : c.field,
            child: _busyId == result.id
                ? SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: c.text,
                    ),
                  )
                : Icon(
                    playing ? Icons.stop_rounded : Icons.play_arrow_rounded,
                    color: playing ? AppColors.onAccent : c.text,
                  ),
          ),
        ),
      ),
      trailing: AppButton(
        'Add',
        compact: true,
        busy: _addingId == result.id,
        onPressed: _addingId == null ? () => _add(result) : null,
      ),
    );
  }

  Widget _note(String title, String text, [Widget? button]) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: AppText.heading),
          const SizedBox(height: 4),
          Text(text, style: AppText.body.copyWith(color: context.colors.muted)),
          if (button != null) ...[const SizedBox(height: 16), button],
        ],
      ),
    ),
  );

  Widget _problemView(FreesoundProblem problem) {
    final retry = AppButton(
      'Try again',
      icon: Icons.refresh_rounded,
      onPressed: _more,
    );
    return switch (problem) {
      FreesoundProblem.offline => _note(
        'Can’t reach Freesound',
        'Check your internet connection. The sounds already on your pads '
            'still work.',
        retry,
      ),
      FreesoundProblem.server => _note(
        'Freesound has a problem',
        'It didn’t send a useful answer. Try again in a few minutes.',
        retry,
      ),
      FreesoundProblem.tooManyRequests => _note(
        'Too many searches',
        'Freesound limits how often you can search. Wait a minute, then try '
            'again.',
        retry,
      ),
      FreesoundProblem.badKey => _note(
        'Your key doesn’t work',
        'Freesound doesn’t accept it. Copy the key again from freesound.org.',
        AppButton('Change key', onPressed: _changeKey),
      ),
    };
  }
}
