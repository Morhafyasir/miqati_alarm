import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/local_alarm_datasource.dart';
import '../../data/repositories/hive_settings_repository.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return HiveSettingsRepository(LocalAlarmDataSource.instance);
});

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    return ref.read(settingsRepositoryProvider).getSettings();
  }

  Future<void> setDuplicatePolicy(DuplicateAlarmPolicy policy) async {
    final updated = state.copyWith(duplicatePolicy: policy);
    await ref.read(settingsRepositoryProvider).saveSettings(updated);
    state = updated;
  }

  Future<void> setDarkTheme(bool enabled) async {
    final updated = state.copyWith(useDarkTheme: enabled);
    await ref.read(settingsRepositoryProvider).saveSettings(updated);
    state = updated;
  }

  Future<void> setDefaultSnooze(int minutes) async {
    final updated = state.copyWith(defaultSnoozeMinutes: minutes);
    await ref.read(settingsRepositoryProvider).saveSettings(updated);
    state = updated;
  }

  Future<void> setDefaultAutoDismiss(int minutes) async {
    final updated = state.copyWith(defaultAutoDismissMinutes: minutes);
    await ref.read(settingsRepositoryProvider).saveSettings(updated);
    state = updated;
  }
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);
