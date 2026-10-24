import 'package:flutter/material.dart';

import '../../data/content/glossary_content.dart';

/// Shows one glossary entry's definition in a bottom sheet. Used both from
/// lesson text (tapping a linked term) and from the Glossary screen itself.
Future<void> showGlossaryEntry(BuildContext context, String key) {
  final entry = glossaryEntries.firstWhere(
    (e) => e.key == key,
    orElse: () => GlossaryEntry(
      key: key,
      term: key,
      definition: 'No definition found for "$key".',
    ),
  );
  return showModalBottomSheet(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(entry.term, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            Text(
              entry.definition,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    ),
  );
}
