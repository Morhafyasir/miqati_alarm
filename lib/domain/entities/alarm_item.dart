import '../../core/utils/time_formatter.dart';
import 'weekday.dart';

/// منبه تابع لمجموعة يوم محدد من أيام الأسبوع.
class AlarmItem {
  const AlarmItem({
    required this.id,
    required this.groupWeekday,
    required this.notificationId,
    required this.title,
    required this.hour,
    required this.minute,
    required this.isEnabled,
    required this.toneId,
    required this.volume,
    required this.fadeInSeconds,
    required this.vibrate,
    required this.snoozeMinutes,
    required this.autoDismissMinutes,
    required this.createdAt,
    this.note,
  });

  final String id;
  final Weekday groupWeekday;
  final int notificationId;
  final String title;
  final int hour;
  final int minute;
  final bool isEnabled;
  final String toneId;
  final double volume;
  final int fadeInSeconds;
  final bool vibrate;
  final int snoozeMinutes;
  final int autoDismissMinutes;
  final String? note;
  final DateTime createdAt;

  String get timeKey => TimeFormatter.timeKey(hour, minute);

  int get minutesSinceMidnight => hour * 60 + minute;

  AlarmItem copyWith({
    String? id,
    Weekday? groupWeekday,
    int? notificationId,
    String? title,
    int? hour,
    int? minute,
    bool? isEnabled,
    String? toneId,
    double? volume,
    int? fadeInSeconds,
    bool? vibrate,
    int? snoozeMinutes,
    int? autoDismissMinutes,
    String? note,
    bool clearNote = false,
    DateTime? createdAt,
  }) {
    return AlarmItem(
      id: id ?? this.id,
      groupWeekday: groupWeekday ?? this.groupWeekday,
      notificationId: notificationId ?? this.notificationId,
      title: title ?? this.title,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      isEnabled: isEnabled ?? this.isEnabled,
      toneId: toneId ?? this.toneId,
      volume: volume ?? this.volume,
      fadeInSeconds: fadeInSeconds ?? this.fadeInSeconds,
      vibrate: vibrate ?? this.vibrate,
      snoozeMinutes: snoozeMinutes ?? this.snoozeMinutes,
      autoDismissMinutes: autoDismissMinutes ?? this.autoDismissMinutes,
      note: clearNote ? null : (note ?? this.note),
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
