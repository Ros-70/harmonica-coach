import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

/// What comes back from fetching a video's public metadata.
class FetchedVideoInfo {
  const FetchedVideoInfo({
    required this.videoId,
    this.title,
    this.channelName,
    this.thumbnailUrl,
  });

  final String videoId;
  final String? title;
  final String? channelName;
  final String? thumbnailUrl;
}

/// The reusable "paste a link, check it, file it" pipeline (build brief,
/// v0.2): this class is the "check" step — pulling a video's public
/// title/channel/thumbnail via YouTube's oEmbed endpoint. It knows
/// nothing about skill nodes or Hive; the "file" step is
/// `ProgressRepository.addContentItem` and "paste" is just a text field
/// in the UI. Kept separate like this so a later, optional auto-suggest
/// feature (out of scope for now) could feed this same `fetchInfo` a
/// candidate URL instead of a person pasting one, without duplicating any
/// of this logic.
///
/// This is one of exactly two places in the whole app that touch the
/// network (see CLAUDE.md) — and only when the user taps "fetch".
class IngestionService {
  /// Extracts a bare YouTube video id from whatever the user pasted:
  /// a full watch URL, a youtu.be short link, a Shorts link, or (if
  /// they're technical enough to do this) a bare id already. Returns
  /// null if nothing recognisable was found.
  String? extractVideoId(String pastedInput) {
    final input = pastedInput.trim();
    if (input.isEmpty) return null;

    // Bare id: YouTube ids are 11 chars of [A-Za-z0-9_-].
    if (RegExp(r'^[\w-]{11}$').hasMatch(input)) return input;

    final uri = Uri.tryParse(input);
    if (uri == null) return null;

    if (uri.host.contains('youtu.be')) {
      final segments = uri.pathSegments;
      return segments.isNotEmpty ? segments.first : null;
    }

    if (uri.host.contains('youtube.com')) {
      final vParam = uri.queryParameters['v'];
      if (vParam != null && vParam.isNotEmpty) return vParam;

      final segments = uri.pathSegments;
      final shortsIndex = segments.indexOf('shorts');
      if (shortsIndex != -1 && segments.length > shortsIndex + 1) {
        return segments[shortsIndex + 1];
      }
      final embedIndex = segments.indexOf('embed');
      if (embedIndex != -1 && segments.length > embedIndex + 1) {
        return segments[embedIndex + 1];
      }
    }

    return null;
  }

  /// Fetches title/channel/thumbnail for [videoId] via YouTube's public
  /// oEmbed endpoint (no API key needed). Returns null on any failure
  /// (no internet, video not found, unexpected response) — callers
  /// should let filing continue without metadata rather than block on it.
  Future<FetchedVideoInfo?> fetchInfo(String videoId) async {
    final watchUrl = 'https://www.youtube.com/watch?v=$videoId';
    final oEmbedUrl = Uri.https('www.youtube.com', '/oembed', {
      'url': watchUrl,
      'format': 'json',
    });

    try {
      final response = await http
          .get(oEmbedUrl)
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) return null;
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return FetchedVideoInfo(
        videoId: videoId,
        title: json['title'] as String?,
        channelName: json['author_name'] as String?,
        thumbnailUrl: json['thumbnail_url'] as String?,
      );
    } on SocketException {
      return null; // No internet connection.
    } catch (_) {
      return null; // Any other fetch/parse failure — fail soft.
    }
  }
}
