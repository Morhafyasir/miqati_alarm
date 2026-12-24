/// يمثّل أيام الأسبوع بترتيب العرض العربي (السبت ← الجمعة)
/// مع الاحتفاظ بقيمة `isoWeekday` القياسية (الاثنين=1 .. الأحد=7) للتوافق مع DateTime.weekday.
enum Weekday {
  saturday(DateTime.saturday, 'السبت', 'سبت', 0),
  sunday(DateTime.sunday, 'الأحد', 'أحد', 1),
  monday(DateTime.monday, 'الاثنين', 'اثن', 2),
  tuesday(DateTime.tuesday, 'الثلاثاء', 'ثلا', 3),
  wednesday(DateTime.wednesday, 'الأربعاء', 'أرب', 4),
  thursday(DateTime.thursday, 'الخميس', 'خميس', 5),
  friday(DateTime.friday, 'الجمعة', 'جمعة', 6);

  const Weekday(this.isoWeekday, this.nameAr, this.shortNameAr, this.displayOrder);

  final int isoWeekday;
  final String nameAr;
  final String shortNameAr;
  final int displayOrder;

  static List<Weekday> get orderedSatToFri => Weekday.values;

  static Weekday fromIso(int isoWeekday) {
    return Weekday.values.firstWhere(
      (d) => d.isoWeekday == isoWeekday,
      orElse: () => Weekday.saturday,
    );
  }
}
