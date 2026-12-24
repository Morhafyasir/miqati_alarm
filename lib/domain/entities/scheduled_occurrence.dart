import 'weekday.dart';

enum AlarmSourceKind { daily, weekday, snooze }

/// موعد رنين فعلي محسوب بالمنطقة الزمنية المحلية للجهاز وجاهز للجدولة.
class ScheduledOccurrence {
  const ScheduledOccurrence({
    required this.notificationId,
    required this.sourceId,
    required this.sourceKind,
    required this.title,
    required this.groupLabel,
    required this.triggerAt,
    required this.toneId,
    required this.volume,
    required this.fadeInSeconds,
    required this.vibrate,
    required this.snoozeMinutes,
    required this.autoDismissMinutes,
    this.weekday,
    this.note,
  });

  final int notificationId;
  final String sourceId;
  final AlarmSourceKind sourceKind;
  final String title;
  final String groupLabel;
  final Weekday? weekday;
  final DateTime triggerAt;
  final String toneId;
  final double volume;
  final int fadeInSeconds;
  final bool vibrate;
  final int snoozeMinutes;
  final int autoDismissMinutes;
  final String? note;

  bool get isDaily => sourceKind == AlarmSourceKind.daily;
}
