import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../data/database.dart';
import '../../data/sound_repository.dart';
import '../../state/player.dart';
import '../../state/settings.dart';
import '../add_sound.dart';
import '../pad_icons.dart';
import '../theme.dart';
import '../widgets/controls.dart';
import '../widgets/cover.dart';
import '../widgets/glass.dart';
import '../widgets/now_playing.dart';
import '../widgets/pad_tile.dart';
import 'cover_screen.dart';
import 'pad_screen.dart';

/// One collection: its cover, the pads and the mixer.
class CollectionScreen extends StatefulWidget {
  const CollectionScreen(this.id, {super.key});

  final int id;

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  late final SoundRepository _repository = context.read();
  late final Player _player;
  late final List<StreamSubscription<Object?>> _subscriptions;

  SoundCollection? _collection;
  Map<int, PadWithSound>? _pads;
  bool _editing = false;

  @override
  void initState() {
    super.initState();
    _player = context.read();
    _subscriptions = [
      _repository.watchCollection(widget.id).listen((collection) {
        if (collection != null) setState(() => _collection = collection);
      }),
      _repository.watchPads(widget.id).listen((pads) {
        setState(() => _pads = {for (final item in pads) item.pad.slot: item});
        _player.showCollection(widget.id, pads);
      }),
    ];
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }

  Future<void> _hit(PadWithSound item) async {
    if (context.read<Settings>().vibrate) {
      unawaited(HapticFeedback.mediumImpact());
    }
    final result = await _player.tap(item);
    if (!mounted) return;
    if (result == PlayResult.broken) await _repair(item);
    if (result == PlayResult.unavailable && mounted) {
      showMessage(context, noAudioMessage);
    }
  }

  /// Saves a sound and tells the user if that did not work.
  Future<void> _store(Future<void> Function() save) async {
    try {
      await save();
    } on Exception catch (error) {
      debugPrint('Could not save the sound: $error');
      if (mounted) {
        showMessage(
          context,
          'The sound can’t be saved. Check that your phone has free space.',
        );
      }
    }
  }

  Future<void> _add(int slot) async {
    final sound = await chooseSound(context);
    if (sound == null) return;
    await _store(
      () => _repository.addPad(
        collectionId: widget.id,
        slot: slot,
        sound: sound,
        icon: suggestPadIcon(sound.name),
        color: const [
          PadColor.blue,
          PadColor.green,
          PadColor.red,
          PadColor.purple,
        ][slot ~/ 4],
      ),
    );
  }

  Future<void> _repair(PadWithSound item) async {
    final chooseFile = await showAppSheet<bool>(
      context,
      title: '${item.pad.label} can’t play',
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Its audio file is no longer on this phone. Choose the file again '
            'to keep the pad’s settings.',
            style: AppText.body.copyWith(color: context.colors.muted),
          ),
          const SizedBox(height: 14),
          AppButton(
            'Choose file',
            icon: Icons.insert_drive_file_outlined,
            onPressed: () => Navigator.pop(context, true),
          ),
          const SizedBox(height: 12),
          AppButton(
            'Remove from pad',
            icon: Icons.delete_outline_rounded,
            kind: ButtonKind.plain,
            onPressed: () => Navigator.pop(context, false),
          ),
        ],
      ),
    );
    if (chooseFile == null || !mounted) return;
    if (!chooseFile) {
      await _repository.removePad(item.pad.id);
      return;
    }
    final sound = await chooseSoundFile(context);
    if (sound != null) {
      await _store(() => _repository.replaceSound(item.pad.id, sound));
    }
  }

  Future<void> _remove(PadWithSound item) async {
    final sure = await confirmDelete(
      context,
      title: 'Remove “${item.pad.label}”?',
      message: 'This removes the sound and its settings from this collection.',
      action: 'Remove sound',
    );
    if (sure) await _repository.removePad(item.pad.id);
  }

  Future<void> _deleteCollection() async {
    final collection = _collection!;
    final count = _pads!.length;
    final sure = await confirmDelete(
      context,
      title: 'Delete “${collection.name}”?',
      message: switch (count) {
        0 => 'You can’t undo this.',
        1 => 'This removes its pad and its settings. You can’t undo this.',
        _ =>
          'This removes its $count pads and their settings. '
              'You can’t undo this.',
      },
      action: 'Delete collection',
    );
    if (!sure || !mounted) return;
    Navigator.pop(context);
    // Let go of the files before they are deleted.
    await _player.showCollection(widget.id, const []);
    await _repository.deleteCollection(collection);
  }

  void _openPad(PadWithSound item) => Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => PadScreen(item)),
  );

  @override
  Widget build(BuildContext context) {
    final collection = _collection;
    final pads = _pads;
    if (collection == null || pads == null) {
      return const Scaffold(body: AppBackground(child: SizedBox.expand()));
    }
    final insets = MediaQuery.paddingOf(context);
    return Scaffold(
      body: AppBackground(
        darkTop: true,
        child: LayoutBuilder(
          builder: (context, box) {
            if (box.maxWidth > box.maxHeight) {
              return _landscape(collection, pads, box, insets);
            }
            return _portrait(collection, pads, box, insets);
          },
        ),
      ),
    );
  }

  Widget _portrait(
    SoundCollection collection,
    Map<int, PadWithSound> pads,
    BoxConstraints box,
    EdgeInsets insets,
  ) {
    final coverHeight = insets.top + (box.maxHeight < 700 ? 112 : 141);
    // Leaves room for the bar and one slider below the pads. Both need more
    // of it when the user has chosen large text.
    final reserved = 70 + MediaQuery.textScalerOf(context).scale(80);
    final grid = min(
      box.maxWidth - 2 * pagePadding,
      box.maxHeight - coverHeight - insets.bottom - reserved,
    );
    return Column(
      children: [
        SizedBox(height: coverHeight, child: _cover(collection)),
        const SizedBox(height: 16),
        SizedBox.square(dimension: grid, child: _grid(pads)),
        Expanded(child: _below(pads)),
        const NowPlayingBar(),
        SizedBox(height: insets.bottom),
      ],
    );
  }

  Widget _landscape(
    SoundCollection collection,
    Map<int, PadWithSound> pads,
    BoxConstraints box,
    EdgeInsets insets,
  ) {
    final available = box.maxHeight - insets.vertical - 2 * pagePadding;
    final width = box.maxWidth - insets.right;
    final left = min(
      390 + insets.left,
      width - available - 2 * pagePadding,
    ).clamp(min(300 + insets.left, width / 2), width / 2).toDouble();
    final grid = min(available, width - left - 2 * pagePadding);
    return Row(
      children: [
        SizedBox(
          width: left,
          child: Column(
            children: [
              SizedBox(
                height: insets.top + (box.maxHeight < 600 ? 116 : 165),
                child: _cover(collection),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(left: insets.left),
                  child: _below(pads),
                ),
              ),
              Padding(
                padding: EdgeInsets.only(
                  left: insets.left,
                  bottom: insets.bottom,
                ),
                child: const NowPlayingBar(),
              ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              top: insets.top,
              right: insets.right,
              bottom: insets.bottom,
            ),
            child: Center(
              child: SizedBox.square(dimension: grid, child: _grid(pads)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _cover(SoundCollection collection) => ClipPath(
    clipper: const WaveClipper(),
    child: Stack(
      fit: StackFit.expand,
      children: [
        CoverImage.of(context, collection),
        const CoverFade(),
        SafeArea(
          bottom: false,
          right: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _CoverButton(
                      icon: Icons.arrow_back_ios_new_rounded,
                      label: 'Back',
                      onTap: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: _editing
                            ? _CoverButton(
                                icon: Icons.image_outlined,
                                label: 'Name and cover',
                                // Large text would be cut to "Name a…".
                                showLabel:
                                    MediaQuery.textScalerOf(context).scale(1) <
                                    1.5,
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute<int>(
                                    builder: (_) =>
                                        CoverScreen(collection: collection),
                                  ),
                                ),
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _CoverButton(
                      icon: _editing ? null : Icons.edit_outlined,
                      label: _editing ? 'Done' : 'Edit',
                      showLabel: _editing,
                      onTap: () => setState(() => _editing = !_editing),
                    ),
                  ],
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child: Semantics(
                      header: true,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          collection.name,
                          maxLines: 1,
                          style: AppText.title.copyWith(
                            color: AppColors.onColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _grid(Map<int, PadWithSound> pads) => GridView.count(
    crossAxisCount: 4,
    mainAxisSpacing: 8,
    crossAxisSpacing: 8,
    padding: EdgeInsets.zero,
    clipBehavior: Clip.none,
    // A grid that scrolls would have to wait whether a touch becomes a drag.
    physics: const NeverScrollableScrollPhysics(),
    children: [
      for (var slot = 0; slot < padsPerCollection; slot++)
        if (_editing)
          _editable(slot, pads[slot])
        else if (pads[slot] case final item?)
          _playable(item)
        else
          _empty(slot),
    ],
  );

  Widget _empty(int slot) => Semantics(
    button: true,
    label: 'Empty pad ${slot + 1}, add a sound',
    excludeSemantics: true,
    onTap: () => _add(slot),
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => _add(slot),
      child: const EmptyPadFace(),
    ),
  );

  Widget _playable(PadWithSound item) => Consumer<Player>(
    builder: (context, player, _) {
      final playing = player.playingPad(item.pad.id);
      final broken = player.isBroken(item.pad.id);
      return PlayablePad(
        onHit: () => _hit(item),
        playing: playing != null,
        semanticLabel: [
          item.pad.label,
          if (item.pad.loop) 'loop',
          if (broken) 'file missing',
        ].join(', '),
        child: _face(
          item,
          look: playing != null
              ? PadLook.playing
              : broken
              ? PadLook.missing
              : PadLook.idle,
          progress: playing?.progress,
        ),
      );
    },
  );

  Widget _face(
    PadWithSound item, {
    PadLook look = PadLook.idle,
    ValueNotifier<double>? progress,
  }) => PadFace(
    label: item.pad.label,
    icon: item.pad.icon,
    color: item.pad.color,
    loop: item.pad.loop,
    look: look,
    progress: progress,
  );

  Widget _editable(int slot, PadWithSound? item) => DragTarget<int>(
    onWillAcceptWithDetails: (details) => details.data != slot,
    onAcceptWithDetails: (details) =>
        _repository.movePad(widget.id, details.data, slot),
    builder: (context, incoming, _) {
      if (item == null) {
        return incoming.isEmpty
            ? _empty(slot)
            : const EmptyPadFace(highlighted: true);
      }
      final face = _face(item);
      return LayoutBuilder(
        builder: (context, box) => Stack(
          clipBehavior: Clip.none,
          fit: StackFit.expand,
          children: [
            Semantics(
              button: true,
              label: '${item.pad.label}, change',
              excludeSemantics: true,
              onTap: () => _openPad(item),
              // Dragging does not work with a screen reader.
              customSemanticsActions: {
                if (slot > 0)
                  const CustomSemanticsAction(label: 'Move back'): () =>
                      _repository.movePad(widget.id, slot, slot - 1),
                if (slot < padsPerCollection - 1)
                  const CustomSemanticsAction(label: 'Move forward'): () =>
                      _repository.movePad(widget.id, slot, slot + 1),
              },
              child: LongPressDraggable<int>(
                data: slot,
                delay: const Duration(milliseconds: 250),
                feedback: SizedBox.fromSize(
                  size: box.biggest * 1.08,
                  child: _face(item),
                ),
                childWhenDragging: const EmptyPadFace(),
                child: GestureDetector(
                  onTap: () => _openPad(item),
                  child: AnimatedScale(
                    duration: motion(context, 120),
                    scale: incoming.isEmpty ? 1 : 0.88,
                    child: face,
                  ),
                ),
              ),
            ),
            Positioned(
              top: -10,
              left: -10,
              child: Semantics(
                button: true,
                label: 'Remove ${item.pad.label}',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _remove(item),
                  child: SizedBox.square(
                    // On small pads 48 would cover the middle of the pad.
                    dimension: min(48, box.maxWidth * 0.6),
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: CircleAvatar(
                        radius: 13,
                        backgroundColor: context.colors.bar,
                        child: Icon(
                          Icons.close_rounded,
                          size: 17,
                          color: context.colors.onBar,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );

  Widget _below(Map<int, PadWithSound> pads) {
    final muted = AppText.body.copyWith(color: context.colors.muted);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(pagePadding, 12, 8, 8),
      child: _editing
          ? Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (pads.isNotEmpty) ...[
                    Text(
                      'Hold and drag a pad to move it. Tap a pad to change its '
                      'name, color, icon or volume.',
                      style: muted,
                    ),
                    const SizedBox(height: 12),
                  ],
                  AppButton(
                    'Delete collection',
                    icon: Icons.delete_outline_rounded,
                    kind: ButtonKind.plain,
                    onPressed: _deleteCollection,
                  ),
                ],
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (pads.isEmpty) ...[
                  const Text('No sounds yet', style: AppText.heading),
                  Text('Tap a pad to add your first sound.', style: muted),
                ],
                const Mixer(),
              ],
            ),
    );
  }
}

/// A dark glass button that stays visible on any cover.
class _CoverButton extends StatelessWidget {
  const _CoverButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.showLabel = false,
  });

  final IconData? icon;
  final String label;
  final bool showLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(24);
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Glass(
        radius: radius,
        color: const Color(0x61141424),
        blur: 14,
        shadow: false,
        edgeTop: const Color(0x73FFFFFF),
        edgeBottom: const Color(0x1AFFFFFF),
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: showLabel ? 16 : 0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null)
                    Icon(icon, size: 20, color: AppColors.onColor),
                  if (icon != null && showLabel) const SizedBox(width: 8),
                  if (showLabel)
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.button.copyWith(
                          color: AppColors.onColor,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
