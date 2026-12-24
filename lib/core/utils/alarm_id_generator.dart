import '../constants/app_constants.dart';
import '../../domain/entities/weekday.dart';

/// يولّد معرفات رقمية ثابتة وفريدة للمنبهات ضمن نطاقات منفصلة لمنع التصادم.
abstract final class AlarmIdGenerator {
  static int forDaily(Iterable<int> existingIds) {
    final used = existingIds.toSet();
    for (var id = AppConstants.dailyIdStart; id <= AppConstants.dailyIdEnd; id++) {
      if (!used.contains(id)) return id;
    }
    throw StateError('تم تجاوز الحد الأقصى للمنبهات اليومية.');
  }

  static int forWeekdayItem(Weekday weekday, Iterable<int> existingIds) {
    final used = existingIds.toSet();
    final start = weekday.isoWeekday * AppConstants.weekdayBlockSize;
    final end = start + AppConstants.weekdayBlockSize - 1;
    for (var id = start; id <= end; id++) {
      if (!used.contains(id)) return id;
    }
    throw StateError('تم تجاوز الحد الأقصى لمنبهات يوم ${weekday.nameAr}.');
  }

  static int forSnooze(int baseAlarmId) {
    final offset = baseAlarmId.abs() % 999999;
    return AppConstants.snoozeIdStart + offset;
  }

  static bool isSnoozeId(int alarmId) =>
      alarmId >= AppConstants.snoozeIdStart && alarmId <= AppConstants.snoozeIdEnd;
}
