import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/providers.dart';
import '../../../data/content/skill_nodes_content.dart';
import '../../../data/models/progress_note.dart';
import '../add_note_sheet.dart';

/// One practice note, with edit/delete — shown both on a node's own page
/// and on the all-notes library screen (which also shows which node each
/// note belongs to, via [showNodeTitle]).
class NoteListTile extends ConsumerWidget {
  const NoteListTile({
    super.key,
    required this.note,
    this.showNodeTitle = false,
  });

  final ProgressNote note;
  final bool showNodeTitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nodeTitle = showNodeTitle ? skillNodeById(note.nodeId).title : null;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(child: Text('${note.rating}')),
      title: Text(note.text.isEmpty ? '(no text)' : note.text),
      subtitle: Text(
        [
          ?nodeTitle,
          DateFormat.yMMMd().add_jm().format(note.timestamp),
        ].join(' · '),
      ),
      trailing: PopupMenuButton<String>(
        onSelected: (value) {
          if (value == 'edit') {
            showAddNoteSheet(context, ref, note.nodeId, existingNote: note);
          } else if (value == 'delete') {
            _confirmDelete(context, ref, note);
          }
        },
        itemBuilder: (context) => const [
          PopupMenuItem(value: 'edit', child: Text('Edit')),
          PopupMenuItem(value: 'delete', child: Text('Delete')),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    ProgressNote note,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this note?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(notesProvider.notifier).deleteNote(note);
    }
  }
}
