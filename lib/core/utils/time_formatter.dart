abstract final class TimeFormatter {
  static String format12h(int hour, int minute) {
    final period = hour >= 12 ? 'م' : 'ص';
    final h12 = hour % 12 == 0 ? 12 : hour % 12;
    final mm = minute.toString().padLeft(2, '0');
    return '$h12:$mm $period';
  }

  static String formatClockOnly(int hour, int minute) {
    final h12 = hour % 12 == 0 ? 12 : hour % 12;
    final mm = minute.toString().padLeft(2, '0');
    return '$h12:$mm';
  }

  static String periodLabel(int hour) => hour >= 12 ? 'م' : 'ص';

  /// مفتاح توحيد الوقت بدقة الدقيقة لاكتشاف التعارض (مثال: "06:30").
  static String timeKey(int hour, int minute) =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  static String formatRemaining(Duration diff) {
    if (diff.isNegative) return 'الآن';
    final days = diff.inDays;
    final hours = diff.inHours % 24;
    final minutes = diff.inMinutes % 60;

    final parts = <String>[];
    if (days > 0) {
      parts.add(days == 1 ? 'يوم' : '$days أيام');
    }
    if (hours > 0) {
      parts.add(hours == 1 ? 'ساعة' : (hours == 2 ? 'ساعتين' : '$hours ساعات'));
    }
    if (minutes > 0 && days == 0) {
      parts.add(minutes == 1 ? 'دقيقة' : '$minutes دقيقة');
    }
    if (parts.isEmpty) {
      return 'أقل من دقيقة';
    }
    return 'بعد ${parts.join(' و')}';
  }
}
