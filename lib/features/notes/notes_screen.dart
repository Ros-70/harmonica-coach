import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/providers.dart';
import '../../data/content/skill_nodes_content.dart';

/// All progress notes, across every node, newest first.
class NotesScreen extends ConsumerWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref.watch(notesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('All practice notes')),
      body: notes.isEmpty
          ? const Center(child: Text("No notes yet. Add one from any skill-tree node's page."))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: notes.length,
              itemBuilder: (context, index) {
                final note = notes[index];
                final node = skillNodes.where((n) => n.id == note.nodeId).firstOrNull;
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(child: Text('${note.rating}')),
                    title: Text(note.text.isEmpty ? '(no text)' : note.text),
                    subtitle: Text('${node?.title ?? note.nodeId} · ${DateFormat.yMMMd().add_jm().format(note.timestamp)}'),
                  ),
                );
              },
            ),
    );
  }
}
