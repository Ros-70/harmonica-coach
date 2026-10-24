import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import 'widgets/video_item_tile.dart';

/// Every filed video in one place — across all skill-tree nodes — rather
/// than only reachable from the node you filed it under. Mirrors the
/// standalone Notes screen's "everything in one list" pattern.
class VideoLibraryScreen extends ConsumerWidget {
  const VideoLibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(allContentItemsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Video library')),
      body: SafeArea(
        top: false,
        child: items.isEmpty
            ? const Center(
                child: Text(
                  'No videos filed yet. Add one from any skill-tree node\'s page.',
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: items.length,
                itemBuilder: (context, index) =>
                    VideoItemTile(item: items[index], showNodeTitle: true),
              ),
      ),
    );
  }
}
