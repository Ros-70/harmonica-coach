import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';

/// A small, dismissible card shown the first time the player lands on a
/// node — passive onboarding, not a blocking pop-up (per the build
/// brief). Once dismissed it never reappears for that node.
class TipBanner extends ConsumerWidget {
  const TipBanner({super.key, required this.nodeId, required this.message});

  final String nodeId;
  final String message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dismissed = ref.watch(dismissedTipsProvider).contains(nodeId);
    if (dismissed) return const SizedBox.shrink();

    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.secondaryContainer,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.lightbulb_outline, color: colors.onSecondaryContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: colors.onSecondaryContainer),
              ),
            ),
            IconButton(
              icon: Icon(
                Icons.close,
                color: colors.onSecondaryContainer,
                size: 18,
              ),
              tooltip: 'Dismiss',
              onPressed: () =>
                  ref.read(dismissedTipsProvider.notifier).dismiss(nodeId),
            ),
          ],
        ),
      ),
    );
  }
}
