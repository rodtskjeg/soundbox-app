import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../data/database.dart';
import '../pad_icons.dart';
import '../theme.dart';
import 'glass.dart';
import 'now_playing.dart';

const double pagePadding = 16;

/// Keeps forms readable on tablets.
const double maxContentWidth = 560;

/// One of the bundled drawings, in one color.
class PadIcon extends StatelessWidget {
  const PadIcon(this.icon, {super.key, required this.color, this.size});

  final String icon;
  final Color color;
  final double? size;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    padIconAsset(icon),
    width: size,
    height: size,
    colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    excludeFromSemantics: true,
  );
}

const String noAudioMessage =
    'Your phone can’t play sound right now. End your call or close the other '
    'audio app, then try again.';

/// Closes the screen of [context] with [result], but only if it is still the
/// one on top. The user may have gone back while it was busy, and then this
/// would close the screen below.
void finishScreen<T>(BuildContext context, T result) {
  if (context.mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
    Navigator.pop(context, result);
  }
}

/// Page with a back button, a title, scrolling content and an optional
/// button that stays at the bottom.
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.title,
    required this.children,
    this.bottom,
    this.controller,
  });

  final String title;
  final List<Widget> children;
  final Widget? bottom;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: AppBackground(
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: maxContentWidth),
            child: LayoutBuilder(
              builder: (context, box) {
                // With an open keyboard on a phone held sideways there is
                // hardly any height left. The lower part then scrolls too.
                final tight = box.maxHeight < 320;
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 8, pagePadding, 8),
                      child: Row(
                        children: [
                          IconButton(
                            tooltip: 'Back',
                            onPressed: () => Navigator.maybePop(context),
                            icon: const Icon(Icons.arrow_back_ios_new_rounded),
                            iconSize: 20,
                          ),
                          Expanded(
                            child: Semantics(
                              header: true,
                              child: Text(title, style: AppText.heading),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView(
                        controller: controller,
                        padding: const EdgeInsets.fromLTRB(
                          pagePadding,
                          8,
                          pagePadding,
                          24,
                        ),
                        children: [
                          ...children,
                          if (tight && bottom != null) ...[
                            const SizedBox(height: 16),
                            bottom!,
                          ],
                        ],
                      ),
                    ),
                    if (!tight) const NowPlayingBar(),
                    if (!tight && bottom != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          pagePadding,
                          8,
                          pagePadding,
                          16,
                        ),
                        child: bottom,
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    ),
  );
}

enum ButtonKind { primary, plain, danger }

class AppButton extends StatelessWidget {
  const AppButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.icon,
    this.kind = ButtonKind.primary,
    this.busy = false,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final ButtonKind kind;
  final bool busy;

  /// Only as wide as its text, for use inside rows.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (Color? fill, Color text) = switch (kind) {
      ButtonKind.primary => (
        AppColors.accent.withValues(alpha: 0.94),
        AppColors.onAccent,
      ),
      ButtonKind.danger => (
        AppColors.danger.withValues(alpha: 0.94),
        AppColors.onColor,
      ),
      ButtonKind.plain => (null, c.text),
    };
    final enabled = onPressed != null && !busy;
    final radius = BorderRadius.circular(compact ? 24 : 27);
    return Semantics(
      button: true,
      enabled: enabled,
      child: Opacity(
        opacity: onPressed == null && !busy ? 0.5 : 1,
        child: Glass(
          radius: radius,
          color: fill,
          gloss: kind == ButtonKind.plain ? 0 : 0.24,
          child: InkWell(
            borderRadius: radius,
            onTap: enabled ? onPressed : null,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: compact ? 48 : 54),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 16 : 20,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (busy)
                      Padding(
                        padding: EdgeInsets.only(right: compact ? 0 : 10),
                        child: SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: text,
                            semanticsLabel: 'Loading',
                          ),
                        ),
                      )
                    else if (icon != null)
                      Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: Icon(icon, size: 20, color: text),
                      ),
                    if (!busy || !compact)
                      Flexible(
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          style: AppText.button.copyWith(color: text),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 6),
    child: Text(text, style: AppText.label),
  );
}

class AppField extends StatelessWidget {
  const AppField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.error,
    this.enabled = true,
    this.maxLength,
    this.keyboardType,
    this.capitalize = false,
    this.onChanged,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? error;
  final bool enabled;
  final int? maxLength;
  final TextInputType? keyboardType;
  final bool capitalize;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FieldLabel(label),
              Glass(
                radius: BorderRadius.circular(12),
                color: c.field.withValues(alpha: 0.65),
                shadow: false,
                edgeTop: error == null ? null : c.error,
                edgeBottom: error == null ? null : c.error,
                child: TextField(
                  controller: controller,
                  enabled: enabled,
                  maxLength: maxLength,
                  keyboardType: keyboardType,
                  autocorrect: capitalize,
                  textCapitalization: capitalize
                      ? TextCapitalization.sentences
                      : TextCapitalization.none,
                  style: AppText.body.copyWith(color: c.text),
                  cursorColor: c.control,
                  onChanged: onChanged,
                  onSubmitted: onSubmitted,
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: AppText.body.copyWith(color: c.muted),
                    counterText: '',
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (error != null)
          Semantics(
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.warning_amber_rounded, size: 20, color: c.error),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      error!,
                      style: AppText.small.copyWith(color: c.error),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// A row of choices where exactly one is active.
class Segments<T> extends StatelessWidget {
  const Segments({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final radius = BorderRadius.circular(24);
    return Glass(
      radius: radius,
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Row(
          children: [
            for (final MapEntry(:key, :value) in options.entries)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: key == selected,
                  inMutuallyExclusiveGroup: true,
                  child: InkWell(
                    borderRadius: radius,
                    onTap: () => onSelected(key),
                    child: AnimatedContainer(
                      duration: motion(context, 150),
                      constraints: const BoxConstraints(minHeight: 48),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: key == selected
                            ? c.bar
                            : c.bar.withValues(alpha: 0),
                        borderRadius: radius,
                      ),
                      // One long word would otherwise break in the middle.
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          value,
                          style: AppText.button.copyWith(
                            color: key == selected ? c.onBar : c.text,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Zero for people who turned animations off in their phone settings.
Duration motion(BuildContext context, int milliseconds) => Duration(
  milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : milliseconds,
);

class ListCard extends StatelessWidget {
  const ListCard({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Glass(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                if (leading != null) ...[leading!, const SizedBox(width: 14)],
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppText.bodyStrong),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: AppText.small.copyWith(
                            color: context.colors.muted,
                          ),
                        ),
                    ],
                  ),
                ),
                if (trailing != null) ...[const SizedBox(width: 12), trailing!],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

const Map<PadColor, String> padColorNames = {
  PadColor.red: 'Red',
  PadColor.purple: 'Purple',
  PadColor.blue: 'Blue',
  PadColor.green: 'Green',
};

class ColorPicker extends StatelessWidget {
  const ColorPicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final PadColor selected;
  final ValueChanged<PadColor> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Wrap(
      spacing: 14,
      runSpacing: 8,
      children: [
        for (final color in PadColor.values)
          Semantics(
            label: padColorNames[color],
            button: true,
            selected: color == selected,
            inMutuallyExclusiveGroup: true,
            child: InkResponse(
              radius: 28,
              onTap: () => onSelected(color),
              child: Container(
                width: 48,
                height: 48,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    width: 3,
                    color: color == selected
                        ? c.control
                        : c.control.withValues(alpha: 0),
                  ),
                ),
                child: Glass(
                  radius: BorderRadius.circular(24),
                  color: c.pad(color),
                  gloss: 0.2,
                  child: Center(
                    child: color == selected
                        ? const Icon(
                            Icons.check_rounded,
                            color: AppColors.onColor,
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class IconChoice extends StatelessWidget {
  const IconChoice({
    super.key,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    label: padIcons[icon],
    button: true,
    selected: selected,
    child: AspectRatio(
      aspectRatio: 1,
      child: Glass(
        radius: BorderRadius.circular(12),
        color: selected ? AppColors.accent : null,
        gloss: selected ? 0.2 : 0,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: FractionallySizedBox(
              widthFactor: 0.6,
              heightFactor: 0.6,
              child: PadIcon(
                icon,
                color: selected ? AppColors.onAccent : context.colors.text,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Four quick choices plus "All". The current icon is always among them.
class IconPicker extends StatelessWidget {
  const IconPicker({
    super.key,
    required this.selected,
    required this.onSelected,
    this.suggestions = const ['dragon', 'wolf', 'ghost', 'sword'],
  });

  final String selected;
  final ValueChanged<String> onSelected;
  final List<String> suggestions;

  @override
  Widget build(BuildContext context) {
    final icons = suggestions.contains(selected)
        ? suggestions
        : [selected, ...suggestions.take(suggestions.length - 1)];
    return GridView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      children: [
        for (final icon in icons)
          IconChoice(
            icon: icon,
            selected: icon == selected,
            onTap: () => onSelected(icon),
          ),
        Semantics(
          button: true,
          label: 'All icons',
          excludeSemantics: true,
          onTap: () => _showAll(context),
          child: Glass(
            radius: BorderRadius.circular(12),
            child: InkWell(
              onTap: () => _showAll(context),
              child: const Center(child: Text('All', style: AppText.button)),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showAll(BuildContext context) async {
    final choice = await showAppSheet<String>(
      context,
      title: 'Choose an icon',
      builder: (context) => GridView.extent(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        maxCrossAxisExtent: 72,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        children: [
          for (final icon in padIcons.keys)
            IconChoice(
              icon: icon,
              selected: icon == selected,
              onTap: () => Navigator.pop(context, icon),
            ),
        ],
      ),
    );
    if (choice != null) onSelected(choice);
  }
}

/// A glass panel that slides up from the bottom.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: Colors.transparent,
  elevation: 0,
  barrierColor: const Color(0x80000000),
  builder: (context) {
    final c = context.colors;
    return Glass(
      radius: const BorderRadius.vertical(top: Radius.circular(24)),
      color: c.background.withValues(alpha: c.sheetOpacity),
      blur: 28,
      shadow: false,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(pagePadding, 12, 4, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(title, style: AppText.heading),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  pagePadding,
                  4,
                  pagePadding,
                  16,
                ),
                child: builder(context),
              ),
            ),
          ],
        ),
      ),
    );
  },
);

/// Asks before something is deleted. True only if the user agreed.
Future<bool> confirmDelete(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
}) async =>
    await showAppSheet<bool>(
      context,
      title: title,
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            message,
            style: AppText.body.copyWith(color: context.colors.muted),
          ),
          const SizedBox(height: 14),
          AppButton(
            action,
            kind: ButtonKind.danger,
            onPressed: () => Navigator.pop(context, true),
          ),
          const SizedBox(height: 12),
          AppButton(
            'Keep it',
            kind: ButtonKind.plain,
            onPressed: () => Navigator.pop(context, false),
          ),
        ],
      ),
    ) ??
    false;

void showMessage(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
