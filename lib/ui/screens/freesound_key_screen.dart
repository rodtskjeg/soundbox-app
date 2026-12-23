import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/freesound_api.dart';
import '../../state/settings.dart';
import '../links.dart';
import '../theme.dart';
import '../widgets/controls.dart';

/// Explains and stores the Freesound key. Returns true once one is saved.
class FreesoundKeyScreen extends StatefulWidget {
  const FreesoundKeyScreen({super.key});

  @override
  State<FreesoundKeyScreen> createState() => _FreesoundKeyScreenState();
}

class _FreesoundKeyScreenState extends State<FreesoundKeyScreen> {
  final _key = TextEditingController();
  String? _error;
  bool _checking = false;

  @override
  void dispose() {
    _key.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final key = _key.text.trim();
    if (key.isEmpty || key.contains(RegExp(r'\s'))) {
      setState(() => _error = 'Paste the key from freesound.org here.');
      return;
    }
    final settings = context.read<Settings>();
    setState(() {
      _checking = true;
      _error = null;
    });
    try {
      await context.read<FreesoundApi>().search('bell', key: key);
    } on FreesoundException catch (error) {
      // Offline is fine: the search screen will tell if the key is wrong.
      if (error.problem == FreesoundProblem.badKey) {
        if (!mounted) return;
        setState(() {
          _checking = false;
          _error =
              'Freesound doesn’t accept this key. Check that you copied all '
              'of it.';
        });
        return;
      }
    }
    try {
      await settings.setFreesoundKey(key);
      if (mounted) finishScreen(context, true);
    } on Exception {
      if (!mounted) return;
      setState(() {
        _checking = false;
        _error = 'The key can’t be saved on this phone. Try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasKey = context.select<Settings, bool>(
      (settings) => settings.freesoundKey != null,
    );
    return AppPage(
      title: 'Freesound key',
      bottom: AppButton('Save key', busy: _checking, onPressed: _save),
      children: [
        const Text(
          'Freesound asks every person to use their own free key. You only do '
          'this once.',
        ),
        const SizedBox(height: 16),
        for (final (index, step) in const [
          'Create a free account on freesound.org.',
          'Open the API page and request a key.',
          'Copy the key and paste it here.',
        ].indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 24,
                  child: Text('${index + 1}.', style: AppText.bodyStrong),
                ),
                Expanded(child: Text(step)),
              ],
            ),
          ),
        const SizedBox(height: 8),
        AppButton(
          'Open Freesound',
          icon: Icons.open_in_new_rounded,
          kind: ButtonKind.plain,
          onPressed: () =>
              openLink(context, 'https://freesound.org/apiv2/apply'),
        ),
        AppField(
          label: 'Your key',
          controller: _key,
          hint: hasKey ? 'Paste a new key' : 'Paste your key',
          error: _error,
          onSubmitted: (_) => _save(),
        ),
        const SizedBox(height: 12),
        Text(
          'The key stays on this phone and is only sent to Freesound.',
          style: AppText.small.copyWith(color: context.colors.muted),
        ),
        if (hasKey) ...[
          const SizedBox(height: 20),
          AppButton(
            'Remove key from this phone',
            icon: Icons.delete_outline_rounded,
            kind: ButtonKind.plain,
            onPressed: () => context.read<Settings>().setFreesoundKey(null),
          ),
        ],
      ],
    );
  }
}
