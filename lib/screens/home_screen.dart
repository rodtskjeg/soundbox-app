import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../models/sound_model.dart';
import '../controllers/app_state.dart';
import '../services/file_service.dart';
import '../widgets/collection_card.dart';
import '../widgets/instant_sound_card.dart';
import 'collection_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        return CupertinoPageScaffold(
          backgroundColor: CupertinoColors.systemGroupedBackground,
          child: CustomScrollView(
            slivers: [
              // Modern navigation header
              CupertinoSliverNavigationBar(
                backgroundColor: CupertinoColors.systemGroupedBackground,
                border: null,
                largeTitle: Text(
                  'Mood for some\nsounds?',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: CupertinoColors.label,
                    height: 1.2,
                  ),
                ),
              ),

              // Main content
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Collections Card
                      _buildCollectionsCard(context, appState),

                      const SizedBox(height: 20),

                      // Quick Add Sound Card
                      _buildQuickAddCard(context),

                      const SizedBox(height: 20),

                      // Instant Sounds Section
                      if (appState.instantSounds.isNotEmpty) ...[
                        _buildSectionTitle('Recent Sounds'),
                        const SizedBox(height: 12),
                        ...appState.instantSounds
                            .take(3)
                            .map(
                              (sound) => Padding(
                                padding: const EdgeInsets.only(bottom: 8.0),
                                child: InstantSoundCard(
                                  sound: sound,
                                  onDelete:
                                      () => appState.removeInstantSound(sound),
                                ),
                              ),
                            ),
                        if (appState.instantSounds.length > 3)
                          _buildViewAllButton(context),
                      ],

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCollectionsCard(BuildContext context, AppState appState) {
    return Container(
      decoration: BoxDecoration(
        color: CupertinoColors.systemBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: CupertinoColors.systemGrey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Your Collections',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: CupertinoColors.label,
                  ),
                ),
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: () => _showAddCollectionDialog(context),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: CupertinoColors.systemBlue,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      CupertinoIcons.add,
                      color: CupertinoColors.white,
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Collections content
          Container(
            height: 200,
            child:
                appState.collections.isEmpty
                    ? _buildEmptyCollectionsContent()
                    : _buildCollectionsList(context, appState),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyCollectionsContent() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: CupertinoColors.systemBlue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(30),
          ),
          child: const Icon(
            CupertinoIcons.folder_badge_plus,
            size: 30,
            color: CupertinoColors.systemBlue,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Create new Collection',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: CupertinoColors.label,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Organize your sounds into collections',
          style: TextStyle(fontSize: 14, color: CupertinoColors.secondaryLabel),
        ),
      ],
    );
  }

  Widget _buildCollectionsList(BuildContext context, AppState appState) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: appState.collections.length,
        itemBuilder: (context, index) {
          final collection = appState.collections[index];
          return Container(
            width: 140,
            margin: const EdgeInsets.only(right: 12, bottom: 20),
            child: CollectionCard(
              collection: collection,
              onTap:
                  () => Navigator.push(
                    context,
                    CupertinoPageRoute(
                      builder: (_) => CollectionScreen(collection: collection),
                    ),
                  ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildQuickAddCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: CupertinoColors.systemBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: CupertinoColors.systemGrey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: () => _showAddSoundDialog(context),
        child: Container(
          padding: const EdgeInsets.all(24),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: CupertinoColors.systemRed.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  CupertinoIcons.add,
                  color: CupertinoColors.systemRed,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Add fast sounds',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: CupertinoColors.label,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'From URLs, files, or sample library',
                      style: TextStyle(
                        fontSize: 14,
                        color: CupertinoColors.secondaryLabel,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                CupertinoIcons.chevron_right,
                color: CupertinoColors.systemGrey,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: CupertinoColors.label,
      ),
    );
  }

  Widget _buildViewAllButton(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      child: CupertinoButton(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
        color: CupertinoColors.systemGrey6,
        borderRadius: BorderRadius.circular(12),
        onPressed: () {
          // TODO: Navigate to all sounds view
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'View All Sounds',
              style: TextStyle(
                color: CupertinoColors.systemBlue,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              CupertinoIcons.arrow_right,
              color: CupertinoColors.systemBlue,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  void _showAddCollectionDialog(BuildContext context) {
    String name = '';
    showCupertinoDialog(
      context: context,
      builder:
          (context) => CupertinoAlertDialog(
            title: const Text('New Collection'),
            content: CupertinoTextField(
              onChanged: (value) => name = value,
              placeholder: 'Collection name',
            ),
            actions: [
              CupertinoDialogAction(
                child: const Text('Cancel'),
                onPressed: () => Navigator.pop(context),
              ),
              CupertinoDialogAction(
                child: const Text('Add'),
                onPressed: () {
                  if (name.isNotEmpty) {
                    context.read<AppState>().addCollection(
                      SoundCollection(name: name),
                    );
                  }
                  Navigator.pop(context);
                },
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
                child: const Text('Sample URLs (for testing)'),
                onPressed: () {
                  Navigator.pop(context);
                  _showSampleUrlsDialog(context);
                },
              ),
              CupertinoActionSheetAction(
                child: const Text('From File'),
                onPressed: () async {
                  Navigator.pop(context);
                  final sound = await FileService.pickAudioFile();
                  if (sound != null) {
                    context.read<AppState>().addInstantSound(sound);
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
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text(
                    'Enter a direct link to an audio file. Examples:\n'
                    '• https://example.com/audio.mp3\n'
                    '• https://www.myinstants.com/media/sounds/file.mp3\n'
                    '• Direct streaming URLs',
                    style: TextStyle(
                      fontSize: 13,
                      color: CupertinoColors.systemGrey,
                    ),
                    textAlign: TextAlign.left,
                  ),
                ),
                CupertinoTextField(
                  onChanged: (value) => name = value,
                  placeholder: 'Sound name',
                  clearButtonMode: OverlayVisibilityMode.editing,
                ),
                const SizedBox(height: 8),
                CupertinoTextField(
                  onChanged: (value) => url = value,
                  placeholder: 'https://example.com/sound.mp3',
                  clearButtonMode: OverlayVisibilityMode.editing,
                  keyboardType: TextInputType.url,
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
                onPressed: () async {
                  final sound = FileService.createSoundFromUrl(name, url);
                  if (sound != null) {
                    context.read<AppState>().addInstantSound(sound);
                    Navigator.pop(context);

                    // Test the URL immediately and show feedback
                    Future.delayed(const Duration(milliseconds: 500), () async {
                      bool success = await context.read<AppState>().playSound(
                        sound,
                      );
                      if (!success) {
                        _showErrorDialog(
                          context,
                          'Added sound but unable to play. Please verify the URL is a direct link to an audio file.',
                        );
                      }
                    });
                  } else {
                    // Show error if URL is invalid
                    Navigator.pop(context);
                    _showErrorDialog(
                      context,
                      'Please enter a valid name and URL starting with http:// or https://',
                    );
                  }
                },
              ),
            ],
          ),
    );
  }

  void _showSampleUrlsDialog(BuildContext context) {
    final sampleUrls = FileService.getSampleUrls();

    showCupertinoDialog(
      context: context,
      builder:
          (context) => CupertinoAlertDialog(
            title: const Text('Sample Audio URLs'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text(
                    'These are direct audio file URLs for testing. Select one to add to your instant sounds:',
                    style: TextStyle(
                      fontSize: 13,
                      color: CupertinoColors.systemGrey,
                    ),
                  ),
                ),
                SizedBox(
                  height: 200,
                  child: SingleChildScrollView(
                    child: Column(
                      children:
                          sampleUrls
                              .map(
                                (sample) => Container(
                                  width: double.infinity,
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 4,
                                  ),
                                  child: CupertinoButton(
                                    padding: const EdgeInsets.all(12),
                                    color: CupertinoColors.systemBlue
                                        .withOpacity(0.1),
                                    child: Text(
                                      sample['name']!,
                                      style: const TextStyle(
                                        color: CupertinoColors.systemBlue,
                                        fontSize: 14,
                                      ),
                                    ),
                                    onPressed: () async {
                                      Navigator.pop(context);
                                      final sound =
                                          FileService.createSoundFromUrl(
                                            sample['name']!,
                                            sample['url']!,
                                          );
                                      if (sound != null) {
                                        context
                                            .read<AppState>()
                                            .addInstantSound(sound);

                                        // Test the URL immediately
                                        Future.delayed(
                                          const Duration(milliseconds: 500),
                                          () async {
                                            bool success = await context
                                                .read<AppState>()
                                                .playSound(sound);
                                            if (success) {
                                              _showSuccessDialog(
                                                context,
                                                'Successfully added and tested "${sample['name']!}"',
                                              );
                                            } else {
                                              _showErrorDialog(
                                                context,
                                                'Added "${sample['name']!}" but unable to play. This URL may not be working.',
                                              );
                                            }
                                          },
                                        );
                                      }
                                    },
                                  ),
                                ),
                              )
                              .toList(),
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              CupertinoDialogAction(
                child: const Text('Cancel'),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
    );
  }

  void _showSuccessDialog(BuildContext context, String message) {
    showCupertinoDialog(
      context: context,
      builder:
          (context) => CupertinoAlertDialog(
            title: const Text('Success'),
            content: Text(message),
            actions: [
              CupertinoDialogAction(
                child: const Text('OK'),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
    );
  }

  void _showErrorDialog(BuildContext context, String message) {
    showCupertinoDialog(
      context: context,
      builder:
          (context) => CupertinoAlertDialog(
            title: const Text('Error'),
            content: Text(message),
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
