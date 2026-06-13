/// User preferences model
class UserPreferences {
  const UserPreferences({
    this.completionSound = 'bell',
    this.hapticsEnabled = true,
    this.uiLanguage = 'en',
    this.micSensitivity = 'medium',
    this.screenWakeLock = true,
    this.matchThreshold = 0.80,
  });

  final String completionSound; // 'bell' | 'conch' | 'om' | 'silent'
  final bool hapticsEnabled;
  final String uiLanguage; // 'en' | 'hi'
  final String micSensitivity; // 'low' | 'medium' | 'high'
  final bool screenWakeLock;
  final double matchThreshold; // 0.70 – 0.95

  UserPreferences copyWith({
    String? completionSound,
    bool? hapticsEnabled,
    String? uiLanguage,
    String? micSensitivity,
    bool? screenWakeLock,
    double? matchThreshold,
  }) {
    return UserPreferences(
      completionSound: completionSound ?? this.completionSound,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      uiLanguage: uiLanguage ?? this.uiLanguage,
      micSensitivity: micSensitivity ?? this.micSensitivity,
      screenWakeLock: screenWakeLock ?? this.screenWakeLock,
      matchThreshold: matchThreshold ?? this.matchThreshold,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'completionSound': completionSound,
      'hapticsEnabled': hapticsEnabled,
      'uiLanguage': uiLanguage,
      'micSensitivity': micSensitivity,
      'screenWakeLock': screenWakeLock,
      'matchThreshold': matchThreshold,
    };
  }

  factory UserPreferences.fromMap(Map<String, dynamic> map) {
    return UserPreferences(
      completionSound: map['completionSound'] as String? ?? 'bell',
      hapticsEnabled: map['hapticsEnabled'] as bool? ?? true,
      uiLanguage: map['uiLanguage'] as String? ?? 'en',
      micSensitivity: map['micSensitivity'] as String? ?? 'medium',
      screenWakeLock: map['screenWakeLock'] as bool? ?? true,
      matchThreshold: (map['matchThreshold'] as num?)?.toDouble() ?? 0.80,
    );
  }
}
