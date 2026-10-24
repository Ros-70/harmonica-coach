/// Hive box names, collected in one place so a typo doesn't silently open
/// a second, wrong box.
class HiveBoxes {
  static const skillNodeProgress = 'skillNodeProgress';
  static const progressNotes = 'progressNotes';
  static const appSettings = 'appSettings';
  static const dismissedTips = 'dismissedTips';
  static const contentItems = 'contentItems';
  static const testAttempts = 'testAttempts';
}

/// `appSettings` holds exactly one record, saved under this fixed key.
const String appSettingsKey = 'settings';
