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
    required this.nodeId,
    required this.level,
    required this.harpKey,
    required this.addedAt,
    this.videoId,
    this.externalUrl,
    this.title,
    this.channelName,
    this.thumbnailUrl,
    this.checklistAnswers = const {},
    this.note = '',
  }) : assert(
         (videoId != null) ^ (externalUrl != null),
         'exactly one of videoId (a YouTube video) or externalUrl (any other link) must be set',
       );

  @HiveField(0)
  String id;

  /// The bare YouTube video id (e.g. "dQw4w9WgXcQ"), not a full URL —
  /// playback and the "open in YouTube app" fallback both build their own
  /// URL from this when needed. Null for a non-YouTube [externalUrl] item.
  @HiveField(1)
  String? videoId;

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

  /// A short freeform note the user wrote about this video (e.g. "watch
  /// this one again before bending practice"). Shown in italics below
  /// the video wherever it's listed. Empty string, not null, when unset.
  @HiveField(10)
  String note;

  /// A link to a video from anywhere other than YouTube (no oEmbed-style
  /// metadata fetch is attempted for these — the user types the title
  /// themselves). Playback opens this link in the browser/app that
  /// handles it; nothing is embedded or re-hosted. Exactly one of this
  /// and [videoId] is set.
  @HiveField(11)
  String? externalUrl;

  bool get isExternalLink => externalUrl != null;

  /// A fresh copy with the given fields replaced — see
  /// `AppSettings.copyWith` for why this matters for Riverpod state.
  ContentItem copyWith({String? note, ContentLevel? level}) {
    return ContentItem(
      id: id,
      nodeId: nodeId,
      level: level ?? this.level,
      harpKey: harpKey,
      addedAt: addedAt,
      videoId: videoId,
      externalUrl: externalUrl,
      title: title,
      channelName: channelName,
      thumbnailUrl: thumbnailUrl,
      checklistAnswers: checklistAnswers,
      note: note ?? this.note,
    );
  }
}
