import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/models/progress_note.dart';

/// Freeform text + a quick 1-5 self-rating, logged after a practice
/// session (per the build brief's "progress notes" feature). Pass
/// [existingNote] to edit a note already saved instead of creating a new
/// one — the sheet pre-fills its text/rating and saves over it.
Future<void> showAddNoteSheet(
  BuildContext context,
  WidgetRef ref,
  String nodeId, {
  ProgressNote? existingNote,
}) {
  final controller = TextEditingController(text: existingNote?.text ?? '');
  int rating = existingNote?.rating ?? 3;

  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) {
      return SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            0,
            20,
            20 + MediaQuery.of(context).viewInsets.bottom,
          ),
          child: StatefulBuilder(
            builder: (context, setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    existingNote == null
                        ? 'How did that practice session go?'
                        : 'Edit this note',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: controller,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      hintText: 'Anything you noticed — what felt easy, what felt hard...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Self-rating: $rating / 5',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  Slider(
                    value: rating.toDouble(),
                    min: 1,
                    max: 5,
                    divisions: 4,
                    label: '$rating',
                    onChanged: (value) =>
                        setState(() => rating = value.round()),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        if (existingNote != null) {
                          ref
                              .read(notesProvider.notifier)
                              .editNote(
                                existingNote,
                                text: controller.text.trim(),
                                rating: rating,
                              );
                        } else {
                          ref
                              .read(notesProvider.notifier)
                              .addNote(
                                nodeId: nodeId,
                                text: controller.text.trim(),
                                rating: rating,
                              );
                        }
                        Navigator.of(context).pop();
                      },
                      child: Text(
                        existingNote == null ? 'Save note' : 'Save changes',
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      );
    },
  );
}
