// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'test_attempt.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TestNoteResultAdapter extends TypeAdapter<TestNoteResult> {
  @override
  final typeId = 9;

  @override
  TestNoteResult read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TestNoteResult(
      hole: (fields[0] as num).toInt(),
      breath: fields[1] as String,
      bendSemitones: (fields[2] as num).toDouble(),
      heard: fields[3] as bool,
      cents: (fields[4] as num).toDouble(),
      correct: fields[5] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, TestNoteResult obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.hole)
      ..writeByte(1)
      ..write(obj.breath)
      ..writeByte(2)
      ..write(obj.bendSemitones)
      ..writeByte(3)
      ..write(obj.heard)
      ..writeByte(4)
      ..write(obj.cents)
      ..writeByte(5)
      ..write(obj.correct);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TestNoteResultAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class TestAttemptAdapter extends TypeAdapter<TestAttempt> {
  @override
  final typeId = 8;

  @override
  TestAttempt read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TestAttempt(
      id: fields[0] as String,
      nodeId: fields[1] as String,
      timestamp: fields[2] as DateTime,
      results: (fields[3] as List).cast<TestNoteResult>(),
      scoringVersion: fields[4] == null ? 1 : (fields[4] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, TestAttempt obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.nodeId)
      ..writeByte(2)
      ..write(obj.timestamp)
      ..writeByte(3)
      ..write(obj.results)
      ..writeByte(4)
      ..write(obj.scoringVersion);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TestAttemptAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
