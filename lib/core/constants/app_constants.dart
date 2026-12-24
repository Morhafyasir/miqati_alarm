abstract final class AppConstants {
  static const String appName = 'ميقاتي';

  // أسماء صناديق Hive
  static const String dailyAlarmsBox = 'daily_alarms_box';
  static const String dayGroupsBox = 'day_groups_box';
  static const String alarmItemsBox = 'alarm_items_box';
  static const String settingsBox = 'settings_box';

  // مفتاح الإعدادات
  static const String settingsKey = 'app_settings';

  // نطاقات معرفات الإشعارات/المنبهات لمنع أي تصادم بين الأنواع
  static const int dailyIdStart = 100000;
  static const int dailyIdEnd = 999999;

  // لكل يوم نطاق مستقل: isoWeekday * 1_000_000 + offset
  static const int weekdayBlockSize = 1000000;

  // نطاق خاص بالغفوة حتى لا يستبدل المنبه الأصلي
  static const int snoozeIdStart = 9000000;
  static const int snoozeIdEnd = 9999999;

  // القيم الافتراضية للمنبه
  static const int defaultSnoozeMinutes = 5;
  static const int defaultAutoDismissMinutes = 5;
  static const double defaultVolume = 0.85;
  static const int defaultFadeInSeconds = 3;
}
