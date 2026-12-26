import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:harmonica_coach/data/models/test_attempt.dart';
import 'package:hive_ce/hive.dart';

/// Writes records exactly as app v1.0 did: four fields, no scoring version.
class _V1AttemptAdapter extends TypeAdapter<TestAttempt> {
  @override
  final typeId = 8;

  @override
  TestAttempt read(BinaryReader reader) => throw UnimplementedError();

  @override
  void write(BinaryWriter writer, TestAttempt obj) => writer
    ..writeByte(4)
    ..writeByte(0)
    ..write(obj.id)
    ..writeByte(1)
    ..write(obj.nodeId)
    ..writeByte(2)
    ..write(obj.timestamp)
    ..writeByte(3)
    ..write(obj.results);
}

TestAttempt _attempt(String id, double bendSemitones) => TestAttempt(
  id: id,
  nodeId: 'bending',
  timestamp: DateTime(2026, 10, 24),
  results: [
    TestNoteResult(
      hole: 2,
      breath: 'draw',
      bendSemitones: bendSemitones,
      heard: true,
      cents: 0,
      correct: true,
    ),
  ],
);

void main() {
  test(
    'history saved by v1.0 still opens, and only its bends are flagged',
    () async {
      final dir = Directory.systemTemp.createTempSync('test_attempt_storage_');
      Hive.init(dir.path);
      Hive.registerAdapter(TestNoteResultAdapter());

      Hive.registerAdapter(_V1AttemptAdapter());
      var box = await Hive.openBox<TestAttempt>('attempts');
      await box.put('bend', _attempt('bend', 0.5));
      await box.put('plain', _attempt('plain', 0));
      await box.close();

      Hive.registerAdapter(TestAttemptAdapter(), override: true);
      box = await Hive.openBox<TestAttempt>('attempts');
      expect(box.get('bend')!.hasWrongBendTargets, isTrue);
      expect(box.get('plain')!.hasWrongBendTargets, isFalse);

      await box.put('new', _attempt('new', 1));
      await box.close();
      box = await Hive.openBox<TestAttempt>('attempts');
      expect(box.get('new')!.hasWrongBendTargets, isFalse);

      await Hive.close();
      dir.deleteSync(recursive: true);
    },
  );
}
