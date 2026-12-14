import 'package:shared_preferences/shared_preferences.dart';

/// Device-local storage for onboarding state.
///
/// Implementations may throw any exception from the underlying storage; the
/// repository translates them into `Failure`s.
abstract interface class OnboardingLocalDataSource {
  Future<bool> readCompleted();

  Future<void> writeCompleted();
}

/// Stores the onboarding completion flag in shared_preferences so it
/// survives app restarts.
class SharedPreferencesOnboardingLocalDataSource
    implements OnboardingLocalDataSource {
  SharedPreferencesOnboardingLocalDataSource(this._preferences);

  /// Preference key. Changing it would show onboarding again to every user.
  static const completedKey = 'onboarding.completed';

  final SharedPreferencesAsync _preferences;

  @override
  Future<bool> readCompleted() async =>
      await _preferences.getBool(completedKey) ?? false;

  @override
  Future<void> writeCompleted() => _preferences.setBool(completedKey, true);
}
