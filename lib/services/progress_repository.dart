import 'package:hive_ce/hive.dart';
import 'package:uuid/uuid.dart';

import '../core/hive_boxes.dart';
import '../data/content/skill_nodes_content.dart';
import '../data/models/app_settings.dart';
import '../data/models/content_item.dart';
import '../data/models/progress_note.dart';
import '../data/models/skill_node_progress.dart';
import '../data/models/test_attempt.dart';

const _uuid = Uuid();

/// One place that reads and writes the app's on-device data (Hive boxes).
/// Everything in here is local-only — see CLAUDE.md's privacy rules.
///
/// UI code and Riverpod notifiers call this instead of touching `Hive.box`
/// directly, so there is exactly one place that knows the box names and
/// default values.
class ProgressRepository {
  Box<SkillNodeProgress> get _progressBox =>
      Hive.box<SkillNodeProgress>(HiveBoxes.skillNodeProgress);
  Box<ProgressNote> get _notesBox =>
      Hive.box<ProgressNote>(HiveBoxes.progressNotes);
  Box<AppSettings> get _settingsBox =>
      Hive.box<AppSettings>(HiveBoxes.appSettings);
  Box<bool> get _dismissedTipsBox => Hive.box<bool>(HiveBoxes.dismissedTips);
  Box<ContentItem> get _contentItemsBox =>
      Hive.box<ContentItem>(HiveBoxes.contentItems);
  Box<TestAttempt> get _testAttemptsBox =>
      Hive.box<TestAttempt>(HiveBoxes.testAttempts);

  // --- Settings ---------------------------------------------------------

  AppSettings getSettings() {
    final existing = _settingsBox.get(appSettingsKey);
    if (existing != null) return existing;
    final fresh = AppSettings();
    _settingsBox.put(appSettingsKey, fresh);
    return fresh;
  }

  Future<void> saveSettings(AppSettings settings) =>
      _settingsBox.put(appSettingsKey, settings);

  // --- Skill node progress ----------------------------------------------

  /// Returns progress for [nodeId], creating a default record (status
  /// derived from whether the node has a prerequisite) the first time it's
  /// asked for.
  SkillNodeProgress getNodeProgress(String nodeId) {
    final existing = _progressBox.get(nodeId);
    if (existing != null) return existing;
    final def = skillNodeById(nodeId);
    final fresh = SkillNodeProgress(
      nodeId: nodeId,
      status: def.prerequisiteId == null
          ? SkillNodeStatus.available
          : SkillNodeStatus.locked,
    );
    _progressBox.put(nodeId, fresh);
    return fresh;
  }

  List<SkillNodeProgress> getAllNodeProgress() {
    return skillNodes.map((n) => getNodeProgress(n.id)).toList();
  }

  Future<void> saveNodeProgress(SkillNodeProgress progress) =>
      _progressBox.put(progress.nodeId, progress);

  // --- Notes --------------------------------------------------------------

  List<ProgressNote> getNotesForNode(String nodeId) {
    final notes = _notesBox.values.where((n) => n.nodeId == nodeId).toList();
    notes.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return notes;
  }

  List<ProgressNote> getAllNotes() {
    final notes = _notesBox.values.toList();
    notes.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return notes;
  }

  Future<void> addNote({
    required String nodeId,
    required String text,
    required int rating,
  }) async {
    final note = ProgressNote(
      id: _uuid.v4(),
      nodeId: nodeId,
      timestamp: DateTime.now(),
      text: text,
      rating: rating,
    );
    await _notesBox.put(note.id, note);
  }

  Future<void> updateNote(ProgressNote note) => _notesBox.put(note.id, note);

  Future<void> deleteNote(String id) => _notesBox.delete(id);

  // --- Onboarding tips ------------------------------------------------

  bool isTipDismissed(String nodeId) => _dismissedTipsBox.get(nodeId) ?? false;

  Future<void> dismissTip(String nodeId) => _dismissedTipsBox.put(nodeId, true);

  // --- Content library (v0.2) -------------------------------------------

  List<ContentItem> getContentForNode(String nodeId) {
    final items = _contentItemsBox.values
        .where((c) => c.nodeId == nodeId)
        .toList();
    items.sort((a, b) => b.addedAt.compareTo(a.addedAt));
    return items;
  }

  Future<void> addContentItem(ContentItem item) =>
      _contentItemsBox.put(item.id, item);

  /// Same operation as [addContentItem] (`put` replaces by key either
  /// way) — named separately so call sites read as "editing" rather than
  /// "adding a new one".
  Future<void> updateContentItem(ContentItem item) =>
      _contentItemsBox.put(item.id, item);

  Future<void> deleteContentItem(String id) => _contentItemsBox.delete(id);

  List<ContentItem> getAllContentItems() {
    final items = _contentItemsBox.values.toList();
    items.sort((a, b) => b.addedAt.compareTo(a.addedAt));
    return items;
  }

  // --- Test mode attempts (v0.4) ----------------------------------------

  List<TestAttempt> getTestAttemptsForNode(String nodeId) {
    final attempts = _testAttemptsBox.values
        .where((a) => a.nodeId == nodeId)
        .toList();
    attempts.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return attempts;
  }

  List<TestAttempt> getAllTestAttempts() {
    final attempts = _testAttemptsBox.values.toList();
    attempts.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return attempts;
  }

  Future<void> addTestAttempt(TestAttempt attempt) =>
      _testAttemptsBox.put(attempt.id, attempt);
}
