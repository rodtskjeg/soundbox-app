import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/sound_repository.dart';
import '../theme.dart';
import '../widgets/controls.dart';
import '../widgets/cover.dart';
import '../widgets/glass.dart';
import '../widgets/now_playing.dart';
import 'collection_screen.dart';
import 'cover_screen.dart';
import 'settings_screen.dart';

class CollectionsScreen extends StatefulWidget {
  const CollectionsScreen({super.key});

  @override
  State<CollectionsScreen> createState() => _CollectionsScreenState();
}

class _CollectionsScreenState extends State<CollectionsScreen> {
  late final SoundRepository _repository = context.read();
  late final Stream<List<CollectionSummary>> _collections = _repository
      .watchCollections();

  /// Shown right after a drag, until the database reports the new order.
  /// Without it the card would jump back for a moment.
  List<CollectionSummary>? _reordered;

  Future<void> _create() async {
    final id = await Navigator.push(
      context,
      MaterialPageRoute<int>(builder: (_) => const CoverScreen()),
    );
    if (id != null && mounted) _open(id);
  }

  void _open(int id) => Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => CollectionScreen(id)),
  );

  Future<void> _move(List<CollectionSummary> items, int from, int to) async {
    final next = [...items];
    next.insert(to, next.removeAt(from));
    setState(() => _reordered = next);
    await _repository.reorderCollections([
      for (final item in next) item.collection.id,
    ]);
    if (mounted) setState(() => _reordered = null);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: AppBackground(
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: maxContentWidth),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(pagePadding, 8, 4, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: const FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text('SoundBox', style: AppText.title),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Settings',
                        icon: const Icon(Icons.tune_rounded),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => const SettingsScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: StreamBuilder(
                    stream: _collections,
                    builder: (context, snapshot) {
                      final items = _reordered ?? snapshot.data;
                      if (items == null) return const SizedBox.shrink();
                      if (items.isEmpty) return const _FirstStart();
                      return ReorderableListView.builder(
                        padding: const EdgeInsets.fromLTRB(
                          pagePadding,
                          8,
                          pagePadding,
                          8,
                        ),
                        itemCount: items.length,
                        onReorderItem: (from, to) => _move(items, from, to),
                        proxyDecorator: (child, _, _) => Material(
                          type: MaterialType.transparency,
                          child: child,
                        ),
                        itemBuilder: (context, index) => _CollectionCard(
                          items[index],
                          key: ValueKey(items[index].collection.id),
                          onTap: () => _open(items[index].collection.id),
                        ),
                      );
                    },
                  ),
                ),
                const NowPlayingBar(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    pagePadding,
                    8,
                    pagePadding,
                    16,
                  ),
                  child: AppButton(
                    'New collection',
                    icon: Icons.add_rounded,
                    onPressed: _create,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _CollectionCard extends StatelessWidget {
  const _CollectionCard(this.item, {super.key, required this.onTap});

  final CollectionSummary item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Semantics(
      button: true,
      child: Glass(
        color: AppColors.onAccent,
        child: Stack(
          children: [
            Positioned.fill(child: CoverImage.of(context, item.collection)),
            const Positioned.fill(child: CoverFade()),
            InkWell(
              onTap: onTap,
              child: Container(
                constraints: const BoxConstraints(minHeight: 142),
                alignment: Alignment.bottomLeft,
                padding: const EdgeInsets.fromLTRB(14, 40, 14, 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.collection.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.cardTitle.copyWith(
                        color: AppColors.onColor,
                      ),
                    ),
                    Text(
                      item.soundCount == 1
                          ? '1 sound'
                          : '${item.soundCount} sounds',
                      style: AppText.small.copyWith(color: AppColors.onColor),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _FirstStart extends StatelessWidget {
  const _FirstStart();

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(pagePadding),
    children: [
      const SizedBox(
        height: 200,
        child: Glass(child: CoverImage.scene('forest')),
      ),
      const SizedBox(height: 24),
      const Text('Make your first collection', style: AppText.heading),
      const SizedBox(height: 4),
      Text(
        'A collection holds the sounds for one place or scene in your game, '
        'like a tavern or a boss fight.',
        style: AppText.body.copyWith(color: context.colors.muted),
      ),
    ],
  );
}
