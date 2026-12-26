import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:harmonica_coach/core/hive_boxes.dart';
import 'package:harmonica_coach/data/harp/harp_config.dart';
import 'package:harmonica_coach/data/models/app_settings.dart';
import 'package:harmonica_coach/data/models/content_item.dart';
import 'package:harmonica_coach/data/models/progress_note.dart';
import 'package:harmonica_coach/data/models/skill_node_progress.dart';
import 'package:harmonica_coach/data/models/test_attempt.dart';
import 'package:harmonica_coach/hive_registrar.g.dart';
import 'package:harmonica_coach/services/listening_service.dart';
import 'package:harmonica_coach/services/pitch/chord_detector.dart';
import 'package:harmonica_coach/services/pitch/pitch_analyzer.dart';
import 'package:harmonica_coach/services/sound_player.dart';
import 'package:hive_ce/hive.dart';

late Directory _tempDir;

/// Opens every box in a temporary folder, optionally with settings already
/// saved. Call from `setUpAll`: widget tests can't wait for Hive writes
/// (see CLAUDE.md), so anything a test needs must be saved up front.
Future<void> openTestHive({AppSettings? settings}) async {
  _tempDir = Directory.systemTemp.createTempSync('harmonica_coach_test_');
  Hive.init(_tempDir.path);
  Hive.registerAdapters();
  await Hive.openBox<SkillNodeProgress>(HiveBoxes.skillNodeProgress);
  await Hive.openBox<ProgressNote>(HiveBoxes.progressNotes);
  final box = await Hive.openBox<AppSettings>(HiveBoxes.appSettings);
  if (settings != null) await box.put(appSettingsKey, settings);
  await Hive.openBox<bool>(HiveBoxes.dismissedTips);
  await Hive.openBox<ContentItem>(HiveBoxes.contentItems);
  await Hive.openBox<TestAttempt>(HiveBoxes.testAttempts);
}

Future<void> closeTestHive() async {
  await Hive.close();
  _tempDir.deleteSync(recursive: true);
}

/// A [ListeningService] that hears whatever the test feeds it.
class FakeListeningService extends ListeningService {
  FakeListeningService({this.permission = true})
    : super(openMicrophone: _never);

  static Future<Stream<Uint8List>?> _never() async => null;

  final bool permission;
  StreamController<List<PitchFrame>>? _frames;
  double _time = 0;
  void Function(ChordReading reading)? _onChord;

  void hearChord(List<HarpNote> notes) =>
      _onChord!(ChordReading(timeSeconds: _time, notes: notes));

  bool get isListening => _frames?.hasListener ?? false;

  @override
  Future<Stream<List<PitchFrame>>?> start(
    PitchAlgorithm algorithm, {
    void Function(ChordReading reading)? onChord,
  }) async {
    _onChord = onChord;
    if (!permission) return null;
    _time = 0;
    return (_frames = StreamController(sync: true)).stream;
  }

  @override
  Future<void> stop() async => _frames?.close();

  void hear(double? frequencyHz, {double seconds = 0.5}) {
    final frames = <PitchFrame>[];
    for (var t = 0.0; t < seconds; t += 1 / pitchFramesPerSecond) {
      _time += 1 / pitchFramesPerSecond;
      frames.add(PitchFrame(timeSeconds: _time, frequencyHz: frequencyHz));
    }
    _frames!.add(frames);
  }
}

/// Remembers what was played instead of making a sound.
class FakeSoundPlayer extends SoundPlayer {
  final played = <Uint8List>[];

  @override
  Future<void> play(Uint8List wav) async => played.add(wav);

  @override
  Future<void> stop() async {}

  @override
  Future<void> dispose() async {}
}
