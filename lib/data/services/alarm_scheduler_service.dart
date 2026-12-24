import 'dart:io';
import 'package:alarm/alarm.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../../core/constants/alarm_tones.dart';
import '../../core/utils/alarm_id_generator.dart';
import '../../domain/entities/alarm_item.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/daily_alarm.dart';
import '../../domain/entities/day_alarm_group.dart';
import '../../domain/entities/scheduled_occurrence.dart';
import '../../domain/usecases/schedule_reconciler.dart';

/// محرك الجدولة الفعلي: يحوّل الحالة المنطقية إلى منبهات نظام دقيقة على Android و iOS.
class AlarmSchedulerService {
  AlarmSchedulerService({
    this.reconciler = const ScheduleReconciler(),
  });

  final ScheduleReconciler reconciler;
  bool _initialized = false;
  tz.Location? _localLocation;

  tz.Location get localLocation => _localLocation ?? tz.local;

  Stream<AlarmSet> get ringingStream => Alarm.ringing;

  Future<void> init() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();
    await refreshTimeZone();

    if (!kIsWeb) {
      await Alarm.init();
    }

    _initialized = true;
  }

  /// يُحدّث المنطقة الزمنية المحلية (عند بدء التشغيل أو عند عودة التطبيق من الخلفية).
  Future<void> refreshTimeZone() async {
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      _localLocation = tz.getLocation(info.identifier);
      tz.setLocalLocation(_localLocation!);
    } catch (_) {
      _localLocation = tz.UTC;
      tz.setLocalLocation(tz.UTC);
    }
  }

  /// يُعيد مزامنة جميع المنبهات النشطة مع النظام تفاضلياً مع الحفاظ على الغفوات النشطة.
  Future<List<ScheduledOccurrence>> syncAll({
    required List<DailyAlarm> dailyAlarms,
    required List<DayAlarmGroup> dayGroups,
    required List<AlarmItem> weekdayItems,
    required DuplicateAlarmPolicy policy,
  }) async {
    await refreshTimeZone();

    final desired = reconciler.buildOccurrences(
      dailyAlarms: dailyAlarms,
      dayGroups: dayGroups,
      weekdayItems: weekdayItems,
      policy: policy,
      location: localLocation,
    );

    if (kIsWeb) return desired;

    final desiredById = {for (final o in desired) o.notificationId: o};
    final existing = await Alarm.getAlarms();
    final existingById = {for (final a in existing) a.id: a};

    // 1. إلغاء المنبهات التي لم تعد مطلوبة (مع استثناء الغفوة الحالية)
    for (final current in existing) {
      if (AlarmIdGenerator.isSnoozeId(current.id)) continue;
      if (!desiredById.containsKey(current.id)) {
        await Alarm.stop(current.id);
      }
    }

    // 2. جدولة المنبهات الجديدة أو التي تغيّرت إعداداتها أو وقتها
    for (final occ in desired) {
      final existingAlarm = existingById[occ.notificationId];
      final targetSettings = _toAlarmSettings(occ);

      final unchanged = existingAlarm != null &&
          existingAlarm.dateTime.millisecondsSinceEpoch ==
              targetSettings.dateTime.millisecondsSinceEpoch &&
          existingAlarm.assetAudioPath == targetSettings.assetAudioPath &&
          existingAlarm.vibrate == targetSettings.vibrate &&
          existingAlarm.notificationSettings.title ==
              targetSettings.notificationSettings.title &&
          existingAlarm.notificationSettings.body ==
              targetSettings.notificationSettings.body;

      if (!unchanged) {
        await Alarm.set(alarmSettings: targetSettings);
      }
    }

    return desired;
  }

  /// يجدول منبه غفوة لمرة واحدة في نطاق معرفات منفصل عن المنبهات المتكررة.
  Future<void> scheduleSnooze({
    required int baseAlarmId,
    required String title,
    required String groupLabel,
    required int snoozeMinutes,
    required String assetAudioPath,
    required bool vibrate,
    required double volume,
  }) async {
    if (kIsWeb) return;

    final snoozeId = AlarmIdGenerator.forSnooze(baseAlarmId);
    final triggerAt = DateTime.now().add(Duration(minutes: snoozeMinutes));

    final settings = AlarmSettings(
      id: snoozeId,
      dateTime: triggerAt,
      assetAudioPath: assetAudioPath,
      loopAudio: true,
      vibrate: vibrate,
      warningNotificationOnKill: Platform.isIOS,
      androidFullScreenIntent: true,
      volumeSettings: VolumeSettings.fade(
        volume: volume,
        fadeDuration: const Duration(seconds: 2),
        volumeEnforced: true,
      ),
      notificationSettings: NotificationSettings(
        title: 'غفوة • $title',
        body: '$groupLabel — تذكير بعد $snoozeMinutes دقيقة',
        stopButton: 'إيقاف',
        icon: 'ic_notification',
      ),
    );

    await Alarm.set(alarmSettings: settings);
  }

  Future<void> stopAlarm(int id) async {
    if (kIsWeb) return;
    await Alarm.stop(id);
  }

  AlarmSettings _toAlarmSettings(ScheduledOccurrence occ) {
    final tone = AlarmTones.byId(occ.toneId);
    final volumeSettings = occ.fadeInSeconds > 0
        ? VolumeSettings.fade(
            volume: occ.volume,
            fadeDuration: Duration(seconds: occ.fadeInSeconds),
            volumeEnforced: true,
          )
        : VolumeSettings.fixed(
            volume: occ.volume,
            volumeEnforced: true,
          );

    return AlarmSettings(
      id: occ.notificationId,
      dateTime: occ.triggerAt,
      assetAudioPath: tone.assetPath,
      loopAudio: true,
      vibrate: occ.vibrate,
      warningNotificationOnKill: Platform.isIOS,
      androidFullScreenIntent: true,
      volumeSettings: volumeSettings,
      notificationSettings: NotificationSettings(
        title: occ.title,
        body: occ.note?.isNotEmpty == true
            ? '${occ.groupLabel} • ${occ.note}'
            : occ.groupLabel,
        stopButton: 'إيقاف',
        icon: 'ic_notification',
      ),
    );
  }
}
