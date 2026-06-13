import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/models/user_preferences.dart';
import '../../core/constants/app_constants.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Override sharedPreferencesProvider in ProviderScope');
});

final preferencesProvider =
    AsyncNotifierProvider<PreferencesNotifier, UserPreferences>(
  PreferencesNotifier.new,
);

class PreferencesNotifier extends AsyncNotifier<UserPreferences> {
  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  static const _prefsKey = 'mantracount_preferences';

  @override
  Future<UserPreferences> build() async {
    final raw = _prefs.getString(_prefsKey);
    if (raw == null) return const UserPreferences();
    try {
      final map = json.decode(raw) as Map<String, dynamic>;
      return UserPreferences.fromMap(map);
    } catch (_) {
      return const UserPreferences();
    }
  }

  Future<void> save(UserPreferences updated) async {
    await _prefs.setString(_prefsKey, json.encode(updated.toMap()));
    state = AsyncData(updated);
  }

  Future<void> apply(
    UserPreferences Function(UserPreferences) updater,
  ) async {
    final current = state.value ?? const UserPreferences();
    await save(updater(current));
  }

  // ── Convenience setters ───────────────────────────────────────────────────

  Future<void> setCompletionSound(String sound) =>
      apply((p) => p.copyWith(completionSound: sound));

  Future<void> setHapticsEnabled(bool enabled) =>
      apply((p) => p.copyWith(hapticsEnabled: enabled));

  Future<void> setUiLanguage(String lang) =>
      apply((p) => p.copyWith(uiLanguage: lang));

  Future<void> setMicSensitivity(String sensitivity) =>
      apply((p) => p.copyWith(micSensitivity: sensitivity));

  Future<void> setScreenWakeLock(bool enabled) =>
      apply((p) => p.copyWith(screenWakeLock: enabled));

  Future<void> setMatchThreshold(double threshold) =>
      apply((p) => p.copyWith(matchThreshold: threshold));
}

/// Onboarding completion flag
final onboardingCompleteProvider = Provider<bool>((ref) {
  final prefs = ref.read(sharedPreferencesProvider);
  return prefs.getBool(AppConstants.prefOnboardingComplete) ?? false;
});

final onboardingCompleteNotifierProvider =
    StateProvider<bool>((ref) {
  final prefs = ref.read(sharedPreferencesProvider);
  return prefs.getBool(AppConstants.prefOnboardingComplete) ?? false;
});
