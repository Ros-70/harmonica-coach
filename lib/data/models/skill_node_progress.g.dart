// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'skill_node_progress.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SkillNodeProgressAdapter extends TypeAdapter<SkillNodeProgress> {
  @override
  final typeId = 2;

  @override
  SkillNodeProgress read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SkillNodeProgress(
      nodeId: fields[0] as String,
      status: fields[1] == null
          ? SkillNodeStatus.locked
          : fields[1] as SkillNodeStatus,
      dateStarted: fields[2] as DateTime?,
      dateCompleted: fields[3] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, SkillNodeProgress obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.nodeId)
      ..writeByte(1)
      ..write(obj.status)
      ..writeByte(2)
      ..write(obj.dateStarted)
      ..writeByte(3)
      ..write(obj.dateCompleted);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SkillNodeProgressAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class SkillNodeStatusAdapter extends TypeAdapter<SkillNodeStatus> {
  @override
  final typeId = 1;

  @override
  SkillNodeStatus read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return SkillNodeStatus.locked;
      case 1:
        return SkillNodeStatus.available;
      case 2:
        return SkillNodeStatus.inProgress;
      case 3:
        return SkillNodeStatus.completed;
      default:
        return SkillNodeStatus.locked;
    }
  }

  @override
  void write(BinaryWriter writer, SkillNodeStatus obj) {
    switch (obj) {
      case SkillNodeStatus.locked:
        writer.writeByte(0);
      case SkillNodeStatus.available:
        writer.writeByte(1);
      case SkillNodeStatus.inProgress:
        writer.writeByte(2);
      case SkillNodeStatus.completed:
        writer.writeByte(3);
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SkillNodeStatusAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
