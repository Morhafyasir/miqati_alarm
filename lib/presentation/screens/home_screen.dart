import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/permission_service.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/daily_alarm.dart';
import '../../domain/entities/weekday.dart';
import '../providers/alarm_providers.dart';
import '../widgets/daily_alarm_card.dart';
import '../widgets/next_alarm_banner.dart';
import '../widgets/weekday_group_tile.dart';
import 'alarm_editor_screen.dart';
import 'day_detail_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  PermissionStatusSummary? _permissions;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    final summary = await ref.read(permissionServiceProvider).checkAll();
    if (mounted) {
      setState(() => _permissions = summary);
    }
  }

  Future<void> _requestPermissions() async {
    final summary =
        await ref.read(permissionServiceProvider).requestEssentialPermissions();
    if (mounted) {
      setState(() => _permissions = summary);
      if (summary.allReady) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('جميع أذونات المنبه مفعّلة بنجاح.')),
        );
      }
    }
  }

  Future<void> _confirmDeleteDaily(DailyAlarm alarm) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف المنبه اليومي'),
        content: Text('هل تريد حذف "${alarm.title}" من المنبهات اليومية؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.warningCoral),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(alarmBoardProvider.notifier).deleteDailyAlarm(alarm.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final board = ref.watch(alarmBoardProvider);
    final today = Weekday.fromIso(DateTime.now().weekday);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ميقاتي',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 22),
            ),
            Text(
              'إدارة يومية وأسبوعية واضحة للتنبيهات',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'الإعدادات وسياسة التعارض',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(alarmBoardProvider.notifier).resyncSchedule();
          await _checkPermissions();
        },
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // تنبيه نقص الأذونات (Android 12/13/14 + البطارية)
                  if (_permissions != null && !_permissions!.allReady) ...[
                    Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.accentAmber.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: AppTheme.accentAmber.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.verified_user_outlined,
                            color: AppTheme.accentAmber,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'فعّل أذونات الإشعارات والمنبه الدقيق واستثناء البطارية لضمان الرنين بالوقت المحدد.',
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                          TextButton(
                            onPressed: _requestPermissions,
                            child: const Text('تفعيل'),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // بطاقة المنبه القادم
                  NextAlarmBanner(occurrence: board.nextOccurrence),
                  const SizedBox(height: 22),

                  // قسم المنبهات اليومية المستقلة
                  Row(
                    children: [
                      const Icon(
                        Icons.repeat_rounded,
                        color: AppTheme.accentTeal,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'المنبهات اليومية المستقلة',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'تتكرر كل يوم خارج مجموعات الأسبوع (${board.activeDailyCount} نشط)',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.6),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton.filledTonal(
                        tooltip: 'إضافة منبه يومي',
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AlarmEditorScreen(
                                initialMode: AlarmEditorMode.daily,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.add_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (board.dailyAlarms.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            Icon(
                              Icons.wb_sunny_outlined,
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.45),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'لا توجد منبهات يومية بعد (مثل: أذكار الصباح، دواء، نوم).',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurface
                                      .withValues(alpha: 0.65),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ...board.dailyAlarms.map(
                      (alarm) => DailyAlarmCard(
                        alarm: alarm,
                        conflictInfo: board.dailyConflicts[alarm.id],
                        onToggle: (v) => ref
                            .read(alarmBoardProvider.notifier)
                            .toggleDailyAlarm(alarm, v),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AlarmEditorScreen(
                                initialMode: AlarmEditorMode.daily,
                                editingDaily: alarm,
                              ),
                            ),
                          );
                        },
                        onDelete: () => _confirmDeleteDaily(alarm),
                      ),
                    ),

                  const SizedBox(height: 22),

                  // عنوان قسم مجموعات أيام الأسبوع
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_view_week_rounded,
                        color: AppTheme.accentAmber,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'مجموعات أيام الأسبوع',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'اضغط على أي يوم لإدارة منبهاته أو تفعيله/إيقافه بالكامل',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.6),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ]),
              ),
            ),

            // شبكة أيام الأسبوع (السبت - الجمعة)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final group = board.dayGroups[index];
                    return WeekdayGroupTile(
                      group: group,
                      activeCount: board.activeCountFor(group.weekday),
                      totalCount: board.totalCountFor(group.weekday),
                      conflictCount: board.conflictCountFor(group.weekday),
                      isToday: group.weekday == today,
                      onToggle: (v) => ref
                          .read(alarmBoardProvider.notifier)
                          .toggleDayGroup(group.weekday, v),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                DayDetailScreen(weekday: group.weekday),
                          ),
                        );
                      },
                    );
                  },
                  childCount: board.dayGroups.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.38,
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AlarmEditorScreen(
                initialMode: AlarmEditorMode.daily,
              ),
            ),
          );
        },
        icon: const Icon(Icons.add_alarm_rounded),
        label: const Text('منبه جديد'),
      ),
    );
  }
}
