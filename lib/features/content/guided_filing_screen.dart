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
class GuidedFilingScreen extends ConsumerStatefulWidget {
  const GuidedFilingScreen({super.key, this.initialNodeId});

  final String? initialNodeId;

  @override
  ConsumerState<GuidedFilingScreen> createState() => _GuidedFilingScreenState();
}

class _GuidedFilingScreenState extends ConsumerState<GuidedFilingScreen> {
  final _linkController = TextEditingController();
  bool _fetching = false;
  String? _fetchError;
  FetchedVideoInfo? _fetched;
  String? _videoIdWithoutMetadata; // set when the link parses but the fetch failed/was skipped

  late String _selectedNodeId = widget.initialNodeId ?? skillNodes.first.id;
  ContentLevel _selectedLevel = ContentLevel.beginner;
  final Map<String, bool> _checklistAnswers = {};

  @override
  void dispose() {
    _linkController.dispose();
    super.dispose();
  }

  bool get _hasAVideoToFile => _fetched != null || _videoIdWithoutMetadata != null;

  Future<void> _fetch() async {
    final ingestion = ref.read(ingestionServiceProvider);
    final videoId = ingestion.extractVideoId(_linkController.text);
    if (videoId == null) {
      setState(() {
        _fetchError = "That doesn't look like a YouTube link.";
        _fetched = null;
        _videoIdWithoutMetadata = null;
      });
      return;
    }

    setState(() {
      _fetching = true;
      _fetchError = null;
    });

    final info = await ingestion.fetchInfo(videoId);

    setState(() {
      _fetching = false;
      if (info != null) {
        _fetched = info;
        _videoIdWithoutMetadata = null;
      } else {
        _fetched = null;
        _videoIdWithoutMetadata = videoId;
        _fetchError = "Couldn't fetch the video's details (check your internet connection). "
            "You can still file it by hole/breath — just without a title or thumbnail.";
      }
    });
  }

  Future<void> _save() async {
    final videoId = _fetched?.videoId ?? _videoIdWithoutMetadata;
    if (videoId == null) return;

    final item = ContentItem(
      id: _uuid.v4(),
      videoId: videoId,
      nodeId: _selectedNodeId,
      level: _selectedLevel,
      harpKey: 'C',
      addedAt: DateTime.now(),
      title: _fetched?.title,
      channelName: _fetched?.channelName,
      thumbnailUrl: _fetched?.thumbnailUrl,
      checklistAnswers: Map.of(_checklistAnswers),
    );
    await ref.read(contentLibraryProvider.notifier).addItem(item);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add a video')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Paste a YouTube link below. Harmonica Coach never adds videos '
            "on its own — you decide what goes in, and it stays on this phone.",
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _linkController,
            decoration: const InputDecoration(
              labelText: 'YouTube link',
              hintText: 'https://www.youtube.com/watch?v=...',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _fetching ? null : _fetch,
              icon: _fetching
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.download_outlined),
              label: Text(_fetching ? 'Fetching...' : 'Fetch title & thumbnail'),
            ),
          ),
          if (_fetchError != null) ...[
            const SizedBox(height: 8),
            Text(_fetchError!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
          if (_fetched != null) ...[
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: _fetched!.thumbnailUrl != null
                    ? Image.network(_fetched!.thumbnailUrl!, width: 64, errorBuilder: (_, _, _) => const Icon(Icons.movie))
                    : const Icon(Icons.movie),
                title: Text(_fetched!.title ?? '(no title)'),
                subtitle: Text(_fetched!.channelName ?? ''),
              ),
            ),
          ],
          if (_hasAVideoToFile) ...[
            const Divider(height: 32),
            Text('File it under', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _selectedNodeId,
              decoration: const InputDecoration(labelText: 'Skill node', border: OutlineInputBorder()),
              items: skillNodes.map((n) => DropdownMenuItem(value: n.id, child: Text(n.title))).toList(),
              onChanged: (value) => setState(() => _selectedNodeId = value ?? _selectedNodeId),
            ),
            const SizedBox(height: 12),
            SegmentedButton<ContentLevel>(
              segments: const [
                ButtonSegment(value: ContentLevel.beginner, label: Text('Beginner')),
                ButtonSegment(value: ContentLevel.intermediate, label: Text('Intermediate')),
              ],
              selected: {_selectedLevel},
              onSelectionChanged: (selection) => setState(() => _selectedLevel = selection.first),
            ),
            const SizedBox(height: 8),
            const Text('Harp key: C (the only one supported right now)'),
            const Divider(height: 32),
            Text('Beginner vetting checklist', style: Theme.of(context).textTheme.titleMedium),
            Text(
              'Just for your own judgement — answering is optional and never blocks saving.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            ...vettingChecklist.map(
              (q) => CheckboxListTile(
                title: Text(q.question),
                value: _checklistAnswers[q.id] ?? false,
                onChanged: (value) => setState(() => _checklistAnswers[q.id] = value ?? false),
                controlAffinity: ListTileControlAffinity.leading,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(width: double.infinity, child: FilledButton(onPressed: _save, child: const Text('Save'))),
          ],
        ],
      ),
    );
  }
}
