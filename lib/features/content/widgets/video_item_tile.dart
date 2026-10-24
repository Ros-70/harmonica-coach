import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../data/content/skill_nodes_content.dart';
import '../../../data/models/content_item.dart';
import '../video_player_screen.dart';

/// One filed video, shown consistently wherever videos are listed (a
/// node's own page, and the all-videos library screen): title/thumbnail
/// or a generic icon for a non-YouTube link, the user's note in italics
/// underneath if they wrote one, and an edit/delete menu.
class VideoItemTile extends ConsumerWidget {
  const VideoItemTile({
    super.key,
    required this.item,
    this.showNodeTitle = false,
  });

  final ContentItem item;

  /// Shows which skill-tree node this is filed under — on by default on
  /// the library screen, off on a node's own page (redundant there).
  final bool showNodeTitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nodeTitle = showNodeTitle ? skillNodeById(item.nodeId).title : null;

    return Card(
      child: ListTile(
        leading: item.thumbnailUrl != null
            ? Image.network(
                item.thumbnailUrl!,
                width: 56,
                errorBuilder: (_, _, _) => const Icon(Icons.movie),
              )
            : Icon(item.isExternalLink ? Icons.link : Icons.movie),
        title: Text(item.title ?? item.externalUrl ?? '(no title)'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (nodeTitle != null) Text(nodeTitle),
            Text(item.channelName ?? item.level.name),
            if (item.note.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  item.note,
                  style: const TextStyle(fontStyle: FontStyle.italic),
                ),
              ),
          ],
        ),
        isThreeLine: item.note.isNotEmpty || nodeTitle != null,
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') {
              _editNote(context, ref, item);
            } else if (value == 'delete') {
              _confirmDelete(context, ref, item);
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(value: 'edit', child: Text('Edit note')),
            PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
        ),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => VideoPlayerScreen(item: item)),
        ),
      ),
    );
  }

  Future<void> _editNote(
    BuildContext context,
    WidgetRef ref,
    ContentItem item,
  ) async {
    final controller = TextEditingController(text: item.note);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Note for this video'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'e.g. "Watch again before bending practice"',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result != null) {
      await ref
          .read(contentLibraryProvider.notifier)
          .editItem(item, note: result);
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    ContentItem item,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove this video?'),
        content: Text(
          'This only removes it from your library — it was never uploaded anywhere, so nothing else is affected.\n\n"${item.title ?? item.externalUrl ?? ''}"',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(contentLibraryProvider.notifier).deleteItem(item);
    }
  }
}
