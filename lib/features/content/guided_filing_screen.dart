import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../app/providers.dart';
import '../../data/content/skill_nodes_content.dart';
import '../../data/content/vetting_checklist.dart';
import '../../data/models/content_item.dart';
import '../../services/ingestion_service.dart';

const _uuid = Uuid();

/// The "paste a link → check it → file it" screen (build brief, v0.2).
/// [initialNodeId], when given, pre-selects that node (used by the
/// "add a video for this" slot on a node's own page).
///
/// Handles two kinds of link: a YouTube link, where title/channel/
/// thumbnail are fetched automatically via oEmbed, and any other video
/// link (Vimeo, a teacher's own site, etc.), where there's no generic
/// way to fetch that metadata — the user types a title themselves, and
/// playback opens the link in whatever app/browser handles it, rather
/// than embedding it.
class GuidedFilingScreen extends ConsumerStatefulWidget {
  const GuidedFilingScreen({super.key, this.initialNodeId});

  final String? initialNodeId;

  @override
  ConsumerState<GuidedFilingScreen> createState() => _GuidedFilingScreenState();
}

class _GuidedFilingScreenState extends ConsumerState<GuidedFilingScreen> {
  final _linkController = TextEditingController();
  final _externalTitleController = TextEditingController();
  final _noteController = TextEditingController();
  bool _fetching = false;
  String? _fetchError;
  FetchedVideoInfo? _fetchedYoutube;
  String? _youtubeIdWithoutMetadata; // parsed as YouTube, but the fetch failed/was skipped
  String? _externalUrl; // set when the link parses as a URL but isn't YouTube

  late String _selectedNodeId = widget.initialNodeId ?? skillNodes.first.id;
  ContentLevel _selectedLevel = ContentLevel.beginner;
  final Map<String, bool> _checklistAnswers = {};

  @override
  void dispose() {
    _linkController.dispose();
    _externalTitleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  bool get _hasAVideoToFile =>
      _fetchedYoutube != null ||
      _youtubeIdWithoutMetadata != null ||
      _externalUrl != null;

  Future<void> _fetch() async {
    final input = _linkController.text.trim();
    final ingestion = ref.read(ingestionServiceProvider);
    final videoId = ingestion.extractVideoId(input);

    setState(() {
      _fetchedYoutube = null;
      _youtubeIdWithoutMetadata = null;
      _externalUrl = null;
      _fetchError = null;
    });

    if (videoId != null) {
      setState(() => _fetching = true);
      final info = await ingestion.fetchInfo(videoId);
      setState(() {
        _fetching = false;
        if (info != null) {
          _fetchedYoutube = info;
        } else {
          _youtubeIdWithoutMetadata = videoId;
          _fetchError =
              "Couldn't fetch the video's details (check your internet connection). "
              "You can still file it by hole/breath — just without a title or thumbnail.";
        }
      });
      return;
    }

    // Not a YouTube link — accept it as a generic external link if it at
    // least looks like a real URL, since there's no generic way to fetch
    // a title/thumbnail from an arbitrary site without an API key.
    final uri = Uri.tryParse(input);
    if (uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty) {
      setState(() => _externalUrl = input);
    } else {
      setState(() => _fetchError = "That doesn't look like a link.");
    }
  }

  Future<void> _save() async {
    final ContentItem item;
    if (_fetchedYoutube != null || _youtubeIdWithoutMetadata != null) {
      final videoId = _fetchedYoutube?.videoId ?? _youtubeIdWithoutMetadata!;
      item = ContentItem(
        id: _uuid.v4(),
        videoId: videoId,
        nodeId: _selectedNodeId,
        level: _selectedLevel,
        harpKey: 'C',
        addedAt: DateTime.now(),
        title: _fetchedYoutube?.title,
        channelName: _fetchedYoutube?.channelName,
        thumbnailUrl: _fetchedYoutube?.thumbnailUrl,
        checklistAnswers: Map.of(_checklistAnswers),
        note: _noteController.text.trim(),
      );
    } else if (_externalUrl != null) {
      item = ContentItem(
        id: _uuid.v4(),
        externalUrl: _externalUrl,
        nodeId: _selectedNodeId,
        level: _selectedLevel,
        harpKey: 'C',
        addedAt: DateTime.now(),
        title: _externalTitleController.text.trim().isEmpty
            ? null
            : _externalTitleController.text.trim(),
        checklistAnswers: Map.of(_checklistAnswers),
        note: _noteController.text.trim(),
      );
    } else {
      return;
    }

    await ref.read(contentLibraryProvider.notifier).addItem(item);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add a video')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Paste a video link below — YouTube or anywhere else. '
              "Harmonica Coach never adds videos on its own — you decide "
              'what goes in, and it stays on this phone.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _linkController,
              decoration: const InputDecoration(
                labelText: 'Video link',
                hintText: 'https://...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _fetching ? null : _fetch,
                icon: _fetching
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.download_outlined),
                label: Text(_fetching ? 'Fetching...' : 'Check link'),
              ),
            ),
            if (_fetchError != null) ...[
              const SizedBox(height: 8),
              Text(
                _fetchError!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            if (_fetchedYoutube != null) ...[
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  leading: _fetchedYoutube!.thumbnailUrl != null
                      ? Image.network(
                          _fetchedYoutube!.thumbnailUrl!,
                          width: 64,
                          errorBuilder: (_, _, _) => const Icon(Icons.movie),
                        )
                      : const Icon(Icons.movie),
                  title: Text(_fetchedYoutube!.title ?? '(no title)'),
                  subtitle: Text(_fetchedYoutube!.channelName ?? ''),
                ),
              ),
            ],
            if (_externalUrl != null) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.link),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _externalUrl!,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Not a YouTube link, so there's no automatic title/thumbnail — type one yourself. "
                        'This will open in whichever app or browser handles the link, rather than playing embedded.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _externalTitleController,
                        decoration: const InputDecoration(
                          labelText: 'Title',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            if (_hasAVideoToFile) ...[
              const Divider(height: 32),
              Text(
                'File it under',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _selectedNodeId,
                decoration: const InputDecoration(
                  labelText: 'Skill node',
                  border: OutlineInputBorder(),
                ),
                items: skillNodes
                    .map(
                      (n) =>
                          DropdownMenuItem(value: n.id, child: Text(n.title)),
                    )
                    .toList(),
                onChanged: (value) =>
                    setState(() => _selectedNodeId = value ?? _selectedNodeId),
              ),
              const SizedBox(height: 12),
              SegmentedButton<ContentLevel>(
                segments: const [
                  ButtonSegment(
                    value: ContentLevel.beginner,
                    label: Text('Beginner'),
                  ),
                  ButtonSegment(
                    value: ContentLevel.intermediate,
                    label: Text('Intermediate'),
                  ),
                ],
                selected: {_selectedLevel},
                onSelectionChanged: (selection) =>
                    setState(() => _selectedLevel = selection.first),
              ),
              const SizedBox(height: 8),
              const Text('Harp key: C (the only one supported right now)'),
              const SizedBox(height: 16),
              TextField(
                controller: _noteController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Your note (optional)',
                  hintText: 'e.g. "Great for hole 2 draw bend"',
                  border: OutlineInputBorder(),
                ),
              ),
              const Divider(height: 32),
              Text(
                'Beginner vetting checklist',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                'Just for your own judgement — answering is optional and never blocks saving.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              ...vettingChecklist.map(
                (q) => CheckboxListTile(
                  title: Text(q.question),
                  value: _checklistAnswers[q.id] ?? false,
                  onChanged: (value) =>
                      setState(() => _checklistAnswers[q.id] = value ?? false),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _save,
                  child: const Text('Save'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
