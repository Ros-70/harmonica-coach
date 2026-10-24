import 'package:flutter_test/flutter_test.dart';
import 'package:harmonica_coach/data/content/skill_nodes_content.dart';
import 'package:harmonica_coach/data/models/skill_node_progress.dart';
import 'package:harmonica_coach/services/scheduling_service.dart';

SkillNodeProgress _progress(String nodeId, SkillNodeStatus status) =>
    SkillNodeProgress(nodeId: nodeId, status: status);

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
      expect(suggestion!.message, contains('completed every node'));
    });
  });
}
