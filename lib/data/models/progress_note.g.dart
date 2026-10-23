// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'progress_note.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ProgressNoteAdapter extends TypeAdapter<ProgressNote> {
  @override
  final typeId = 3;

  @override
  ProgressNote read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ProgressNote(
      id: fields[0] as String,
      nodeId: fields[1] as String,
      timestamp: fields[2] as DateTime,
      text: fields[3] as String,
      rating: (fields[4] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, ProgressNote obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.nodeId)
      ..writeByte(2)
      ..write(obj.timestamp)
      ..writeByte(3)
      ..write(obj.text)
      ..writeByte(4)
      ..write(obj.rating);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProgressNoteAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
