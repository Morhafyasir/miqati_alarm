# ميقاتي (Miqati Alarm)

تطبيق منبه احترافي بـ **Flutter** (متوافق مع **Android** و **iOS**) بواجهة عربية RTL، يفصل بوضوح في الواجهة والبيانات ومحرك الجدولة بين:
1. **المنبهات اليومية المستقلة (`DailyAlarm`)**: خارج مجموعات الأسبوع (أذكار، دواء، نوم...).
2. **مجموعات أيام الأسبوع الـ 7 (`DayAlarmGroup` ← `AlarmItem`)**: من السبت إلى الجمعة، مع مفتاح تشغيل/تعطيل كامل لكل يوم وإمكانية نسخ أي منبه لأيام أخرى.
3. **كشف التعارض الذكي**: شارة تحذيرية عند تطابق توقيت منبه يومي مستقل مع منبه داخل يوم محدد، مع 3 سياسات قابلة للتخصيص (`تقديم منبه اليوم` / `تقديم المنبه اليومي` / `السماح بالاثنين معاً`).

## استخراج ملف Release APK مباشرة

تأكد من توفر Flutter SDK (`>=3.35.0`) و Android SDK و Java 17، ثم نفّذ داخل مجلد المشروع:

```bash
flutter clean
flutter pub get
flutter test
flutter build apk --release
```

سيكون ملف الـ APK الجاهز للتثبيت المباشر على هاتف أندرويد في:

```text
build/app/outputs/flutter-apk/app-release.apk
```

### ملاحظة حول التوقيع (Signing)
- تم ضبط `android/app/build.gradle.kts` لاستخدام مفتاح `release` تلقائياً عند وجود ملف `android/key.properties`.
- في حال عدم وجود `key.properties` (للاستخدام الشخصي والتثبيت المباشر)، يُوقّع تلقائياً بمفتاح `debug` حتى يعمل أمر `flutter build apk --release` دون أي أخطاء.
- للنشر على Google Play لاحقاً، أنشئ مفتاح رفع (`upload-keystore.jks`) وأضف `android/key.properties`.

## ما تم تجهيزه لوضع Release على Android
- `android/app/src/main/AndroidManifest.xml`: الأذونات الكاملة (`SCHEDULE_EXACT_ALARM`, `USE_EXACT_ALARM`, `RECEIVE_BOOT_COMPLETED`, `POST_NOTIFICATIONS`, `WAKE_LOCK`, `VIBRATE`, `USE_FULL_SCREEN_INTENT`, `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_MEDIA_PLAYBACK`, `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS`) + `showWhenLocked` و `turnScreenOn`.
- `android/app/proguard-rules.pro`: قواعد الحفاظ على فئات Flutter و `com.gdelataillade.alarm` والخدمات والمستقبلات وGson وKotlin metadata.
- `android/app/src/main/res/raw/keep.xml`: منع `shrinkResources` من حذف أيقونة الإشعار وأيقونة التطبيق والاسم العربي.
- `android/app/src/main/res/values/strings.xml`: الاسم العربي للتطبيق (**ميقاتي**).
- `android/app/src/main/res/mipmap-*/ic_launcher.png`: أيقونة التطبيق بجميع الكثافات.
- `assets/sounds/*.wav`: 4 نغمات فعلية مدمجة جاهزة للتشغيل فوراً.
