import 'weekday.dart';

/// مجموعة تنبيهات يوم واحد من أيام الأسبوع الـ 7 الثابتة.
class DayAlarmGroup {
  const DayAlarmGroup({
    required this.weekday,
    required this.isEnabled,
    this.customLabel,
  });

  final Weekday weekday;
  final bool isEnabled;
  final String? customLabel;

  DayAlarmGroup copyWith({
    Weekday? weekday,
    bool? isEnabled,
    String? customLabel,
    bool clearCustomLabel = false,
  }) {
    return DayAlarmGroup(
      weekday: weekday ?? this.weekday,
      isEnabled: isEnabled ?? this.isEnabled,
      customLabel:
          clearCustomLabel ? null : (customLabel ?? this.customLabel),
    );
  }
}
