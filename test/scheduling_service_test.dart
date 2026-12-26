import 'package:flutter_test/flutter_test.dart';
import 'package:harmonica_coach/data/content/skill_nodes_content.dart';
import 'package:harmonica_coach/data/models/skill_node_progress.dart';
import 'package:harmonica_coach/data/models/test_attempt.dart';
import 'package:harmonica_coach/services/scheduling_service.dart';

SkillNodeProgress _progress(String nodeId, SkillNodeStatus status) =>
    SkillNodeProgress(nodeId: nodeId, status: status);

TestAttempt _attempt(
  String nodeId,
  int scorePercentish, {
  DateTime? timestamp,
  bool withMiss = false,
}) {
  // scorePercentish only needs to land roughly where the caller wants —
  // it's built from a simple correct/incorrect pattern across 5 notes.
  final correctCount = (scorePercentish / 20).round().clamp(0, 5);
  return TestAttempt(
    id: '$nodeId-${timestamp ?? DateTime.now()}',
    nodeId: nodeId,
    timestamp: timestamp ?? DateTime.now(),
    results: [
      for (var i = 0; i < 5; i++)
        TestNoteResult(
          hole: i + 1,
          breath: 'blow',
          bendSemitones: 0,
          heard: true,
          cents: 0,
          correct: withMiss ? i != 0 && i < correctCount : i < correctCount,
        ),
    ],
  );
}

void main() {
  group('suggestNextPractice', () {
    test('suggests the first node when nothing has started', () {
      final all = skillNodes
          .map(
            (n) => _progress(
              n.id,
              n.prerequisiteId == null
                  ? SkillNodeStatus.available
                  : SkillNodeStatus.locked,
            ),
          )
          .toList();

      final suggestion = suggestNextPractice(all);

      expect(suggestion, isNotNull);
      expect(suggestion!.nodeId, 'orientation');
    });

    test(
      'suggests the earliest not-completed node, skipping completed ones',
      () {
        final all = [
          _progress('orientation', SkillNodeStatus.completed),
          _progress('clean-single-notes', SkillNodeStatus.inProgress),
          _progress('simple-melodies', SkillNodeStatus.locked),
          _progress('tongue-blocking', SkillNodeStatus.locked),
          _progress('bending', SkillNodeStatus.locked),
          _progress('positions-improvisation', SkillNodeStatus.locked),
        ];

        final suggestion = suggestNextPractice(all);

        expect(suggestion!.nodeId, 'clean-single-notes');
      },
    );

    test('congratulates and still returns a suggestion when everything is complete', () {
      final all = skillNodes
          .map((n) => _progress(n.id, SkillNodeStatus.completed))
          .toList();

      final suggestion = suggestNextPractice(all);

      expect(suggestion, isNotNull);
      expect(suggestion!.message, contains('completed every topic'));
    });
  });

  group(
    'suggestNextPractice — adaptive rule (v0.4, once test history exists)',
    () {
      test('an unlocked node with a weak recent score outranks a never-tested earlier node', () {
        final all = [
          _progress('orientation', SkillNodeStatus.completed),
          _progress('clean-single-notes', SkillNodeStatus.inProgress),
          _progress('simple-melodies', SkillNodeStatus.available),
          _progress('tongue-blocking', SkillNodeStatus.locked),
          _progress('bending', SkillNodeStatus.locked),
          _progress('positions-improvisation', SkillNodeStatus.locked),
        ];
        // clean-single-notes scored a perfect 100 just now; simple-melodies
        // has never been tested, so it should still win (due score 100 for
        // "never tested" beats a freshly-aced node's due score near 0).
        final attempts = [_attempt('clean-single-notes', 100)];

        final suggestion = suggestNextPractice(all, allTestAttempts: attempts);

        expect(suggestion!.nodeId, 'simple-melodies');
      });

      test(
        'a stale good score becomes more due than a very recent good score',
        () {
          final all = [
            _progress('orientation', SkillNodeStatus.completed),
            _progress('clean-single-notes', SkillNodeStatus.available),
            _progress('simple-melodies', SkillNodeStatus.available),
            _progress('tongue-blocking', SkillNodeStatus.locked),
            _progress('bending', SkillNodeStatus.locked),
            _progress('positions-improvisation', SkillNodeStatus.locked),
          ];
          final attempts = [
            _attempt(
              'clean-single-notes',
              100,
              timestamp: DateTime.now().subtract(const Duration(days: 30)),
            ),
            _attempt('simple-melodies', 100, timestamp: DateTime.now()),
          ];

          final suggestion = suggestNextPractice(
            all,
            allTestAttempts: attempts,
          );

          expect(suggestion!.nodeId, 'clean-single-notes');
        },
      );

      test('ignores v1.0 bending tests, whose targets were wrong', () {
        final all = [
          for (final n in skillNodes)
            _progress(
              n.id,
              n.id == 'bending' || n.id == 'positions-improvisation'
                  ? SkillNodeStatus.available
                  : SkillNodeStatus.completed,
            ),
        ];
        TestAttempt bendTest(int version) => TestAttempt(
          id: 'v$version',
          nodeId: 'bending',
          timestamp: DateTime.now(),
          scoringVersion: version,
          results: [
            TestNoteResult(
              hole: 3,
              breath: 'draw',
              bendSemitones: 1,
              heard: true,
              cents: 90,
              correct: false,
            ),
          ],
        );

        final old = suggestNextPractice(all, allTestAttempts: [bendTest(1)]);
        expect(old!.message, isNot(contains('needed the most work')));

        final current = suggestNextPractice(
          all.where((p) => p.nodeId != 'positions-improvisation').toList(),
          allTestAttempts: [bendTest(currentTestScoringVersion)],
        );
        expect(
          current!.message,
          contains('hole 3 draw, bent ½ step, needed the most work'),
        );
      });

      test('names the weakest missed note from the latest attempt', () {
        final all = [
          _progress('orientation', SkillNodeStatus.completed),
          _progress('clean-single-notes', SkillNodeStatus.available),
          _progress('simple-melodies', SkillNodeStatus.locked),
          _progress('tongue-blocking', SkillNodeStatus.locked),
          _progress('bending', SkillNodeStatus.locked),
          _progress('positions-improvisation', SkillNodeStatus.locked),
        ];
        final attempts = [_attempt('clean-single-notes', 80, withMiss: true)];

        final suggestion = suggestNextPractice(all, allTestAttempts: attempts);

        expect(suggestion!.message, contains('hole 1 blow'));
      });
    },
  );
}
