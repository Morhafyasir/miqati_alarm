import '../../core/constants/app_constants.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/local_alarm_datasource.dart';

class HiveSettingsRepository implements SettingsRepository {
  HiveSettingsRepository(this._dataSource);

  final LocalAlarmDataSource _dataSource;

  @override
  AppSettings getSettings() {
    return _dataSource.settingsBox.get(AppConstants.settingsKey) ??
        const AppSettings();
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    await _dataSource.settingsBox.put(AppConstants.settingsKey, settings);
  }
}
