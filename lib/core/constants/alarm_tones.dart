class AlarmTone {
  const AlarmTone({
    required this.id,
    required this.nameAr,
    required this.descriptionAr,
    required this.assetPath,
  });

  final String id;
  final String nameAr;
  final String descriptionAr;
  final String assetPath;
}

abstract final class AlarmTones {
  static const String defaultToneId = 'classic_bell';

  static const List<AlarmTone> all = [
    AlarmTone(
      id: 'classic_bell',
      nameAr: 'جرس كلاسيكي',
      descriptionAr: 'نغمة واضحة ومتوازنة للاستيقاظ',
      assetPath: 'assets/sounds/classic_bell.wav',
    ),
    AlarmTone(
      id: 'gentle_chime',
      nameAr: 'رنين هادئ',
      descriptionAr: 'تدرّج لطيف للمهام اليومية والأذكار',
      assetPath: 'assets/sounds/gentle_chime.wav',
    ),
    AlarmTone(
      id: 'fajr_calm',
      nameAr: 'سكينة الفجر',
      descriptionAr: 'صوت دافئ ومريح لبداية اليوم',
      assetPath: 'assets/sounds/fajr_calm.wav',
    ),
    AlarmTone(
      id: 'digital_pulse',
      nameAr: 'نبض رقمي',
      descriptionAr: 'تنبيه حاد للمواعيد المهمة',
      assetPath: 'assets/sounds/digital_pulse.wav',
    ),
  ];

  static AlarmTone byId(String id) {
    return all.firstWhere(
      (t) => t.id == id,
      orElse: () => all.first,
    );
  }
}
