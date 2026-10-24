import 'package:hive_ce/hive.dart';

part 'progress_note.g.dart';

/// One freeform practice note the player wrote after a session, with a
/// quick 1-5 self-rating. Stored in the `progressNotes` Hive box. Listed
/// both per-node (on that node's detail screen) and all together (on the
/// overall notes screen).
@HiveType(typeId: 3)
class ProgressNote extends HiveObject {
  ProgressNote({
    required this.id,
    required this.nodeId,
    required this.timestamp,
    required this.text,
    required this.rating,
  });

  @HiveField(0)
  String id;

  @HiveField(1)
  String nodeId;

  @HiveField(2)
  DateTime timestamp;

  @HiveField(3)
  String text;

  /// Self-rating for the session, 1 (rough) to 5 (nailed it).
  @HiveField(4)
  int rating;

  /// A fresh copy with the given fields replaced — see
  /// `AppSettings.copyWith` for why this matters for Riverpod state.
  ProgressNote copyWith({String? text, int? rating}) {
    return ProgressNote(
      id: id,
      nodeId: nodeId,
      timestamp: timestamp,
      text: text ?? this.text,
      rating: rating ?? this.rating,
    );
  }
}
