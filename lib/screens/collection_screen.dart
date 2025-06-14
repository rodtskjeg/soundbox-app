import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../models/sound_model.dart';
import '../controllers/app_state.dart';
import '../services/file_service.dart';

class CollectionScreen extends StatelessWidget {
  final SoundCollection collection;

  const CollectionScreen({super.key, required this.collection});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        return CupertinoPageScaffold(
          navigationBar: CupertinoNavigationBar(
            middle: Text(collection.name),
            trailing: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => _showAddSoundDialog(context),
              child: const Icon(CupertinoIcons.add),
            ),
          ),
          child: SafeArea(
            child:
                collection.sounds.isEmpty
                    ? _buildEmptyState(context)
                    : Column(
                      children: [
                        if (collection.sounds.isNotEmpty)
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.all(16),
                            child: CupertinoButton.filled(
                              onPressed:
                                  () => appState.playCollection(collection),
                              child: const Text('Play All'),
                            ),
                          ),
                        Expanded(
                          child: ListView.builder(
                            itemCount: collection.sounds.length,
                            itemBuilder: (context, index) {
                              final sound = collection.sounds[index];
                              final isPlaying = appState.isCurrentlyPlaying(
                                sound.source,
                              );
                              return Container(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 4,
                                ),
                                child: CupertinoListTile(
                                  leading: GestureDetector(
                                    onTap: () async {
                                      if (isPlaying) {
                                        await appState.stopSound();
                                      } else {
                                        await appState.playSound(sound);
                                      }
                                    },
                                    child: Icon(
                                      isPlaying
                                          ? CupertinoIcons.pause
                                          : CupertinoIcons.play,
                                    ),
                                  ),
                                  title: Text(sound.name),
                                  subtitle: Text(
                                    sound.isRemote ? 'Remote' : 'Local',
                                  ),
                                  trailing: CupertinoButton(
                                    padding: EdgeInsets.zero,
                                    onPressed:
                                        () =>
                                            appState.removeSoundFromCollection(
                                              collection,
                                              sound,
                                            ),
                                    child: const Icon(
                                      CupertinoIcons.delete,
                                      color: CupertinoColors.destructiveRed,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(CupertinoIcons.music_note, size: 64),
          const SizedBox(height: 16),
          const Text('No sounds yet'),
          const SizedBox(height: 24),
          CupertinoButton.filled(
            onPressed: () => _showAddSoundDialog(context),
            child: const Text('Add Sound'),
          ),
        ],
      ),
    );
  }

  void _showAddSoundDialog(BuildContext context) {
    showCupertinoModalPopup(
      context: context,
      builder:
          (context) => CupertinoActionSheet(
            title: const Text('Add Sound'),
            actions: [
              CupertinoActionSheetAction(
                child: const Text('From URL'),
                onPressed: () {
                  Navigator.pop(context);
                  _showUrlDialog(context);
                },
              ),
              CupertinoActionSheetAction(
                child: const Text('From File'),
                onPressed: () async {
                  Navigator.pop(context);
                  final sound = await FileService.pickAudioFile();
                  if (sound != null) {
                    context.read<AppState>().addSoundToCollection(
                      collection,
                      sound,
                    );
                  }
                },
              ),
            ],
            cancelButton: CupertinoActionSheetAction(
              child: const Text('Cancel'),
              onPressed: () => Navigator.pop(context),
            ),
          ),
    );
  }

  void _showUrlDialog(BuildContext context) {
    String name = '';
    String url = '';
    showCupertinoDialog(
      context: context,
      builder:
          (context) => CupertinoAlertDialog(
            title: const Text('Add from URL'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CupertinoTextField(
                  onChanged: (value) => name = value,
                  placeholder: 'Sound name',
                ),
                const SizedBox(height: 8),
                CupertinoTextField(
                  onChanged: (value) => url = value,
                  placeholder: 'Sound URL',
                ),
              ],
            ),
            actions: [
              CupertinoDialogAction(
                child: const Text('Cancel'),
                onPressed: () => Navigator.pop(context),
              ),
              CupertinoDialogAction(
                child: const Text('Add'),
                onPressed: () {
                  final sound = FileService.createSoundFromUrl(name, url);
                  if (sound != null) {
                    context.read<AppState>().addSoundToCollection(
                      collection,
                      sound,
                    );
                  }
                  Navigator.pop(context);
                },
              ),
            ],
          ),
    );
  }
}
