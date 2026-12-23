import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/sound_repository.dart';
import '../../state/player.dart';
import '../theme.dart';
import 'controls.dart';
import 'glass.dart';

/// "3 sounds playing" with the button that silences everything. Takes no room
/// while nothing plays.
class NowPlayingBar extends StatelessWidget {
  const NowPlayingBar({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.select<Player, int>((p) => p.playing.length);
    if (count == 0) return const SizedBox.shrink();
    final c = context.colors;
    final largeText = MediaQuery.textScalerOf(context).scale(10) > 14;
    return Padding(
      padding: const EdgeInsets.fromLTRB(pagePadding, 8, pagePadding, 8),
      child: Glass(
        radius: BorderRadius.circular(30),
        color: c.bar.withValues(alpha: 0.88),
        blur: 22,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 4, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  count == 1 ? '1 sound playing' : '$count sounds playing',
                  style: AppText.bodyStrong.copyWith(color: c.onBar),
                ),
              ),
              AppButton(
                largeText ? 'Stop' : 'Stop all',
                icon: Icons.stop_rounded,
                kind: ButtonKind.danger,
                compact: true,
                onPressed: () => context.read<Player>().stopAll(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A volume slider for every sound that runs long enough to need one.
class Mixer extends StatelessWidget {
  const Mixer({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.watch<Player>();
    return Column(
      children: [
        for (final entry in player.playing.where((p) => p.showInMixer))
          Row(
            key: ValueKey(entry.pad.id),
            children: [
              SizedBox(
                width: 112,
                child: Text(
                  entry.pad.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.bodyStrong,
                ),
              ),
              Expanded(
                child: Slider(
                  value: entry.pad.volume,
                  semanticFormatterCallback: (value) =>
                      '${entry.pad.label} volume ${(value * 100).round()}%',
                  onChanged: (value) => player.setVolume(entry.pad.id, value),
                  onChangeEnd: (value) => context
                      .read<SoundRepository>()
                      .updatePad(entry.pad.id, volume: value),
                ),
              ),
              IconButton(
                tooltip: 'Stop ${entry.pad.label}',
                onPressed: () => player.stopPad(entry.pad.id),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
      ],
    );
  }
}
