import 'weekday.dart';

/// سياسة التعامل عند تطابق توقيت منبه يومي مستقل مع منبه داخل يوم معين.
enum DuplicateAlarmPolicy {
  preferWeekday(
    'تقديم منبه اليوم',
    'عند التطابق في نفس الدقيقة، يرن منبه اليوم فقط ويُتخطى اليومي لذلك اليوم.',
  ),
  preferDaily(
    'تقديم المنبه اليومي',
    'عند التطابق في نفس الدقيقة، يرن المنبه اليومي فقط ويُتخطى منبه اليوم.',
  ),
  allowBoth(
    'السماح بالاثنين معاً',
    'يرن كلا المنبهين مع عرض شارة توضيحية للتعارض.',
  );

  const DuplicateAlarmPolicy(this.titleAr, this.descriptionAr);
  final String titleAr;
  final String descriptionAr;
}

class AppSettings {
  const AppSettings({
    this.duplicatePolicy = DuplicateAlarmPolicy.preferWeekday,
    this.useDarkTheme = true,
    this.defaultSnoozeMinutes = 5,
    this.defaultAutoDismissMinutes = 5,
  });

  final DuplicateAlarmPolicy duplicatePolicy;
  final bool useDarkTheme;
  final int defaultSnoozeMinutes;
  final int defaultAutoDismissMinutes;

  AppSettings copyWith({
    DuplicateAlarmPolicy? duplicatePolicy,
    bool? useDarkTheme,
    int? defaultSnoozeMinutes,
    int? defaultAutoDismissMinutes,
  }) {
    return AppSettings(
      duplicatePolicy: duplicatePolicy ?? this.duplicatePolicy,
      useDarkTheme: useDarkTheme ?? this.useDarkTheme,
      defaultSnoozeMinutes: defaultSnoozeMinutes ?? this.defaultSnoozeMinutes,
      defaultAutoDismissMinutes:
          defaultAutoDismissMinutes ?? this.defaultAutoDismissMinutes,
    );
  }
}

/// تفاصيل التعارض بين منبه يومي مستقل ومنبهات أيام الأسبوع.
class DailyConflictInfo {
  const DailyConflictInfo({
    required this.dailyAlarmId,
    required this.conflictingWeekdays,
  });

  final String dailyAlarmId;
  final List<Weekday> conflictingWeekdays;

  bool get hasConflict => conflictingWeekdays.isNotEmpty;
}
