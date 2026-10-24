import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../../data/models/content_item.dart';

/// Embedded playback for a YouTube video (never downloads or re-hosts
/// anything — see CLAUDE.md), with a fallback to open it in the YouTube
/// app if embedded playback fails. For a non-YouTube [ContentItem]
/// (`isExternalLink`), there's no generic way to embed arbitrary video
/// sites, so this just offers to open the link in whatever app/browser
/// handles it instead.
class VideoPlayerScreen extends StatefulWidget {
  const VideoPlayerScreen({super.key, required this.item});

  final ContentItem item;

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  YoutubePlayerController? _controller;

  @override
  void initState() {
    super.initState();
    if (!widget.item.isExternalLink) {
      _controller = YoutubePlayerController.fromVideoId(
        videoId: widget.item.videoId!,
        autoPlay: false,
      );
    }
  }

  @override
  void dispose() {
    _controller?.close();
    super.dispose();
  }

  Future<void> _openLink() async {
    final url = widget.item.isExternalLink
        ? widget.item.externalUrl!
        : 'https://www.youtube.com/watch?v=${widget.item.videoId}';
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return Scaffold(
      appBar: AppBar(title: Text(item.title ?? 'Video')),
      body: SafeArea(
        top: false,
        child: ListView(
          children: [
            if (_controller != null)
              YoutubePlayer(controller: _controller!)
            else
              Padding(
                padding: const EdgeInsets.all(24),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const Icon(Icons.link, size: 40),
                        const SizedBox(height: 12),
                        const Text(
                          "This isn't a YouTube link, so it can't play embedded here. "
                          'Open it in whatever app or browser handles it instead:',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: _openLink,
                          icon: const Icon(Icons.open_in_new),
                          label: const Text('Open link'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (item.title != null)
                    Text(
                      item.title!,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  if (item.channelName != null) Text(item.channelName!),
                  if (item.note.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      item.note,
                      style: const TextStyle(fontStyle: FontStyle.italic),
                    ),
                  ],
                  if (_controller != null) ...[
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _openLink,
                      icon: const Icon(Icons.open_in_new),
                      label: const Text(
                        "Playback not working? Open in YouTube app",
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
