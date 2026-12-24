import 'dart:async';
import 'package:alarm/alarm.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/time_formatter.dart';
import '../providers/alarm_providers.dart';
import '../providers/settings_provider.dart';

class AlarmRingingScreen extends ConsumerStatefulWidget {
  const AlarmRingingScreen({
    super.key,
    required this.alarmSettings,
  });

  final AlarmSettings alarmSettings;

  @override
  ConsumerState<AlarmRingingScreen> createState() => _AlarmRingingScreenState();
}

class _AlarmRingingScreenState extends ConsumerState<AlarmRingingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  Timer? _autoDismissTimer;
  Timer? _clockTimer;
  DateTime _now = DateTime.now();

  late String _title;
  late String _groupLabel;
  late int _snoozeMinutes;
  late int _autoDismissMinutes;
  bool _handling = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);

    _resolveMetadata();

    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });

    _autoDismissTimer = Timer(
      Duration(minutes: _autoDismissMinutes),
      () => _stopAlarm(autoStopped: true),
    );
  }

  void _resolveMetadata() {
    final board = ref.read(alarmBoardProvider);
    final defaults = ref.read(settingsProvider);
    final id = widget.alarmSettings.id;

    final daily = board.findDailyByNotificationId(id);
    if (daily != null) {
      _title = daily.title;
      _groupLabel = 'منبه يومي مستقل';
      _snoozeMinutes = daily.snoozeMinutes;
      _autoDismissMinutes = daily.autoDismissMinutes;
      return;
    }

    final item = board.findWeekdayItemByNotificationId(id);
    if (item != null) {
      final group = board.groupFor(item.groupWeekday);
      final custom = group.customLabel?.trim();
      _title = item.title;
      _groupLabel = (custom != null && custom.isNotEmpty)
          ? '${group.weekday.nameAr} • $custom'
          : group.weekday.nameAr;
      _snoozeMinutes = item.snoozeMinutes;
      _autoDismissMinutes = item.autoDismissMinutes;
      return;
    }

    // حالة الغفوة أو Fallback
    _title = widget.alarmSettings.notificationSettings.title;
    _groupLabel = widget.alarmSettings.notificationSettings.body;
    _snoozeMinutes = defaults.defaultSnoozeMinutes;
    _autoDismissMinutes = defaults.defaultAutoDismissMinutes;
  }

  Future<void> _stopAlarm({bool autoStopped = false}) async {
    if (_handling) return;
    _handling = true;
    _autoDismissTimer?.cancel();

    final scheduler = ref.read(alarmSchedulerProvider);
    await scheduler.stopAlarm(widget.alarmSettings.id);
    // إعادة جدولة التكرار القادم فوراً (غداً لليومي أو الأسبوع القادم لليوم)
    await ref.read(alarmBoardProvider.notifier).resyncSchedule();

    if (mounted) {
      if (autoStopped) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تم إيقاف "$_title" تلقائياً.')),
        );
      }
      Navigator.of(context).pop();
    }
  }

  Future<void> _snoozeAlarm() async {
    if (_handling) return;
    _handling = true;
    _autoDismissTimer?.cancel();

    final scheduler = ref.read(alarmSchedulerProvider);
    await scheduler.stopAlarm(widget.alarmSettings.id);
    await scheduler.scheduleSnooze(
      baseAlarmId: widget.alarmSettings.id,
      title: _title,
      groupLabel: _groupLabel,
      snoozeMinutes: _snoozeMinutes,
      assetAudioPath: widget.alarmSettings.assetAudioPath,
      vibrate: widget.alarmSettings.vibrate,
      volume: widget.alarmSettings.volumeSettings.volume ?? 0.85,
    );
    await ref.read(alarmBoardProvider.notifier).resyncSchedule();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تم تأجيل المنبه $_snoozeMinutes دقائق.')),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _autoDismissTimer?.cancel();
    _clockTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF1F2758),
                Color(0xFF0E1124),
              ],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // شارة المجموعة أو اليوم
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.accentAmber.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: AppTheme.accentAmber.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Text(
                      _groupLabel,
                      style: const TextStyle(
                        color: AppTheme.accentAmber,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),

                  // الساعة وأيقونة الرنين
                  Column(
                    children: [
                      ScaleTransition(
                        scale: Tween<double>(begin: 0.94, end: 1.08)
                            .animate(CurvedAnimation(
                          parent: _pulseController,
                          curve: Curves.easeInOut,
                        )),
                        child: Container(
                          width: 112,
                          height: 112,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppTheme.accentAmber.withValues(alpha: 0.18),
                          ),
                          child: const Icon(
                            Icons.alarm_rounded,
                            size: 62,
                            color: AppTheme.accentAmber,
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      Text(
                        TimeFormatter.format12h(_now.hour, _now.minute),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 56,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  // أزرار الغفوة والإيقاف
                  Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _snoozeAlarm,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: BorderSide(
                              color: Colors.white.withValues(alpha: 0.4),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          icon: const Icon(Icons.snooze_rounded),
                          label: Text(
                            'غفوة ($_snoozeMinutes دقائق)',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _stopAlarm,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppTheme.accentAmber,
                            foregroundColor: AppTheme.darkBg,
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          icon: const Icon(Icons.stop_circle_outlined, size: 26),
                          label: const Text(
                            'إيقاف المنبه',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
