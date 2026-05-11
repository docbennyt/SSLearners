/// Repository for application settings such as global difficulty. For now
/// the value is stored in memory. For persistence you may add Hive storage.
import 'hive_service.dart';

/// Repository for application settings such as global difficulty and onboarding.
class SettingsRepository {
  static const String _keyGlobalDifficulty = 'globalDifficulty';
  static const String _keyOnboardingCompleted = 'onboardingCompleted';
  int get globalDifficulty {
    final value = HiveService.settingsBox.get(_keyGlobalDifficulty);
    if (value is int) {
      return value;
    }
    return 3;
  }

  set globalDifficulty(int value) {
    HiveService.settingsBox.put(_keyGlobalDifficulty, value);
  }

  bool get onboardingCompleted {
    final value = HiveService.settingsBox.get(_keyOnboardingCompleted);
    if (value is bool) {
      return value;
    }
    return false;
  }

  set onboardingCompleted(bool value) {
    HiveService.settingsBox.put(_keyOnboardingCompleted, value);
  }
}