import 'package:hive_ce_flutter/hive_flutter.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/entities/alarm_item.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/daily_alarm.dart';
import '../../domain/entities/day_alarm_group.dart';
import '../../domain/entities/weekday.dart';
import 'hive_adapters.dart';

class LocalAlarmDataSource {
  LocalAlarmDataSource._();

  static final LocalAlarmDataSource instance = LocalAlarmDataSource._();

  late Box<DailyAlarm> dailyBox;
  late Box<DayAlarmGroup> dayGroupsBox;
  late Box<AlarmItem> alarmItemsBox;
  late Box<AppSettings> settingsBox;

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(DailyAlarmAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(DayAlarmGroupAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(AlarmItemAdapter());
    }
    if (!Hive.isAdapterRegistered(4)) {
      Hive.registerAdapter(AppSettingsAdapter());
    }

    dailyBox = await Hive.openBox<DailyAlarm>(AppConstants.dailyAlarmsBox);
    dayGroupsBox = await Hive.openBox<DayAlarmGroup>(AppConstants.dayGroupsBox);
    alarmItemsBox = await Hive.openBox<AlarmItem>(AppConstants.alarmItemsBox);
    settingsBox = await Hive.openBox<AppSettings>(AppConstants.settingsBox);

    await _seedWeekdayGroupsIfNeeded();
    _initialized = true;
  }

  /// يضمن وجود المجموعات الـ 7 الثابتة لأيام الأسبوع دائماً.
  Future<void> _seedWeekdayGroupsIfNeeded() async {
    for (final day in Weekday.orderedSatToFri) {
      if (!dayGroupsBox.containsKey(day.isoWeekday)) {
        await dayGroupsBox.put(
          day.isoWeekday,
          DayAlarmGroup(
            weekday: day,
            isEnabled: true,
          ),
        );
      }
    }
    if (!settingsBox.containsKey(AppConstants.settingsKey)) {
      await settingsBox.put(AppConstants.settingsKey, const AppSettings());
    }
  }
}
