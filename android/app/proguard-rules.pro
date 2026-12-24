# ProGuard / R8 rules for ميقاتي (miqati_alarm) Release APK

# --- Flutter Core & Embedding ---
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.embedding.** { *; }

-keepclassmembers class * {
    @io.flutter.plugin.common.StandardMessageCodec *;
    native <methods>;
}

# --- Alarm Plugin (com.gdelataillade.alarm) ---
-keep class com.gdelataillade.alarm.** { *; }
-dontwarn com.gdelataillade.alarm.**

# --- Android Alarm Components (Services & BroadcastReceivers) ---
-keep public class * extends android.app.Service { *; }
-keep public class * extends android.content.BroadcastReceiver { *; }

# --- Local Notifications (if added later) ---
-keep class com.dexterous.** { *; }
-dontwarn com.dexterous.**

# --- Kotlin / Serialization / Pigeon / Gson ---
-keepattributes *Annotation*,Signature,InnerClasses,EnclosingMethod
-keep class com.google.gson.** { *; }
-keepclassmembers class * {
    @com.google.gson.annotations.SerializedName <fields>;
}
-keepclassmembers enum * {
    public static **[] values();
    public static ** valueOf(java.lang.String);
}

# --- Kotlin Coroutines & Metadata ---
-keepnames class kotlinx.coroutines.internal.MainDispatcherFactory {}
-keepnames class kotlinx.coroutines.CoroutineExceptionHandler {}
-dontwarn kotlinx.serialization.**
-dontwarn org.jetbrains.annotations.**
