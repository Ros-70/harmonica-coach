// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_settings.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AppSettingsAdapter extends TypeAdapter<AppSettings> {
  @override
  final typeId = 5;

  @override
  AppSettings read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AppSettings(
      harpKey: fields[0] == null ? 'C' : fields[0] as String,
      themeMode: fields[1] == null
          ? AppThemeMode.system
          : fields[1] as AppThemeMode,
      remindersEnabled: fields[2] == null ? false : fields[2] as bool,
      reminderHour: fields[3] == null ? 19 : (fields[3] as num).toInt(),
      reminderMinute: fields[4] == null ? 0 : (fields[4] as num).toInt(),
      showTechnicalFeedback: fields[5] == null ? false : fields[5] as bool,
      colorPaletteId: fields[6] == null ? 'brass' : fields[6] as String,
      fontScale: fields[7] == null ? 1.0 : (fields[7] as num).toDouble(),
      level: fields[8] == null
          ? PlayerLevel.beginner
          : fields[8] as PlayerLevel,
      pitchAlgorithm: fields[9] == null
          ? PitchAlgorithm.hybrid
          : fields[9] as PitchAlgorithm,
    );
  }

  @override
  void write(BinaryWriter writer, AppSettings obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.harpKey)
      ..writeByte(1)
      ..write(obj.themeMode)
      ..writeByte(2)
      ..write(obj.remindersEnabled)
      ..writeByte(3)
      ..write(obj.reminderHour)
      ..writeByte(4)
      ..write(obj.reminderMinute)
      ..writeByte(5)
      ..write(obj.showTechnicalFeedback)
      ..writeByte(6)
      ..write(obj.colorPaletteId)
      ..writeByte(7)
      ..write(obj.fontScale)
      ..writeByte(8)
      ..write(obj.level)
      ..writeByte(9)
      ..write(obj.pitchAlgorithm);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppSettingsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class AppThemeModeAdapter extends TypeAdapter<AppThemeMode> {
  @override
  final typeId = 4;

  @override
  AppThemeMode read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return AppThemeMode.light;
      case 1:
        return AppThemeMode.dark;
      case 2:
        return AppThemeMode.system;
      default:
        return AppThemeMode.light;
    }
  }

  @override
  void write(BinaryWriter writer, AppThemeMode obj) {
    switch (obj) {
      case AppThemeMode.light:
        writer.writeByte(0);
      case AppThemeMode.dark:
        writer.writeByte(1);
      case AppThemeMode.system:
        writer.writeByte(2);
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppThemeModeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class PlayerLevelAdapter extends TypeAdapter<PlayerLevel> {
  @override
  final typeId = 10;

  @override
  PlayerLevel read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return PlayerLevel.beginner;
      case 1:
        return PlayerLevel.intermediate;
      case 2:
        return PlayerLevel.advanced;
      default:
        return PlayerLevel.beginner;
    }
  }

  @override
  void write(BinaryWriter writer, PlayerLevel obj) {
    switch (obj) {
      case PlayerLevel.beginner:
        writer.writeByte(0);
      case PlayerLevel.intermediate:
        writer.writeByte(1);
      case PlayerLevel.advanced:
        writer.writeByte(2);
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlayerLevelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class PitchAlgorithmAdapter extends TypeAdapter<PitchAlgorithm> {
  @override
  final typeId = 11;

  @override
  PitchAlgorithm read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return PitchAlgorithm.hybrid;
      case 1:
        return PitchAlgorithm.yin;
      case 2:
        return PitchAlgorithm.mpm;
      default:
        return PitchAlgorithm.hybrid;
    }
  }

  @override
  void write(BinaryWriter writer, PitchAlgorithm obj) {
    switch (obj) {
      case PitchAlgorithm.hybrid:
        writer.writeByte(0);
      case PitchAlgorithm.yin:
        writer.writeByte(1);
      case PitchAlgorithm.mpm:
        writer.writeByte(2);
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PitchAlgorithmAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
