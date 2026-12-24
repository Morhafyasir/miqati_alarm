import '../entities/alarm_item.dart';
import '../entities/daily_alarm.dart';
import '../entities/day_alarm_group.dart';
import '../entities/weekday.dart';

abstract interface class AlarmRepository {
  // المنبهات اليومية المستقلة
  List<DailyAlarm> getDailyAlarms();
  Future<void> saveDailyAlarm(DailyAlarm alarm);
  Future<void> deleteDailyAlarm(String id);

  // مجموعات أيام الأسبوع (7 مجموعات ثابتة)
  List<DayAlarmGroup> getDayGroups();
  DayAlarmGroup getDayGroup(Weekday weekday);
  Future<void> saveDayGroup(DayAlarmGroup group);

  // المنبهات التابعة لأيام الأسبوع
  List<AlarmItem> getAllWeekdayItems();
  List<AlarmItem> getItemsForWeekday(Weekday weekday);
  Future<void> saveWeekdayItem(AlarmItem item);
  Future<void> deleteWeekdayItem(String id);
}
