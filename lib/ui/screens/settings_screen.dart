import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../../state/settings.dart';
import '../links.dart';
import '../theme.dart';
import '../widgets/controls.dart';
import 'credits_screen.dart';
import 'freesound_key_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  void _push(Widget screen) =>
      Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<Settings>();
    const chevron = Icon(Icons.chevron_right_rounded);
    return AppPage(
      title: 'Settings',
      children: [
        const FieldLabel('Appearance'),
        Segments(
          options: const {
            ThemeMode.system: 'System',
            ThemeMode.light: 'Light',
            ThemeMode.dark: 'Dark',
          },
          selected: settings.themeMode,
          onSelected: settings.setThemeMode,
        ),
        const SizedBox(height: 16),
        MergeSemantics(
          child: ListCard(
            title: 'Vibrate on tap',
            subtitle: 'A short buzz when you hit a pad',
            onTap: () => settings.setVibrate(!settings.vibrate),
            trailing: Switch(
              value: settings.vibrate,
              onChanged: settings.setVibrate,
              activeTrackColor: AppColors.accent,
              activeThumbColor: AppColors.onAccent,
              thumbIcon: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.selected)
                    ? const Icon(Icons.check_rounded, color: AppColors.accent)
                    : null,
              ),
            ),
          ),
        ),
        ListCard(
          title: 'Freesound key',
          subtitle: settings.freesoundKey == null
              ? 'Not added yet'
              : 'Saved on this phone',
          trailing: chevron,
          onTap: () => _push(const FreesoundKeyScreen()),
        ),
        ListCard(
          title: 'Credits',
          subtitle: 'Sound creators, icons and licenses',
          trailing: chevron,
          onTap: () => _push(const CreditsScreen()),
        ),
        ListCard(
          title: 'Source code',
          subtitle: 'Open the project on GitHub',
          trailing: const Icon(Icons.open_in_new_rounded, size: 20),
          onTap: () =>
              openLink(context, 'https://github.com/rodtskjeg/soundbox-app'),
        ),
        const SizedBox(height: 8),
        FutureBuilder(
          future: _info,
          builder: (context, snapshot) => Text(
            'SoundBox ${snapshot.data?.version ?? ''}',
            style: AppText.small.copyWith(color: context.colors.muted),
          ),
        ),
      ],
    );
  }
}
