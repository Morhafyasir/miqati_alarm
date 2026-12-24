import '../entities/app_settings.dart';

abstract interface class SettingsRepository {
  AppSettings getSettings();
  Future<void> saveSettings(AppSettings settings);
}
