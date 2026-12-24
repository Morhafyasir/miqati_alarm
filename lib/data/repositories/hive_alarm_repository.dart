import '../../domain/entities/alarm_item.dart';
import '../../domain/entities/daily_alarm.dart';
import '../../domain/entities/day_alarm_group.dart';
import '../../domain/entities/weekday.dart';
import '../../domain/repositories/alarm_repository.dart';
import '../datasources/local_alarm_datasource.dart';

class HiveAlarmRepository implements AlarmRepository {
  HiveAlarmRepository(this._dataSource);

  final LocalAlarmDataSource _dataSource;

  @override
  List<DailyAlarm> getDailyAlarms() {
    final list = _dataSource.dailyBox.values.toList();
    list.sort((a, b) => a.minutesSinceMidnight.compareTo(b.minutesSinceMidnight));
    return list;
  }

  @override
  Future<void> saveDailyAlarm(DailyAlarm alarm) async {
    await _dataSource.dailyBox.put(alarm.id, alarm);
  }

  @override
  Future<void> deleteDailyAlarm(String id) async {
    await _dataSource.dailyBox.delete(id);
  }

  @override
  List<DayAlarmGroup> getDayGroups() {
    final groups = <DayAlarmGroup>[];
    for (final day in Weekday.orderedSatToFri) {
      final group = _dataSource.dayGroupsBox.get(day.isoWeekday) ??
          DayAlarmGroup(weekday: day, isEnabled: true);
      groups.add(group);
    }
    return groups;
  }

  @override
  DayAlarmGroup getDayGroup(Weekday weekday) {
    return _dataSource.dayGroupsBox.get(weekday.isoWeekday) ??
        DayAlarmGroup(weekday: weekday, isEnabled: true);
  }

  @override
  Future<void> saveDayGroup(DayAlarmGroup group) async {
    await _dataSource.dayGroupsBox.put(group.weekday.isoWeekday, group);
  }

  @override
  List<AlarmItem> getAllWeekdayItems() {
    final list = _dataSource.alarmItemsBox.values.toList();
    list.sort((a, b) {
      final dayCompare =
          a.groupWeekday.displayOrder.compareTo(b.groupWeekday.displayOrder);
      if (dayCompare != 0) return dayCompare;
      return a.minutesSinceMidnight.compareTo(b.minutesSinceMidnight);
    });
    return list;
  }

  @override
  List<AlarmItem> getItemsForWeekday(Weekday weekday) {
    final list = _dataSource.alarmItemsBox.values
        .where((item) => item.groupWeekday == weekday)
        .toList();
    list.sort((a, b) => a.minutesSinceMidnight.compareTo(b.minutesSinceMidnight));
    return list;
  }

  @override
  Future<void> saveWeekdayItem(AlarmItem item) async {
    await _dataSource.alarmItemsBox.put(item.id, item);
  }

  @override
  Future<void> deleteWeekdayItem(String id) async {
    await _dataSource.alarmItemsBox.delete(id);
  }
}
