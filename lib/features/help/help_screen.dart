import 'package:flutter/material.dart';

import '../../data/content/help_content.dart';

/// A detailed, plain-language guide to *using the app* — every screen,
/// the Practice/Test mode distinction, permissions, and troubleshooting
/// — as opposed to the skill tree (how to play) or the care guide (how
/// to look after the instrument). Collapsible sections, since this list
/// is longer than the care guide's, so the screen isn't one long scroll.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help')),
      body: SafeArea(
        top: false,
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: helpTopics.length,
          itemBuilder: (context, index) {
            final topic = helpTopics[index];
            return ExpansionTile(
              title: Text(
                topic.title,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(topic.body, style: Theme.of(context).textTheme.bodyLarge),
              ],
            );
          },
        ),
      ),
    );
  }
}
