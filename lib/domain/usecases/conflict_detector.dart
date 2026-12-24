import '../entities/alarm_item.dart';
import '../entities/app_settings.dart';
import '../entities/daily_alarm.dart';
import '../entities/day_alarm_group.dart';
import '../entities/weekday.dart';

/// يكشف التعارض الزمني (نفس الساعة والدقيقة) بين المنبهات اليومية المستقلة ومنبهات الأيام.
class ConflictDetector {
  const ConflictDetector();

  /// يُرجع خريطة: dailyAlarmId -> الأيام التي يوجد بها منبه يومي مفعّل بنفس الدقيقة.
  Map<String, DailyConflictInfo> detectDailyConflicts({
    required List<DailyAlarm> dailyAlarms,
    required List<DayAlarmGroup> dayGroups,
    required List<AlarmItem> weekdayItems,
  }) {
    final enabledDays = {
      for (final g in dayGroups)
        if (g.isEnabled) g.weekday,
    };

    // تجميع الأيام التي تملك منبهات نشطة لكل timeKey ("HH:mm")
    final activeDaysByTime = <String, Set<Weekday>>{};
    for (final item in weekdayItems) {
      if (!item.isEnabled || !enabledDays.contains(item.groupWeekday)) continue;
      activeDaysByTime.putIfAbsent(item.timeKey, () => {}).add(item.groupWeekday);
    }

    final result = <String, DailyConflictInfo>{};
    for (final daily in dailyAlarms) {
      if (!daily.isEnabled) continue;
      final days = activeDaysByTime[daily.timeKey];
      if (days != null && days.isNotEmpty) {
        final ordered = Weekday.orderedSatToFri
            .where((w) => days.contains(w))
            .toList();
        result[daily.id] = DailyConflictInfo(
          dailyAlarmId: daily.id,
          conflictingWeekdays: ordered,
        );
      }
    }
    return result;
  }

  /// يُرجع مجموعة معرفات منبهات أيام الأسبوع المتعارضة مع أي منبه يومي مستقل نشط.
  Set<String> detectConflictingWeekdayItemIds({
    required List<DailyAlarm> dailyAlarms,
    required List<DayAlarmGroup> dayGroups,
    required List<AlarmItem> weekdayItems,
  }) {
    final enabledDailyTimes = {
      for (final d in dailyAlarms)
        if (d.isEnabled) d.timeKey,
    };
    final enabledDays = {
      for (final g in dayGroups)
        if (g.isEnabled) g.weekday,
    };

    return {
      for (final item in weekdayItems)
        if (item.isEnabled &&
            enabledDays.contains(item.groupWeekday) &&
            enabledDailyTimes.contains(item.timeKey))
          item.id,
    };
  }
}
