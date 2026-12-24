import 'package:hive_ce/hive.dart';
import '../../domain/entities/alarm_item.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/daily_alarm.dart';
import '../../domain/entities/day_alarm_group.dart';
import '../../domain/entities/weekday.dart';

class DailyAlarmAdapter extends TypeAdapter<DailyAlarm> {
  @override
  final int typeId = 1;

  @override
  DailyAlarm read(BinaryReader reader) {
    final map = Map<String, dynamic>.from(reader.readMap());
    return DailyAlarm(
      id: map['id'] as String,
      notificationId: map['notificationId'] as int,
      title: map['title'] as String,
      hour: map['hour'] as int,
      minute: map['minute'] as int,
      isEnabled: map['isEnabled'] as bool,
      toneId: map['toneId'] as String,
      volume: (map['volume'] as num).toDouble(),
      fadeInSeconds: map['fadeInSeconds'] as int,
      vibrate: map['vibrate'] as bool,
      snoozeMinutes: map['snoozeMinutes'] as int,
      autoDismissMinutes: map['autoDismissMinutes'] as int,
      note: map['note'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
    );
  }

  @override
  void write(BinaryWriter writer, DailyAlarm obj) {
    writer.writeMap({
      'id': obj.id,
      'notificationId': obj.notificationId,
      'title': obj.title,
      'hour': obj.hour,
      'minute': obj.minute,
      'isEnabled': obj.isEnabled,
      'toneId': obj.toneId,
      'volume': obj.volume,
      'fadeInSeconds': obj.fadeInSeconds,
      'vibrate': obj.vibrate,
      'snoozeMinutes': obj.snoozeMinutes,
      'autoDismissMinutes': obj.autoDismissMinutes,
      'note': obj.note,
      'createdAt': obj.createdAt.millisecondsSinceEpoch,
    });
  }
}

class DayAlarmGroupAdapter extends TypeAdapter<DayAlarmGroup> {
  @override
  final int typeId = 2;

  @override
  DayAlarmGroup read(BinaryReader reader) {
    final map = Map<String, dynamic>.from(reader.readMap());
    return DayAlarmGroup(
      weekday: Weekday.fromIso(map['isoWeekday'] as int),
      isEnabled: map['isEnabled'] as bool,
      customLabel: map['customLabel'] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, DayAlarmGroup obj) {
    writer.writeMap({
      'isoWeekday': obj.weekday.isoWeekday,
      'isEnabled': obj.isEnabled,
      'customLabel': obj.customLabel,
    });
  }
}

class AlarmItemAdapter extends TypeAdapter<AlarmItem> {
  @override
  final int typeId = 3;

  @override
  AlarmItem read(BinaryReader reader) {
    final map = Map<String, dynamic>.from(reader.readMap());
    return AlarmItem(
      id: map['id'] as String,
      groupWeekday: Weekday.fromIso(map['groupIsoWeekday'] as int),
      notificationId: map['notificationId'] as int,
      title: map['title'] as String,
      hour: map['hour'] as int,
      minute: map['minute'] as int,
      isEnabled: map['isEnabled'] as bool,
      toneId: map['toneId'] as String,
      volume: (map['volume'] as num).toDouble(),
      fadeInSeconds: map['fadeInSeconds'] as int,
      vibrate: map['vibrate'] as bool,
      snoozeMinutes: map['snoozeMinutes'] as int,
      autoDismissMinutes: map['autoDismissMinutes'] as int,
      note: map['note'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
    );
  }

  @override
  void write(BinaryWriter writer, AlarmItem obj) {
    writer.writeMap({
      'id': obj.id,
      'groupIsoWeekday': obj.groupWeekday.isoWeekday,
      'notificationId': obj.notificationId,
      'title': obj.title,
      'hour': obj.hour,
      'minute': obj.minute,
      'isEnabled': obj.isEnabled,
      'toneId': obj.toneId,
      'volume': obj.volume,
      'fadeInSeconds': obj.fadeInSeconds,
      'vibrate': obj.vibrate,
      'snoozeMinutes': obj.snoozeMinutes,
      'autoDismissMinutes': obj.autoDismissMinutes,
      'note': obj.note,
      'createdAt': obj.createdAt.millisecondsSinceEpoch,
    });
  }
}

class AppSettingsAdapter extends TypeAdapter<AppSettings> {
  @override
  final int typeId = 4;

  @override
  AppSettings read(BinaryReader reader) {
    final map = Map<String, dynamic>.from(reader.readMap());
    final policyName = map['duplicatePolicy'] as String? ??
        DuplicateAlarmPolicy.preferWeekday.name;
    final policy = DuplicateAlarmPolicy.values.firstWhere(
      (p) => p.name == policyName,
      orElse: () => DuplicateAlarmPolicy.preferWeekday,
    );

    return AppSettings(
      duplicatePolicy: policy,
      useDarkTheme: map['useDarkTheme'] as bool? ?? true,
      defaultSnoozeMinutes: map['defaultSnoozeMinutes'] as int? ?? 5,
      defaultAutoDismissMinutes: map['defaultAutoDismissMinutes'] as int? ?? 5,
    );
  }

  @override
  void write(BinaryWriter writer, AppSettings obj) {
    writer.writeMap({
      'duplicatePolicy': obj.duplicatePolicy.name,
      'useDarkTheme': obj.useDarkTheme,
      'defaultSnoozeMinutes': obj.defaultSnoozeMinutes,
      'defaultAutoDismissMinutes': obj.defaultAutoDismissMinutes,
    });
  }
}
