/// MantraCount — App constants
class AppConstants {
  AppConstants._();

  // App info
  static const String appName = 'Vani';
  static const String appVersion = '1.0.0';
  static const String omSymbol = 'ॐ';

  // Database
  static const String dbName = 'vani.db';
  static const int dbVersion = 1;

  // AsyncStorage / SharedPreferences keys
  static const String prefOnboardingComplete = 'onboarding_complete';
  static const String prefCompletionSound = 'completion_sound';
  static const String prefHapticsEnabled = 'haptics_enabled';
  static const String prefUiLanguage = 'ui_language';
  static const String prefMicSensitivity = 'mic_sensitivity';
  static const String prefScreenWakeLock = 'screen_wake_lock';
  static const String prefMatchThreshold = 'match_threshold';

  // Preset repeat counts
  static const List<int> presetCounts = [3, 5, 7, 11, 21, 51, 108, 1008];

  // Voice matching
  static const double defaultMatchThreshold = 0.80;
  static const double cooldownSeconds = 1.5;

  // Session
  static const int lowBatteryThreshold = 10;

  // Audio asset paths
  static const String audioBell = 'assets/audio/bell.mp3';
  static const String audioConch = 'assets/audio/conch.mp3';
  static const String audioOm = 'assets/audio/om.mp3';
}
