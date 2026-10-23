import 'package:hive_ce/hive.dart';

part 'content_item.g.dart';

/// Beginner-friendliness level a filed video is tagged with. Simple and
/// coarse on purpose — matches how a beginner would actually describe a
/// video, not a formal curriculum grade.
@HiveType(typeId: 7)
enum ContentLevel {
  @HiveField(0)
  beginner,
  @HiveField(1)
  intermediate,
}

/// A video the user has pasted a link for and filed against a skill node.
/// Stored in the `contentItems` Hive box.
///
/// Never created with an invented URL (see CLAUDE.md) — every one of
/// these was pasted in by a real person, in the app, on their own device.
@HiveType(typeId: 6)
class ContentItem extends HiveObject {
  ContentItem({
    required this.id,
    required this.videoId,
    required this.nodeId,
    required this.level,
    required this.harpKey,
    required this.addedAt,
    this.title,
    this.channelName,
    this.thumbnailUrl,
    this.checklistAnswers = const {},
  });

  @HiveField(0)
  String id;

  /// The bare YouTube video id (e.g. "dQw4w9WgXcQ"), not a full URL —
  /// playback and the "open in YouTube app" fallback both build their own
  /// URL from this when needed.
  @HiveField(1)
  String videoId;

  @HiveField(2)
  String nodeId;

  @HiveField(3)
  ContentLevel level;

  /// Which harp key this video is for (see `harp_config.dart`). Only "C"
  /// exists today; stored as a string for the same reason as
  /// `AppSettings.harpKey`.
  @HiveField(4)
  String harpKey;

  @HiveField(5)
  DateTime addedAt;

  /// Metadata fetched via YouTube's oEmbed endpoint when the video was
  /// added. Null if the fetch failed or wasn't attempted (the title/
  /// channel/thumbnail are a convenience for display, not required).
  @HiveField(6)
  String? title;

  @HiveField(7)
  String? channelName;

  @HiveField(8)
  String? thumbnailUrl;

  /// The user's yes/no answers to the beginner vetting checklist at the
  /// time this was filed, keyed by question id (see
  /// `vetting_checklist.dart`). Advisory only — never blocks saving.
  @HiveField(9)
  Map<String, bool> checklistAnswers;
}
