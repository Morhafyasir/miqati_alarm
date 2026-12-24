import 'dart:async';
import 'package:alarm/alarm.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'data/datasources/local_alarm_datasource.dart';
import 'data/services/alarm_scheduler_service.dart';
import 'presentation/providers/alarm_providers.dart';
import 'presentation/providers/settings_provider.dart';
import 'presentation/screens/alarm_ringing_screen.dart';
import 'presentation/screens/home_screen.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. تهيئة قاعدة البيانات المحلية وبذر مجموعات الأيام الـ 7 الثابتة
  await LocalAlarmDataSource.instance.init();

  // 2. تهيئة المنطقة الزمنية ومحرك المنبهات
  final scheduler = AlarmSchedulerService();
  await scheduler.init();

  runApp(
    ProviderScope(
      overrides: [
        alarmSchedulerProvider.overrideWithValue(scheduler),
      ],
      child: const MiqatiApp(),
    ),
  );
}

class MiqatiApp extends ConsumerStatefulWidget {
  const MiqatiApp({super.key});

  @override
  ConsumerState<MiqatiApp> createState() => _MiqatiAppState();
}

class _MiqatiAppState extends ConsumerState<MiqatiApp>
    with WidgetsBindingObserver {
  StreamSubscription<AlarmSet>? _ringSubscription;
  int? _currentlyShownAlarmId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    if (!kIsWeb) {
      _ringSubscription =
          ref.read(alarmSchedulerProvider).ringingStream.listen(_onAlarmRinging);
    }
  }

  void _onAlarmRinging(AlarmSet alarmSet) {
    if (alarmSet.alarms.isEmpty) {
      _currentlyShownAlarmId = null;
      return;
    }

    final active = alarmSet.alarms.first;
    if (_currentlyShownAlarmId == active.id) return;
    _currentlyShownAlarmId = active.id;

    final nav = rootNavigatorKey.currentState;
    if (nav == null) return;

    nav
        .push(
          MaterialPageRoute(
            builder: (_) => AlarmRingingScreen(alarmSettings: active),
            fullscreenDialog: true,
          ),
        )
        .whenComplete(() {
      if (_currentlyShownAlarmId == active.id) {
        _currentlyShownAlarmId = null;
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // إعادة مزامنة الجدولة عند عودة التطبيق (تحسباً لتغير اليوم أو المنطقة الزمنية)
      ref.read(alarmBoardProvider.notifier).resyncSchedule();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ringSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final useDark = ref.watch(settingsProvider.select((s) => s.useDarkTheme));

    return MaterialApp(
      navigatorKey: rootNavigatorKey,
      debugShowCheckedModeBanner: false,
      title: AppConstants.appName,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: useDark ? ThemeMode.dark : ThemeMode.light,
      home: const HomeScreen(),
    );
  }
}
