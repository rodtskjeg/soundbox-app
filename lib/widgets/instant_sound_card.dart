import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../models/sound_model.dart';
import '../controllers/app_state.dart';

class InstantSoundCard extends StatelessWidget {
  final Sound sound;
  final VoidCallback? onDelete;

  const InstantSoundCard({super.key, required this.sound, this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        final isPlaying = appState.isCurrentlyPlaying(sound.source);

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: CupertinoColors.systemBackground,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: CupertinoColors.systemGrey.withOpacity(0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: CupertinoListTile(
            leading: GestureDetector(
              onTap: () async {
                if (isPlaying) {
                  await appState.stopSound();
                } else {
                  bool success = await appState.playSound(sound);
                  if (!success && sound.isRemote) {
                    // Show error for failed URL playback
                    _showPlaybackError(context);
                  }
                }
              },
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color:
                      isPlaying
                          ? CupertinoColors.systemBlue
                          : CupertinoColors.systemGrey5,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Icon(
                  isPlaying
                      ? CupertinoIcons.pause_fill
                      : CupertinoIcons.play_fill,
                  color:
                      isPlaying
                          ? CupertinoColors.white
                          : CupertinoColors.systemGrey,
                  size: 20,
                ),
              ),
            ),
            title: Text(
              sound.name,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
            ),
            subtitle: Text(
              sound.isRemote ? 'Remote URL' : 'Local File',
              style: const TextStyle(
                color: CupertinoColors.systemGrey,
                fontSize: 14,
              ),
            ),
            trailing:
                onDelete != null
                    ? GestureDetector(
                      onTap: onDelete,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        child: const Icon(
                          CupertinoIcons.delete,
                          color: CupertinoColors.destructiveRed,
                          size: 20,
                        ),
                      ),
                    )
                    : null,
          ),
        );
      },
    );
  }

  void _showPlaybackError(BuildContext context) {
    showCupertinoDialog(
      context: context,
      builder:
          (context) => CupertinoAlertDialog(
            title: const Text('Playback Error'),
            content: Text(
              'Unable to play "${sound.name}". Please check that the URL is a direct link to an audio file.',
            ),
            actions: [
              CupertinoDialogAction(
                child: const Text('OK'),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
    );
  }
}
