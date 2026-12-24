import 'package:timezone/timezone.dart' as tz;
import '../entities/alarm_item.dart';
import '../entities/app_settings.dart';
import '../entities/daily_alarm.dart';
import '../entities/day_alarm_group.dart';
import '../entities/scheduled_occurrence.dart';
import '../entities/weekday.dart';
import 'next_trigger_calculator.dart';

/// يحوّل الهيكلة المنطقية (منبهات يومية مستقلة + مجموعات الأيام الـ 7)
/// إلى قائمة مسطحة من المواعيد الفعلية الدقيقة الجاهزة للجدولة على نظام التشغيل.
class ScheduleReconciler {
  const ScheduleReconciler({
    this.calculator = const NextTriggerCalculator(),
  });

  final NextTriggerCalculator calculator;

  List<ScheduledOccurrence> buildOccurrences({
    required List<DailyAlarm> dailyAlarms,
    required List<DayAlarmGroup> dayGroups,
    required List<AlarmItem> weekdayItems,
    required DuplicateAlarmPolicy policy,
    required tz.Location location,
    tz.TZDateTime? now,
  }) {
    final currentTime = now ?? tz.TZDateTime.now(location);
    final groupsByDay = {for (final g in dayGroups) g.weekday: g};
    final activeDailyTimes = {
      for (final d in dailyAlarms)
        if (d.isEnabled) d.timeKey,
    };

    // جمع الأيام النشطة التي تملك منبهات مفعلة لكل وقت
    final activeWeekdaysByTime = <String, Set<Weekday>>{};
    for (final item in weekdayItems) {
      final group = groupsByDay[item.groupWeekday];
      if (group == null || !group.isEnabled || !item.isEnabled) continue;
      activeWeekdaysByTime
          .putIfAbsent(item.timeKey, () => {})
          .add(item.groupWeekday);
    }

    final occurrences = <ScheduledOccurrence>[];

    // 1. جدولة المنبهات اليومية المستقلة
    for (final daily in dailyAlarms) {
      if (!daily.isEnabled) continue;

      final suppressedDays = policy == DuplicateAlarmPolicy.preferWeekday
          ? (activeWeekdaysByTime[daily.timeKey] ?? const <Weekday>{})
          : const <Weekday>{};

      final trigger = calculator.nextDailyTrigger(
        alarm: daily,
        location: location,
        now: currentTime,
        suppressedWeekdays: suppressedDays,
      );

      if (trigger == null) continue;

      occurrences.add(
        ScheduledOccurrence(
          notificationId: daily.notificationId,
          sourceId: daily.id,
          sourceKind: AlarmSourceKind.daily,
          title: daily.title,
          groupLabel: 'منبه يومي',
          triggerAt: trigger,
          toneId: daily.toneId,
          volume: daily.volume,
          fadeInSeconds: daily.fadeInSeconds,
          vibrate: daily.vibrate,
          snoozeMinutes: daily.snoozeMinutes,
          autoDismissMinutes: daily.autoDismissMinutes,
          note: daily.note,
        ),
      );
    }

    // 2. جدولة منبهات مجموعات أيام الأسبوع
    for (final item in weekdayItems) {
      final group = groupsByDay[item.groupWeekday];
      if (group == null || !group.isEnabled || !item.isEnabled) continue;

      // عند سياسة تقديم اليومي، نتخطى منبه اليوم المتطابق في نفس الدقيقة
      if (policy == DuplicateAlarmPolicy.preferDaily &&
          activeDailyTimes.contains(item.timeKey)) {
        continue;
      }

      final trigger = calculator.nextWeekdayTrigger(
        item: item,
        location: location,
        now: currentTime,
      );

      final custom = group.customLabel?.trim();
      final label = (custom != null && custom.isNotEmpty)
          ? '${group.weekday.nameAr} • $custom'
          : group.weekday.nameAr;

      occurrences.add(
        ScheduledOccurrence(
          notificationId: item.notificationId,
          sourceId: item.id,
          sourceKind: AlarmSourceKind.weekday,
          title: item.title,
          groupLabel: label,
          weekday: item.groupWeekday,
          triggerAt: trigger,
          toneId: item.toneId,
          volume: item.volume,
          fadeInSeconds: item.fadeInSeconds,
          vibrate: item.vibrate,
          snoozeMinutes: item.snoozeMinutes,
          autoDismissMinutes: item.autoDismissMinutes,
          note: item.note,
        ),
      );
    }

    occurrences.sort((a, b) => a.triggerAt.compareTo(b.triggerAt));
    return occurrences;
  }
}
