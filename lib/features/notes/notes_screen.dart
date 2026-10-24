import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import 'widgets/note_list_tile.dart';

/// All progress notes, across every node, newest first.
class NotesScreen extends ConsumerWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref.watch(notesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('All practice notes')),
      body: SafeArea(
        top: false,
        child: notes.isEmpty
            ? const Center(
                child: Text(
                  "No notes yet. Add one from any skill-tree node's page.",
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: notes.length,
                itemBuilder: (context, index) => Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: NoteListTile(
                      note: notes[index],
                      showNodeTitle: true,
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
