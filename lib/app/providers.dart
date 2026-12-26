import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../data/content/skill_nodes_content.dart';
import '../data/harp/c_key_harp.dart';
import '../data/models/app_settings.dart';
import '../data/models/content_item.dart';
import '../data/models/progress_note.dart';
import '../data/models/skill_node_progress.dart';
import '../data/models/test_attempt.dart';
import '../services/ingestion_service.dart';
import '../services/listening_service.dart';
import '../services/notification_service.dart';
import '../services/pitch/practice_engine.dart';
import '../services/progress_repository.dart';
import '../services/scheduling_service.dart';
import '../services/sound_player.dart';

const _uuid = Uuid();

/// Single shared instances. Both are cheap, stateless wrappers around
/// Hive/the notifications plugin, so a plain [Provider] (no state of its
/// own) is enough — the state lives in Hive and in the notifiers below.
final progressRepositoryProvider = Provider<ProgressRepository>(
  (ref) => ProgressRepository(),
);
final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NotificationService(),
);
final ingestionServiceProvider = Provider<IngestionService>(
  (ref) => IngestionService(),
);

/// One shared microphone for the whole app: starting to listen on one
/// screen always ends any earlier listening.
final listeningServiceProvider = Provider<ListeningService>((ref) {
  final service = ListeningService();
  ref.onDispose(service.dispose);
  return service;
});

final soundPlayerProvider = Provider<SoundPlayer>((ref) {
  final player = SoundPlayer();
  ref.onDispose(player.dispose);
  return player;
});

final practiceEngineProvider = Provider<PracticeEngine>(
  (ref) => const PracticeEngine(harpConfig: cKeyHarp),
);

/// Progress for every skill-tree node, keyed by node id. This is the one
/// provider that owns lock/unlock logic: completing a node unlocks
/// whichever node (if any) names it as a prerequisite.
class SkillTreeNotifier extends Notifier<Map<String, SkillNodeProgress>> {
  @override
  Map<String, SkillNodeProgress> build() {
    final repo = ref.read(progressRepositoryProvider);
    return {for (final p in repo.getAllNodeProgress()) p.nodeId: p};
  }

  ProgressRepository get _repo => ref.read(progressRepositoryProvider);

  /// Call when a note is logged against a node: if the node was only
  /// `available`, bump it to `inProgress` and stamp `dateStarted`.
  void markPracticed(String nodeId) {
    final current = state[nodeId];
    if (current == null) return;
    if (current.status == SkillNodeStatus.available) {
      current.status = SkillNodeStatus.inProgress;
      current.dateStarted = DateTime.now();
      _repo.saveNodeProgress(current);
      state = {...state, nodeId: current};
    }
  }

  /// Marks a node completed and unlocks whatever comes next.
  void markCompleted(String nodeId) {
    final current = state[nodeId];
    if (current == null || current.status == SkillNodeStatus.completed) return;
    current.status = SkillNodeStatus.completed;
    current.dateStarted ??= current.dateCompleted ?? DateTime.now();
    current.dateCompleted = DateTime.now();
    _repo.saveNodeProgress(current);

    final updated = {...state, nodeId: current};
    for (final node in skillNodes) {
      if (node.prerequisiteId == nodeId) {
        final next = updated[node.id];
        if (next != null && next.status == SkillNodeStatus.locked) {
          next.status = SkillNodeStatus.available;
          _repo.saveNodeProgress(next);
          updated[node.id] = next;
        }
      }
    }
    state = updated;
  }

  /// Lets the player undo a completion mark if they tapped it by mistake.
  /// Does not re-lock downstream nodes that were already unlocked — once
  /// unlocked, a node stays unlocked, which is the simpler and friendlier
  /// behaviour for a beginner who might complete things out of order.
  void markIncomplete(String nodeId) {
    final current = state[nodeId];
    if (current == null) return;
    current.status = SkillNodeStatus.inProgress;
    current.dateCompleted = null;
    _repo.saveNodeProgress(current);
    state = {...state, nodeId: current};
  }
}

final skillTreeProvider =
    NotifierProvider<SkillTreeNotifier, Map<String, SkillNodeProgress>>(
      SkillTreeNotifier.new,
    );

/// Every test-mode attempt, across every node, newest first (v0.4).
class TestAttemptsNotifier extends Notifier<List<TestAttempt>> {
  @override
  List<TestAttempt> build() =>
      ref.read(progressRepositoryProvider).getAllTestAttempts();

  /// Saves a completed test attempt. [results] is built by the test
  /// screen from `scoreTarget` calls — see `test_scoring.dart`.
  Future<TestAttempt> addAttempt({
    required String nodeId,
    required List<TestNoteResult> results,
  }) async {
    final attempt = TestAttempt(
      id: _uuid.v4(),
      nodeId: nodeId,
      timestamp: DateTime.now(),
      results: results,
    );
    final repo = ref.read(progressRepositoryProvider);
    await repo.addTestAttempt(attempt);
    state = repo.getAllTestAttempts();
    ref.read(skillTreeProvider.notifier).markPracticed(nodeId);
    return attempt;
  }
}

final testAttemptsProvider =
    NotifierProvider<TestAttemptsNotifier, List<TestAttempt>>(
      TestAttemptsNotifier.new,
    );

/// Test attempts for one node, newest first, derived from
/// [testAttemptsProvider].
final testAttemptsForNodeProvider = Provider.family<List<TestAttempt>, String>((
  ref,
  nodeId,
) {
  return ref
      .watch(testAttemptsProvider)
      .where((a) => a.nodeId == nodeId)
      .toList();
});

/// Derived: the current "what to practise next" suggestion. Once any
/// test attempt exists anywhere, this also weighs nodes' test scores and
/// how long it's been since each was last tested — see
/// `scheduling_service.dart`'s doc comment for the exact rule.
final practiceSuggestionProvider = Provider<PracticeSuggestion?>((ref) {
  final progress = ref.watch(skillTreeProvider);
  final testAttempts = ref.watch(testAttemptsProvider);
  return suggestNextPractice(
    progress.values.toList(),
    allTestAttempts: testAttempts,
  );
});

/// All progress notes, newest first.
class NotesNotifier extends Notifier<List<ProgressNote>> {
  @override
  List<ProgressNote> build() =>
      ref.read(progressRepositoryProvider).getAllNotes();

  Future<void> addNote({
    required String nodeId,
    required String text,
    required int rating,
  }) async {
    final repo = ref.read(progressRepositoryProvider);
    await repo.addNote(nodeId: nodeId, text: text, rating: rating);
    state = repo.getAllNotes();
    ref.read(skillTreeProvider.notifier).markPracticed(nodeId);
  }

  Future<void> editNote(
    ProgressNote note, {
    required String text,
    required int rating,
  }) async {
    final repo = ref.read(progressRepositoryProvider);
    await repo.updateNote(note.copyWith(text: text, rating: rating));
    state = repo.getAllNotes();
  }

  Future<void> deleteNote(ProgressNote note) async {
    final repo = ref.read(progressRepositoryProvider);
    await repo.deleteNote(note.id);
    state = repo.getAllNotes();
  }
}

final notesProvider = NotifierProvider<NotesNotifier, List<ProgressNote>>(
  NotesNotifier.new,
);

/// Notes for one node, derived from [notesProvider].
final notesForNodeProvider = Provider.family<List<ProgressNote>, String>((
  ref,
  nodeId,
) {
  return ref.watch(notesProvider).where((n) => n.nodeId == nodeId).toList();
});

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.read(progressRepositoryProvider).getSettings();

  /// Saves [updated] and makes it the new state. Always builds a fresh
  /// [AppSettings] via `copyWith` rather than mutating the current one in
  /// place — Riverpod only notifies watchers when the state reference
  /// actually changes, so reassigning the same mutated object is a no-op
  /// that looks like a bug report ("none of the toggles work").
  Future<void> _applyAndSave(AppSettings updated) async {
    // State first: a second change made while the first is still saving
    // must build on it, not on the old settings.
    state = updated;
    await ref.read(progressRepositoryProvider).saveSettings(updated);
  }

  void setThemeMode(AppThemeMode mode) =>
      _applyAndSave(state.copyWith(themeMode: mode));

  void setShowTechnicalFeedback(bool value) =>
      _applyAndSave(state.copyWith(showTechnicalFeedback: value));

  /// Turns the daily reminder on/off. Requesting the OS permission and
  /// scheduling/cancelling the actual notification is the caller's job
  /// (it needs `BuildContext`-free async work the UI triggers), so this
  /// only updates the stored preference.
  void setRemindersEnabled(bool value) =>
      _applyAndSave(state.copyWith(remindersEnabled: value));

  void setReminderTime(int hour, int minute) =>
      _applyAndSave(state.copyWith(reminderHour: hour, reminderMinute: minute));

  void setColorPalette(String paletteId) =>
      _applyAndSave(state.copyWith(colorPaletteId: paletteId));

  void setFontScale(double scale) =>
      _applyAndSave(state.copyWith(fontScale: scale));

  void setLevel(PlayerLevel level) =>
      _applyAndSave(state.copyWith(level: level));

  void setPitchAlgorithm(PitchAlgorithm algorithm) =>
      _applyAndSave(state.copyWith(pitchAlgorithm: algorithm));
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

/// Node ids whose first-landing tip banner has been dismissed.
class DismissedTipsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    final repo = ref.read(progressRepositoryProvider);
    return skillNodes.map((n) => n.id).where(repo.isTipDismissed).toSet();
  }

  void dismiss(String nodeId) {
    ref.read(progressRepositoryProvider).dismissTip(nodeId);
    state = {...state, nodeId};
  }
}

final dismissedTipsProvider =
    NotifierProvider<DismissedTipsNotifier, Set<String>>(
      DismissedTipsNotifier.new,
    );

/// All filed content items, keyed by node id, so each node's list updates
/// independently without re-reading the whole box on every change.
class ContentLibraryNotifier extends Notifier<Map<String, List<ContentItem>>> {
  @override
  Map<String, List<ContentItem>> build() {
    final repo = ref.read(progressRepositoryProvider);
    return {for (final n in skillNodes) n.id: repo.getContentForNode(n.id)};
  }

  Future<void> addItem(ContentItem item) async {
    await ref.read(progressRepositoryProvider).addContentItem(item);
    state = {
      ...state,
      item.nodeId: ref
          .read(progressRepositoryProvider)
          .getContentForNode(item.nodeId),
    };
  }

  Future<void> deleteItem(ContentItem item) async {
    await ref.read(progressRepositoryProvider).deleteContentItem(item.id);
    state = {
      ...state,
      item.nodeId: ref
          .read(progressRepositoryProvider)
          .getContentForNode(item.nodeId),
    };
  }

  /// Updates an item's note and/or level in place (same video, same node).
  Future<void> editItem(
    ContentItem item, {
    String? note,
    ContentLevel? level,
  }) async {
    final updated = item.copyWith(note: note, level: level);
    await ref.read(progressRepositoryProvider).updateContentItem(updated);
    state = {
      ...state,
      updated.nodeId: ref
          .read(progressRepositoryProvider)
          .getContentForNode(updated.nodeId),
    };
  }
}

final contentLibraryProvider =
    NotifierProvider<ContentLibraryNotifier, Map<String, List<ContentItem>>>(
      ContentLibraryNotifier.new,
    );

final contentForNodeProvider = Provider.family<List<ContentItem>, String>((
  ref,
  nodeId,
) {
  return ref.watch(contentLibraryProvider)[nodeId] ?? const [];
});

/// Every filed video, across every node, newest first — for the single
/// "video library" view (alongside the per-node lists on each topic).
final allContentItemsProvider = Provider<List<ContentItem>>((ref) {
  final byNode = ref.watch(contentLibraryProvider);
  final all = byNode.values.expand((items) => items).toList();
  all.sort((a, b) => b.addedAt.compareTo(a.addedAt));
  return all;
});
