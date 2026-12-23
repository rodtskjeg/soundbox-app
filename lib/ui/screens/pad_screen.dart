import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/sound_repository.dart';
import '../../state/player.dart';
import '../add_sound.dart';
import '../theme.dart';
import '../widgets/controls.dart';
import '../widgets/pad_tile.dart';

/// Settings of one pad. Nothing changes until "Save pad".
class PadScreen extends StatefulWidget {
  const PadScreen(this.item, {super.key});

  final PadWithSound item;

  @override
  State<PadScreen> createState() => _PadScreenState();
}

class _PadScreenState extends State<PadScreen> {
  static const _previewKey = 'pad test';

  late final _pad = widget.item.pad;
  late final Player _player;
  late final _name = TextEditingController(text: _pad.label);
  late var _color = _pad.color;
  late var _icon = _pad.icon;
  late var _loop = _pad.loop;
  late var _volume = _pad.volume;
  NewSound? _newSound;
  String? _nameError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _player = context.read();
  }

  @override
  void dispose() {
    if (_player.previewKey == _previewKey) {
      // Not during dispose: other widgets listen to the player.
      Future.microtask(_player.stopPreview);
    }
    _name.dispose();
    super.dispose();
  }

  Future<void> _test() async {
    if (_player.previewKey == _previewKey) return _player.stopPreview();
    final file =
        _newSound?.file ??
        context.read<SoundRepository>().media.resolve(
          widget.item.sound.filePath,
        );
    final result = await _player.preview(_previewKey, file, volume: _volume);
    if (!mounted || result == PlayResult.ok) return;
    showMessage(
      context,
      result == PlayResult.unavailable
          ? noAudioMessage
          : 'This sound can’t play. Choose another one.',
    );
  }

  Future<void> _changeSound() async {
    final sound = await chooseSound(context);
    if (sound != null && mounted) setState(() => _newSound = sound);
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) {
      setState(() => _nameError = 'Give your pad a name.');
      return;
    }
    setState(() => _saving = true);
    final repository = context.read<SoundRepository>();
    try {
      if (_newSound case final sound?) {
        await repository.replaceSound(_pad.id, sound);
      }
      await repository.updatePad(
        _pad.id,
        label: _name.text,
        color: _color,
        icon: _icon,
        volume: _volume,
        loop: _loop,
      );
      if (mounted) finishScreen(context, null);
    } on Exception catch (error) {
      debugPrint('Could not save the pad: $error');
      if (!mounted) return;
      setState(() => _saving = false);
      showMessage(
        context,
        'The pad can’t be saved. Check that your phone has free space.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final testing = context.select<Player, bool>(
      (player) => player.previewKey == _previewKey,
    );
    return AppPage(
      title: 'Pad settings',
      bottom: Row(
        children: [
          Expanded(
            child: AppButton(
              testing ? 'Stop' : 'Test',
              icon: testing ? Icons.stop_rounded : Icons.play_arrow_rounded,
              kind: ButtonKind.plain,
              onPressed: _test,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: AppButton('Save pad', busy: _saving, onPressed: _save),
          ),
        ],
      ),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: SizedBox.square(
                dimension: 84,
                child: ExcludeSemantics(
                  child: ValueListenableBuilder(
                    valueListenable: _name,
                    builder: (context, value, _) => PadFace(
                      label: value.text,
                      icon: _icon,
                      color: _color,
                      loop: _loop,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: AppField(
                label: 'Name',
                controller: _name,
                maxLength: 30,
                capitalize: true,
                error: _nameError,
                onChanged: (_) {
                  if (_nameError != null) setState(() => _nameError = null);
                },
              ),
            ),
          ],
        ),
        const FieldLabel('Color'),
        ColorPicker(
          selected: _color,
          onSelected: (color) => setState(() => _color = color),
        ),
        const FieldLabel('Icon'),
        IconPicker(
          selected: _icon,
          onSelected: (icon) => setState(() => _icon = icon),
        ),
        const FieldLabel('When you tap the pad'),
        Segments(
          options: const {false: 'Play once', true: 'Loop'},
          selected: _loop,
          onSelected: (loop) => setState(() => _loop = loop),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            const ExcludeSemantics(child: Text('Volume', style: AppText.label)),
            Expanded(
              child: Slider(
                value: _volume,
                semanticFormatterCallback: (value) =>
                    'Volume ${(value * 100).round()}%',
                onChanged: (value) => setState(() => _volume = value),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ListCard(
          title: 'Change sound',
          subtitle: _newSound?.name ?? widget.item.sound.name,
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: _changeSound,
        ),
      ],
    );
  }
}
