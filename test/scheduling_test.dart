import 'package:flutter_test/flutter_test.dart';
import 'package:miqati_alarm/domain/entities/alarm_item.dart';
import 'package:miqati_alarm/domain/entities/app_settings.dart';
import 'package:miqati_alarm/domain/entities/daily_alarm.dart';
import 'package:miqati_alarm/domain/entities/day_alarm_group.dart';
import 'package:miqati_alarm/domain/entities/weekday.dart';
import 'package:miqati_alarm/domain/usecases/conflict_detector.dart';
import 'package:miqati_alarm/domain/usecases/schedule_reconciler.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

void main() {
  setUpAll(() {
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Riyadh'));
  });

  final now = tz.TZDateTime(tz.local, 2026, 12, 25, 20, 0); // الجمعة 8:00 م

  List<DayAlarmGroup> allGroups({Set<Weekday> disabled = const {}}) {
    return Weekday.orderedSatToFri
        .map((w) => DayAlarmGroup(weekday: w, isEnabled: !disabled.contains(w)))
        .toList();
  }

  DailyAlarm makeDaily({
    required String id,
    required int hour,
    required int minute,
    bool enabled = true,
  }) {
    return DailyAlarm(
      id: id,
      notificationId: 100001,
      title: 'أذكار الصباح',
      hour: hour,
      minute: minute,
      isEnabled: enabled,
      toneId: 'fajr_calm',
      volume: 0.8,
      fadeInSeconds: 3,
      vibrate: true,
      snoozeMinutes: 5,
      autoDismissMinutes: 5,
      createdAt: DateTime(2026, 1, 1),
    );
  }

  AlarmItem makeItem({
    required String id,
    required Weekday day,
    required int hour,
    required int minute,
    bool enabled = true,
  }) {
    return AlarmItem(
      id: id,
      groupWeekday: day,
      notificationId: day.isoWeekday * 1000000,
      title: 'استيقاظ ${day.nameAr}',
      hour: hour,
      minute: minute,
      isEnabled: enabled,
      toneId: 'classic_bell',
      volume: 0.9,
      fadeInSeconds: 3,
      vibrate: true,
      snoozeMinutes: 5,
      autoDismissMinutes: 5,
      createdAt: DateTime(2026, 1, 1),
    );
  }

  test('ConflictDetector catches exact minute overlap on enabled weekday', () {
    const detector = ConflictDetector();
    final daily = [makeDaily(id: 'd1', hour: 6, minute: 30)];
    final items = [
      makeItem(id: 'i1', day: Weekday.saturday, hour: 6, minute: 30),
      makeItem(id: 'i2', day: Weekday.sunday, hour: 6, minute: 30, enabled: false),
    ];

    final conflicts = detector.detectDailyConflicts(
      dailyAlarms: daily,
      dayGroups: allGroups(),
      weekdayItems: items,
    );

    expect(conflicts['d1']?.conflictingWeekdays, [Weekday.saturday]);
  });

  test('preferWeekday skips daily alarm on conflicting Saturday and schedules Sunday', () {
    const reconciler = ScheduleReconciler();
    final daily = [makeDaily(id: 'd1', hour: 6, minute: 30)];
    final items = [
      makeItem(id: 'i1', day: Weekday.saturday, hour: 6, minute: 30),
    ];

    final occ = reconciler.buildOccurrences(
      dailyAlarms: daily,
      dayGroups: allGroups(),
      weekdayItems: items,
      policy: DuplicateAlarmPolicy.preferWeekday,
      location: tz.local,
      now: now, // الجمعة 8:00 م
    );

    expect(occ.length, 2);
    // الأول: منبه السبت الساعة 6:30 ص (26 ديسمبر)
    expect(occ.first.sourceId, 'i1');
    expect(occ.first.triggerAt.weekday, DateTime.saturday);
    // الثاني: المنبه اليومي تخطى السبت وجُدول للأحد (27 ديسمبر)
    expect(occ.last.sourceId, 'd1');
    expect(occ.last.triggerAt.weekday, DateTime.sunday);
  });

  test('Disabling a weekday group cancels all its alarms without touching daily alarms', () {
    const reconciler = ScheduleReconciler();
    final daily = [makeDaily(id: 'd1', hour: 6, minute: 30)];
    final items = [
      makeItem(id: 'i1', day: Weekday.saturday, hour: 6, minute: 30),
    ];

    final occ = reconciler.buildOccurrences(
      dailyAlarms: daily,
      dayGroups: allGroups(disabled: {Weekday.saturday}),
      weekdayItems: items,
      policy: DuplicateAlarmPolicy.preferWeekday,
      location: tz.local,
      now: now,
    );

    expect(occ.length, 1);
    expect(occ.first.sourceId, 'd1');
    expect(occ.first.triggerAt.weekday, DateTime.saturday);
  });
}
