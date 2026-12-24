import 'package:timezone/timezone.dart' as tz;
import '../entities/alarm_item.dart';
import '../entities/daily_alarm.dart';
import '../entities/weekday.dart';

/// يحسب الموعد الزمني القادم بدقة مع مراعاة المنطقة الزمنية وتغيير اليوم والتوقيت الصيفي (DST).
class NextTriggerCalculator {
  const NextTriggerCalculator();

  /// يحسب أقرب موعد للمنبه اليومي المستقل، مع تخطي الأيام المحظورة (عند سياسة تقديم منبه اليوم).
  tz.TZDateTime? nextDailyTrigger({
    required DailyAlarm alarm,
    required tz.Location location,
    required tz.TZDateTime now,
    Set<Weekday> suppressedWeekdays = const {},
  }) {
    for (var dayOffset = 0; dayOffset <= 7; dayOffset++) {
      final candidateDate = tz.TZDateTime(
        location,
        now.year,
        now.month,
        now.day + dayOffset,
        alarm.hour,
        alarm.minute,
      );

      if (!candidateDate.isAfter(now)) continue;

      final weekday = Weekday.fromIso(candidateDate.weekday);
      if (suppressedWeekdays.contains(weekday)) continue;

      return candidateDate;
    }
    // في حالة نادرة: جميع الأيام السبعة متعارضة ومُتخطاة لصالح منبهات الأيام
    return null;
  }

  /// يحسب أقرب موعد لمنبه داخل يوم محدد من أيام الأسبوع.
  tz.TZDateTime nextWeekdayTrigger({
    required AlarmItem item,
    required tz.Location location,
    required tz.TZDateTime now,
  }) {
    var daysUntil = (item.groupWeekday.isoWeekday - now.weekday + 7) % 7;

    var candidate = tz.TZDateTime(
      location,
      now.year,
      now.month,
      now.day + daysUntil,
      item.hour,
      item.minute,
    );

    if (!candidate.isAfter(now)) {
      daysUntil += 7;
      candidate = tz.TZDateTime(
        location,
        now.year,
        now.month,
        now.day + daysUntil,
        item.hour,
        item.minute,
      );
    }

    return candidate;
  }
}
