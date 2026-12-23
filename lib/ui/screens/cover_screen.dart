import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../../data/database.dart';
import '../../data/pickers.dart';
import '../../data/sound_repository.dart';
import '../theme.dart';
import '../widgets/controls.dart';
import '../widgets/cover.dart';
import '../widgets/glass.dart';
import '../widgets/photo_cropper.dart';

/// Creates a collection, or changes the name and cover of an existing one.
/// Returns the collection's id once it is saved.
class CoverScreen extends StatefulWidget {
  const CoverScreen({super.key, this.collection});

  final SoundCollection? collection;

  @override
  State<CoverScreen> createState() => _CoverScreenState();
}

class _CoverScreenState extends State<CoverScreen> {
  static const _coverRatio = 390 / 188;

  late final SoundCollection? _old = widget.collection;
  late final _name = TextEditingController(text: _old?.name);

  late CoverKind _kind = _old?.coverKind ?? CoverKind.scene;
  late String _scene = _old?.coverKind == CoverKind.scene
      ? _old!.coverValue
      : coverScenes.keys.first;
  late String _icon = _old?.coverKind == CoverKind.icon
      ? _old!.coverValue
      : 'dragon';
  late PadColor _color = _old?.coverColor ?? PadColor.purple;
  ui.Image? _newPhoto;
  Rect? _crop;
  String? _nameError;
  bool _saving = false;

  @override
  void dispose() {
    _newPhoto?.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _choosePhoto() async {
    try {
      final photo = await context.read<Pickers>().photo();
      if (photo == null) return;
      final image = await decodeImageFromList(await photo.readAsBytes());
      if (!mounted) return image.dispose();
      setState(() {
        _newPhoto?.dispose();
        _newPhoto = image;
        _crop = null;
      });
    } on Exception catch (error) {
      debugPrint('Could not open the photo: $error');
      if (mounted) showMessage(context, 'This photo can’t be opened.');
    }
  }

  Future<File> _cropPhoto(ui.Image photo) async {
    final bytes = await cropPhoto(
      photo,
      _crop ?? initialCrop(photo, _coverRatio),
      _coverRatio,
    );
    final folder = await (await getTemporaryDirectory()).createTemp('cover');
    return File(p.join(folder.path, 'cover.png')).writeAsBytes(bytes);
  }

  Future<CoverChoice?> _choice() async => switch (_kind) {
    CoverKind.scene => CoverChoice.scene(_scene),
    CoverKind.icon => CoverChoice.icon(_icon, _color),
    CoverKind.photo =>
      _newPhoto == null
          ? null
          : CoverChoice.photo(await _cropPhoto(_newPhoto!)),
  };

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) {
      setState(() => _nameError = 'Give your collection a name.');
      return;
    }
    if (_kind == CoverKind.photo &&
        _newPhoto == null &&
        _old?.coverKind != CoverKind.photo) {
      showMessage(context, 'Choose a photo first.');
      return;
    }
    setState(() => _saving = true);
    final repository = context.read<SoundRepository>();
    try {
      final cover = await _choice();
      final int id;
      if (_old case final old?) {
        await repository.updateCollection(old, name: _name.text, cover: cover);
        id = old.id;
      } else {
        id = await repository.createCollection(_name.text, cover!);
      }
      if (mounted) finishScreen(context, id);
    } on Exception catch (error) {
      debugPrint('Could not save the collection: $error');
      if (!mounted) return;
      setState(() => _saving = false);
      showMessage(
        context,
        'The collection can’t be saved. Check that your phone has free space.',
      );
    }
  }

  Widget _preview() {
    final photo = _newPhoto;
    if (_kind == CoverKind.photo && photo != null) {
      return PhotoCropper(
        photo: photo,
        crop: _crop ?? initialCrop(photo, _coverRatio),
        onChanged: (crop) => setState(() => _crop = crop),
      );
    }
    return switch (_kind) {
      CoverKind.icon => CoverImage.icon(_icon, _color),
      CoverKind.scene => CoverImage.scene(_scene),
      CoverKind.photo when _old?.coverKind == CoverKind.photo => CoverImage.of(
        context,
        _old!,
      ),
      CoverKind.photo => CoverImage.scene(_scene),
    };
  }

  @override
  Widget build(BuildContext context) {
    final muted = AppText.body.copyWith(color: context.colors.muted);
    return AppPage(
      title: _old == null ? 'New collection' : 'Name and cover',
      bottom: AppButton(
        _old == null ? 'Create collection' : 'Save',
        busy: _saving,
        onPressed: _save,
      ),
      children: [
        AspectRatio(
          aspectRatio: _coverRatio,
          child: Glass(
            child: Stack(
              fit: StackFit.expand,
              children: [
                _preview(),
                const IgnorePointer(child: CoverFade()),
                IgnorePointer(
                  child: Container(
                    alignment: Alignment.bottomLeft,
                    padding: const EdgeInsets.all(14),
                    child: ValueListenableBuilder(
                      valueListenable: _name,
                      builder: (context, value, _) => ExcludeSemantics(
                        child: Text(
                          value.text,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.cardTitle.copyWith(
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
        AppField(
          label: 'Name',
          controller: _name,
          maxLength: 40,
          capitalize: true,
          hint: 'For example The Sunken Keep',
          error: _nameError,
          onChanged: (_) {
            if (_nameError != null) setState(() => _nameError = null);
          },
        ),
        const FieldLabel('Cover'),
        Segments(
          options: const {
            CoverKind.scene: 'Scenes',
            CoverKind.photo: 'Photo',
            CoverKind.icon: 'Color',
          },
          selected: _kind,
          onSelected: (kind) => setState(() => _kind = kind),
        ),
        const SizedBox(height: 12),
        ...switch (_kind) {
          CoverKind.scene => [_scenes()],
          CoverKind.photo => [
            AppButton(
              'Choose a photo',
              kind: ButtonKind.plain,
              onPressed: _choosePhoto,
            ),
            const SizedBox(height: 12),
            Text(
              'You can move and zoom the photo before saving. '
              'SoundBox never uploads it.',
              style: muted,
            ),
          ],
          CoverKind.icon => [
            const FieldLabel('Color'),
            ColorPicker(
              selected: _color,
              onSelected: (color) => setState(() => _color = color),
            ),
            const FieldLabel('Icon'),
            IconPicker(
              selected: _icon,
              onSelected: (icon) => setState(() => _icon = icon),
              suggestions: const [
                'dragon',
                'sword',
                'wolf',
                'ghost',
                'spell',
                'arrow',
                'tavern',
                'torch',
                'bell',
              ],
            ),
          ],
        },
      ],
    );
  }

  Widget _scenes() => GridView.count(
    crossAxisCount: 2,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    padding: EdgeInsets.zero,
    mainAxisSpacing: 10,
    crossAxisSpacing: 10,
    childAspectRatio: 174 / 98,
    children: [
      for (final MapEntry(key: scene, value: name) in coverScenes.entries)
        Semantics(
          label: name,
          button: true,
          selected: scene == _scene,
          inMutuallyExclusiveGroup: true,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: scene == _scene
                  ? Border.all(color: context.colors.control, width: 3)
                  : null,
            ),
            child: Glass(
              radius: BorderRadius.circular(12),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CoverImage.scene(scene),
                  InkWell(onTap: () => setState(() => _scene = scene)),
                  if (scene == _scene)
                    const Positioned(
                      top: 8,
                      right: 8,
                      child: CircleAvatar(
                        radius: 13,
                        backgroundColor: AppColors.accent,
                        child: Icon(
                          Icons.check_rounded,
                          size: 18,
                          color: AppColors.onAccent,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
    ],
  );
}
