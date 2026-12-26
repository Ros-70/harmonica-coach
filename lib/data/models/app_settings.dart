import 'package:hive_ce/hive.dart';

part 'app_settings.g.dart';

@HiveType(typeId: 4)
enum AppThemeMode {
  @HiveField(0)
  light,
  @HiveField(1)
  dark,
  @HiveField(2)
  system,
}

/// How much of the app is shown. Every level keeps everything from the one
/// before it, and nothing is ever locked by level.
@HiveType(typeId: 10)
enum PlayerLevel {
  @HiveField(0)
  beginner,
  @HiveField(1)
  intermediate,
  @HiveField(2)
  advanced;

  bool operator >=(PlayerLevel other) => index >= other.index;
}

/// How the app works out which note is sounding — see `PitchTracker`.
@HiveType(typeId: 11)
enum PitchAlgorithm {
  @HiveField(0)
  hybrid,
  @HiveField(1)
  yin,
  @HiveField(2)
  mpm,
}

/// App-wide settings. Stored as a single record in the `appSettings` Hive
/// box under a fixed key (see `ProgressRepository.settingsKey`) — there's
/// only ever one of these.
@HiveType(typeId: 5)
class AppSettings extends HiveObject {
  AppSettings({
    this.harpKey = 'C',
    this.themeMode = AppThemeMode.system,
    this.remindersEnabled = false,
    this.reminderHour = 19,
    this.reminderMinute = 0,
    this.showTechnicalFeedback = false,
    this.colorPaletteId = 'brass',
    this.fontScale = 1.0,
    this.level = PlayerLevel.beginner,
    this.pitchAlgorithm = PitchAlgorithm.hybrid,
  });

  /// Which harp config to use (see `harp_config.dart`). Only "C" exists
  /// today; stored as a string so a future second key is just a new value,
  /// not a schema change.
  @HiveField(0)
  String harpKey;

  @HiveField(1)
  AppThemeMode themeMode;

  /// Whether a daily local-notification reminder is turned on. Off by
  /// default — the "what to practise next" suggestion is always shown on
  /// the home screen regardless, so reminders are purely an opt-in extra,
  /// not the only way to get a nudge.
  @HiveField(2)
  bool remindersEnabled;

  @HiveField(3)
  int reminderHour;

  @HiveField(4)
  int reminderMinute;

  /// Added for v0.3: whether practice-mode feedback shows the technical
  /// cents reading alongside the plain-language description. Off by
  /// default — plain language is the default everywhere a beginner reads
  /// feedback (see CLAUDE.md).
  @HiveField(5)
  bool showTechnicalFeedback;

  /// Which entry in `lib/app/color_palettes.dart` to seed the app's
  /// color scheme from. Stored as a string id (not an index) so palettes
  /// can be reordered or added later without remapping old values.
  @HiveField(6)
  String colorPaletteId;

  /// Multiplies the app's base text size. 1.0 = default; the Settings
  /// screen offers roughly 0.85-1.3.
  @HiveField(7)
  double fontScale;

  @HiveField(8)
  PlayerLevel level;

  @HiveField(9)
  PitchAlgorithm pitchAlgorithm;

  /// A fresh copy with the given fields replaced. Used by
  /// `SettingsNotifier` so each change produces a genuinely new object —
  /// Riverpod only notifies watchers when the state reference actually
  /// changes, and mutating-then-reassigning the same object silently
  /// does nothing (that was a real bug here once; see BUILD_LOG.md).
  AppSettings copyWith({
    String? harpKey,
    AppThemeMode? themeMode,
    bool? remindersEnabled,
    int? reminderHour,
    int? reminderMinute,
    bool? showTechnicalFeedback,
    String? colorPaletteId,
    double? fontScale,
    PlayerLevel? level,
    PitchAlgorithm? pitchAlgorithm,
  }) {
    return AppSettings(
      harpKey: harpKey ?? this.harpKey,
      themeMode: themeMode ?? this.themeMode,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      showTechnicalFeedback:
          showTechnicalFeedback ?? this.showTechnicalFeedback,
      colorPaletteId: colorPaletteId ?? this.colorPaletteId,
      fontScale: fontScale ?? this.fontScale,
      level: level ?? this.level,
      pitchAlgorithm: pitchAlgorithm ?? this.pitchAlgorithm,
    );
  }
}
