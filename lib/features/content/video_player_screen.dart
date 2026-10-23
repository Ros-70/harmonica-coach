import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../../data/models/content_item.dart';

/// Embedded playback (never downloads or re-hosts anything — see
/// CLAUDE.md), with a fallback to open the video in the YouTube app if
/// embedded playback fails (e.g. the uploader disabled embedding).
class VideoPlayerScreen extends StatefulWidget {
  const VideoPlayerScreen({super.key, required this.item});

  final ContentItem item;

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late final YoutubePlayerController _controller = YoutubePlayerController.fromVideoId(
    videoId: widget.item.videoId,
    autoPlay: false,
  );

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  Future<void> _openInYoutubeApp() async {
    final uri = Uri.parse('https://www.youtube.com/watch?v=${widget.item.videoId}');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.item.title ?? 'Video')),
      body: ListView(
        children: [
          YoutubePlayer(controller: _controller),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.item.title != null) Text(widget.item.title!, style: Theme.of(context).textTheme.titleMedium),
                if (widget.item.channelName != null) Text(widget.item.channelName!),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: _openInYoutubeApp,
                  icon: const Icon(Icons.open_in_new),
                  label: const Text("Playback not working? Open in YouTube app"),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
