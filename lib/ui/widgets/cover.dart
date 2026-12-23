import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../data/database.dart';
import '../../data/sound_repository.dart';
import '../theme.dart';
import 'controls.dart';

/// Draws a cover picture so that it fills its box.
class CoverImage extends StatelessWidget {
  const CoverImage.scene(String scene, {super.key})
    : kind = CoverKind.scene,
      value = scene,
      color = PadColor.purple,
      photo = null;

  const CoverImage.icon(String icon, this.color, {super.key})
    : kind = CoverKind.icon,
      value = icon,
      photo = null;

  const CoverImage.photo(File this.photo, {super.key})
    : kind = CoverKind.photo,
      value = '',
      color = PadColor.purple;

  factory CoverImage.of(BuildContext context, SoundCollection collection) =>
      switch (collection.coverKind) {
        CoverKind.scene => CoverImage.scene(collection.coverValue),
        CoverKind.icon => CoverImage.icon(
          collection.coverValue,
          collection.coverColor,
        ),
        CoverKind.photo => CoverImage.photo(
          context.read<SoundRepository>().media.resolve(collection.coverValue),
        ),
      };

  final CoverKind kind;
  final String value;
  final PadColor color;
  final File? photo;

  @override
  Widget build(BuildContext context) => SizedBox.expand(
    child: switch (kind) {
      CoverKind.scene => SvgPicture.asset(
        'assets/covers/${coverScenes.containsKey(value) ? value : 'keep'}.svg',
        fit: BoxFit.cover,
        excludeFromSemantics: true,
      ),
      CoverKind.photo => Image.file(
        photo!,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        errorBuilder: (context, _, _) => const CoverImage.scene('keep'),
      ),
      CoverKind.icon => DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0, 0.5],
            colors: [
              Color.alphaBlend(
                const Color(0x33FFFFFF),
                context.colors.pad(color),
              ),
              context.colors.pad(color),
            ],
          ),
        ),
        child: Center(
          child: FractionallySizedBox(
            heightFactor: 0.6,
            child: PadIcon(value, color: AppColors.onColor),
          ),
        ),
      ),
    },
  );
}

/// Darkens the lower part of a cover so white text on it stays readable.
class CoverFade extends StatelessWidget {
  const CoverFade({super.key});

  @override
  Widget build(BuildContext context) => const Align(
    alignment: Alignment.bottomCenter,
    child: SizedBox(
      height: 110,
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x000D0D1A), Color(0xB80D0D1A)],
          ),
        ),
      ),
    ),
  );
}

/// Cuts the lower edge of the big cover into a soft wave.
class WaveClipper extends CustomClipper<Path> {
  const WaveClipper();

  @override
  Path getClip(Size size) {
    final x = size.width / 390;
    final y = size.height - 23;
    return Path()
      ..lineTo(0, y + 12)
      ..cubicTo(60 * x, y, 120 * x, y + 2, 190 * x, y + 9)
      ..cubicTo(260 * x, y + 16, 330 * x, y + 12, 390 * x, y + 3)
      ..lineTo(size.width, 0)
      ..close();
  }

  @override
  bool shouldReclip(WaveClipper oldClipper) => false;
}
