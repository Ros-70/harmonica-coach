// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'content_item.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ContentItemAdapter extends TypeAdapter<ContentItem> {
  @override
  final typeId = 6;

  @override
  ContentItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ContentItem(
      id: fields[0] as String,
      nodeId: fields[2] as String,
      level: fields[3] as ContentLevel,
      harpKey: fields[4] as String,
      addedAt: fields[5] as DateTime,
      videoId: fields[1] as String?,
      externalUrl: fields[11] as String?,
      title: fields[6] as String?,
      channelName: fields[7] as String?,
      thumbnailUrl: fields[8] as String?,
      checklistAnswers: fields[9] == null
          ? const {}
          : (fields[9] as Map).cast<String, bool>(),
      note: fields[10] == null ? '' : fields[10] as String,
    );
  }

  @override
  void write(BinaryWriter writer, ContentItem obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.videoId)
      ..writeByte(2)
      ..write(obj.nodeId)
      ..writeByte(3)
      ..write(obj.level)
      ..writeByte(4)
      ..write(obj.harpKey)
      ..writeByte(5)
      ..write(obj.addedAt)
      ..writeByte(6)
      ..write(obj.title)
      ..writeByte(7)
      ..write(obj.channelName)
      ..writeByte(8)
      ..write(obj.thumbnailUrl)
      ..writeByte(9)
      ..write(obj.checklistAnswers)
      ..writeByte(10)
      ..write(obj.note)
      ..writeByte(11)
      ..write(obj.externalUrl);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ContentItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ContentLevelAdapter extends TypeAdapter<ContentLevel> {
  @override
  final typeId = 7;

  @override
  ContentLevel read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return ContentLevel.beginner;
      case 1:
        return ContentLevel.intermediate;
      default:
        return ContentLevel.beginner;
    }
  }

  @override
  void write(BinaryWriter writer, ContentLevel obj) {
    switch (obj) {
      case ContentLevel.beginner:
        writer.writeByte(0);
      case ContentLevel.intermediate:
        writer.writeByte(1);
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ContentLevelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
