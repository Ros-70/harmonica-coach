import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../data/models/test_attempt.dart';

/// One past test attempt, shown newest-first on a node's page — the
/// "test history" the build brief's v0.4 phase asks for.
class TestHistoryTile extends StatelessWidget {
  const TestHistoryTile({super.key, required this.attempt});

  final TestAttempt attempt;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final correctCount = attempt.results.where((r) => r.correct).length;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: colors.secondaryContainer,
        child: Text(
          attempt.hasWrongBendTargets ? '–' : '${attempt.scorePercent}',
        ),
      ),
      title: Text(
        attempt.hasWrongBendTargets
            ? 'Not counted — this test asked for the wrong bend depth'
            : '$correctCount of ${attempt.results.length} notes correct',
      ),
      subtitle: Text(DateFormat.yMMMd().add_jm().format(attempt.timestamp)),
    );
  }
}
