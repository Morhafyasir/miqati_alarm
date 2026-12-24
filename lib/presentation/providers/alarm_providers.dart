import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/services/permission_service.dart';
import '../../core/utils/alarm_id_generator.dart';
import '../../data/datasources/local_alarm_datasource.dart';
import '../../data/repositories/hive_alarm_repository.dart';
import '../../data/services/alarm_scheduler_service.dart';
import '../../domain/entities/alarm_item.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/daily_alarm.dart';
import '../../domain/entities/day_alarm_group.dart';
import '../../domain/entities/scheduled_occurrence.dart';
import '../../domain/entities/weekday.dart';
import '../../domain/repositories/alarm_repository.dart';
import '../../domain/usecases/conflict_detector.dart';
import 'settings_provider.dart';

const _uuid = Uuid();

final alarmRepositoryProvider = Provider<AlarmRepository>((ref) {
  return HiveAlarmRepository(LocalAlarmDataSource.instance);
});

final alarmSchedulerProvider = Provider<AlarmSchedulerService>((ref) {
  return AlarmSchedulerService();
});

final permissionServiceProvider = Provider<PermissionService>((ref) {
  return PermissionService();
});

final conflictDetectorProvider = Provider<ConflictDetector>((ref) {
  return const ConflictDetector();
});

class AlarmBoardState {
  const AlarmBoardState({
    required this.dailyAlarms,
    required this.dayGroups,
    required this.weekdayItems,
    required this.scheduledOccurrences,
    required this.dailyConflicts,
    required this.conflictingWeekdayItemIds,
  });

  final List<DailyAlarm> dailyAlarms;
  final List<DayAlarmGroup> dayGroups;
  final List<AlarmItem> weekdayItems;
  final List<ScheduledOccurrence> scheduledOccurrences;
  final Map<String, DailyConflictInfo> dailyConflicts;
  final Set<String> conflictingWeekdayItemIds;

  ScheduledOccurrence? get nextOccurrence =>
      scheduledOccurrences.isEmpty ? null : scheduledOccurrences.first;

  int get activeDailyCount => dailyAlarms.where((d) => d.isEnabled).length;

  DayAlarmGroup groupFor(Weekday weekday) {
    return dayGroups.firstWhere(
      (g) => g.weekday == weekday,
      orElse: () => DayAlarmGroup(weekday: weekday, isEnabled: true),
    );
  }

  List<AlarmItem> itemsFor(Weekday weekday) {
    final list = weekdayItems.where((i) => i.groupWeekday == weekday).toList();
    list.sort((a, b) => a.minutesSinceMidnight.compareTo(b.minutesSinceMidnight));
    return list;
  }

  int activeCountFor(Weekday weekday) {
    final group = groupFor(weekday);
    if (!group.isEnabled) return 0;
    return weekdayItems
        .where((i) => i.groupWeekday == weekday && i.isEnabled)
        .length;
  }

  int conflictCountFor(Weekday weekday) {
    return weekdayItems
        .where((i) =>
            i.groupWeekday == weekday && conflictingWeekdayItemIds.contains(i.id))
        .length;
  }

  int totalCountFor(Weekday weekday) {
    return weekdayItems.where((i) => i.groupWeekday == weekday).length;
  }

  AlarmItem? findWeekdayItemByNotificationId(int notificationId) {
    for (final item in weekdayItems) {
      if (item.notificationId == notificationId) return item;
    }
    return null;
  }

  DailyAlarm? findDailyByNotificationId(int notificationId) {
    for (final d in dailyAlarms) {
      if (d.notificationId == notificationId) return d;
    }
    return null;
  }
}

class AlarmBoardNotifier extends Notifier<AlarmBoardState> {
  @override
  AlarmBoardState build() {
    // إعادة حساب الجدولة تلقائياً عند تغيّر سياسة التعارض في الإعدادات
    final policy = ref.watch(
      settingsProvider.select((s) => s.duplicatePolicy),
    );
    final repo = ref.read(alarmRepositoryProvider);
    final daily = repo.getDailyAlarms();
    final groups = repo.getDayGroups();
    final items = repo.getAllWeekdayItems();

    final computed = _computeState(
      dailyAlarms: daily,
      dayGroups: groups,
      weekdayItems: items,
      policy: policy,
    );

    // مزامنة النظام في الخلفية عند أول تحميل أو تغيّر السياسة
    Future.microtask(() => resyncSchedule());
    return computed;
  }

  AlarmBoardState _computeState({
    required List<DailyAlarm> dailyAlarms,
    required List<DayAlarmGroup> dayGroups,
    required List<AlarmItem> weekdayItems,
    required DuplicateAlarmPolicy policy,
  }) {
    final detector = ref.read(conflictDetectorProvider);
    final scheduler = ref.read(alarmSchedulerProvider);

    final dailyConflicts = detector.detectDailyConflicts(
      dailyAlarms: dailyAlarms,
      dayGroups: dayGroups,
      weekdayItems: weekdayItems,
    );
    final conflictingItemIds = detector.detectConflictingWeekdayItemIds(
      dailyAlarms: dailyAlarms,
      dayGroups: dayGroups,
      weekdayItems: weekdayItems,
    );

    final occurrences = scheduler.reconciler.buildOccurrences(
      dailyAlarms: dailyAlarms,
      dayGroups: dayGroups,
      weekdayItems: weekdayItems,
      policy: policy,
      location: scheduler.localLocation,
    );

    return AlarmBoardState(
      dailyAlarms: dailyAlarms,
      dayGroups: dayGroups,
      weekdayItems: weekdayItems,
      scheduledOccurrences: occurrences,
      dailyConflicts: dailyConflicts,
      conflictingWeekdayItemIds: conflictingItemIds,
    );
  }

  Future<void> _reloadAndSync() async {
    final repo = ref.read(alarmRepositoryProvider);
    final policy = ref.read(settingsProvider).duplicatePolicy;
    final scheduler = ref.read(alarmSchedulerProvider);

    final daily = repo.getDailyAlarms();
    final groups = repo.getDayGroups();
    final items = repo.getAllWeekdayItems();

    final scheduled = await scheduler.syncAll(
      dailyAlarms: daily,
      dayGroups: groups,
      weekdayItems: items,
      policy: policy,
    );

    final detector = ref.read(conflictDetectorProvider);
    state = AlarmBoardState(
      dailyAlarms: daily,
      dayGroups: groups,
      weekdayItems: items,
      scheduledOccurrences: scheduled,
      dailyConflicts: detector.detectDailyConflicts(
        dailyAlarms: daily,
        dayGroups: groups,
        weekdayItems: items,
      ),
      conflictingWeekdayItemIds: detector.detectConflictingWeekdayItemIds(
        dailyAlarms: daily,
        dayGroups: groups,
        weekdayItems: items,
      ),
    );
  }

  Future<void> resyncSchedule() => _reloadAndSync();

  // ---------------- المنبهات اليومية المستقلة ----------------

  Future<void> upsertDailyAlarm({
    String? existingId,
    required String title,
    required int hour,
    required int minute,
    required bool isEnabled,
    required String toneId,
    required double volume,
    required int fadeInSeconds,
    required bool vibrate,
    required int snoozeMinutes,
    required int autoDismissMinutes,
    String? note,
  }) async {
    final repo = ref.read(alarmRepositoryProvider);
    final currentDaily = repo.getDailyAlarms();

    DailyAlarm? existing;
    if (existingId != null) {
      for (final d in currentDaily) {
        if (d.id == existingId) {
          existing = d;
          break;
        }
      }
    }

    final notificationId = existing?.notificationId ??
        AlarmIdGenerator.forDaily(currentDaily.map((d) => d.notificationId));

    final alarm = DailyAlarm(
      id: existing?.id ?? 'daily_${_uuid.v4()}',
      notificationId: notificationId,
      title: title.trim(),
      hour: hour,
      minute: minute,
      isEnabled: isEnabled,
      toneId: toneId,
      volume: volume,
      fadeInSeconds: fadeInSeconds,
      vibrate: vibrate,
      snoozeMinutes: snoozeMinutes,
      autoDismissMinutes: autoDismissMinutes,
      note: note?.trim().isEmpty == true ? null : note?.trim(),
      createdAt: existing?.createdAt ?? DateTime.now(),
    );

    await repo.saveDailyAlarm(alarm);
    await _reloadAndSync();
  }

  Future<void> toggleDailyAlarm(DailyAlarm alarm, bool enabled) async {
    final repo = ref.read(alarmRepositoryProvider);
    await repo.saveDailyAlarm(alarm.copyWith(isEnabled: enabled));
    await _reloadAndSync();
  }

  Future<void> deleteDailyAlarm(String id) async {
    final repo = ref.read(alarmRepositoryProvider);
    await repo.deleteDailyAlarm(id);
    await _reloadAndSync();
  }

  // ---------------- مجموعات أيام الأسبوع ----------------

  Future<void> toggleDayGroup(Weekday weekday, bool enabled) async {
    final repo = ref.read(alarmRepositoryProvider);
    final group = repo.getDayGroup(weekday);
    await repo.saveDayGroup(group.copyWith(isEnabled: enabled));
    await _reloadAndSync();
  }

  Future<void> updateDayGroupLabel(Weekday weekday, String? label) async {
    final repo = ref.read(alarmRepositoryProvider);
    final group = repo.getDayGroup(weekday);
    final trimmed = label?.trim();
    await repo.saveDayGroup(
      group.copyWith(
        customLabel: trimmed,
        clearCustomLabel: trimmed == null || trimmed.isEmpty,
      ),
    );
    await _reloadAndSync();
  }

  // ---------------- منبهات داخل يوم محدد ----------------

  Future<void> upsertWeekdayItem({
    String? existingId,
    required Weekday weekday,
    required String title,
    required int hour,
    required int minute,
    required bool isEnabled,
    required String toneId,
    required double volume,
    required int fadeInSeconds,
    required bool vibrate,
    required int snoozeMinutes,
    required int autoDismissMinutes,
    String? note,
  }) async {
    final repo = ref.read(alarmRepositoryProvider);
    final allItems = repo.getAllWeekdayItems();

    AlarmItem? existing;
    if (existingId != null) {
      for (final item in allItems) {
        if (item.id == existingId) {
          existing = item;
          break;
        }
      }
    }

    // إذا تم نقل المنبه إلى يوم آخر، نمنحه معرفاً ضمن نطاق اليوم الجديد
    final sameDay = existing != null && existing.groupWeekday == weekday;
    final dayIds = repo.getItemsForWeekday(weekday).map((e) => e.notificationId);
    final notificationId =
        sameDay ? existing.notificationId : AlarmIdGenerator.forWeekdayItem(weekday, dayIds);

    final item = AlarmItem(
      id: existing?.id ?? 'day_${weekday.name}_${_uuid.v4()}',
      groupWeekday: weekday,
      notificationId: notificationId,
      title: title.trim(),
      hour: hour,
      minute: minute,
      isEnabled: isEnabled,
      toneId: toneId,
      volume: volume,
      fadeInSeconds: fadeInSeconds,
      vibrate: vibrate,
      snoozeMinutes: snoozeMinutes,
      autoDismissMinutes: autoDismissMinutes,
      note: note?.trim().isEmpty == true ? null : note?.trim(),
      createdAt: existing?.createdAt ?? DateTime.now(),
    );

    await repo.saveWeekdayItem(item);
    await _reloadAndSync();
  }

  Future<void> toggleWeekdayItem(AlarmItem item, bool enabled) async {
    final repo = ref.read(alarmRepositoryProvider);
    await repo.saveWeekdayItem(item.copyWith(isEnabled: enabled));
    await _reloadAndSync();
  }

  Future<void> deleteWeekdayItem(String id) async {
    final repo = ref.read(alarmRepositoryProvider);
    await repo.deleteWeekdayItem(id);
    await _reloadAndSync();
  }

  /// نسخ منبه من يوم إلى يوم أو عدة أيام أخرى دفعة واحدة.
  Future<void> copyItemToWeekdays(
    AlarmItem source,
    List<Weekday> targetDays,
  ) async {
    final repo = ref.read(alarmRepositoryProvider);
    for (final target in targetDays) {
      if (target == source.groupWeekday) continue;
      final existingIds =
          repo.getItemsForWeekday(target).map((e) => e.notificationId);
      final clone = AlarmItem(
        id: 'day_${target.name}_${_uuid.v4()}',
        groupWeekday: target,
        notificationId: AlarmIdGenerator.forWeekdayItem(target, existingIds),
        title: source.title,
        hour: source.hour,
        minute: source.minute,
        isEnabled: source.isEnabled,
        toneId: source.toneId,
        volume: source.volume,
        fadeInSeconds: source.fadeInSeconds,
        vibrate: source.vibrate,
        snoozeMinutes: source.snoozeMinutes,
        autoDismissMinutes: source.autoDismissMinutes,
        note: source.note,
        createdAt: DateTime.now(),
      );
      await repo.saveWeekdayItem(clone);
    }
    await _reloadAndSync();
  }
}

final alarmBoardProvider =
    NotifierProvider<AlarmBoardNotifier, AlarmBoardState>(
  AlarmBoardNotifier.new,
);
