import 'package:flutter/material.dart';
import '../../core/constants/alarm_tones.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/time_formatter.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/daily_alarm.dart';
import 'conflict_badge.dart';

class DailyAlarmCard extends StatelessWidget {
  const DailyAlarmCard({
    super.key,
    required this.alarm,
    required this.conflictInfo,
    required this.onToggle,
    required this.onTap,
    required this.onDelete,
  });

  final DailyAlarm alarm;
  final DailyConflictInfo? conflictInfo;
  final ValueChanged<bool> onToggle;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tone = AlarmTones.byId(alarm.toneId);
    final muted = !alarm.isEnabled;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              // الوقت
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        TimeFormatter.formatClockOnly(alarm.hour, alarm.minute),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: muted
                              ? theme.colorScheme.onSurface.withValues(alpha: 0.38)
                              : theme.colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        TimeFormatter.periodLabel(alarm.hour),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: muted
                              ? theme.colorScheme.onSurface.withValues(alpha: 0.35)
                              : AppTheme.accentAmber,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(
                        Icons.repeat_rounded,
                        size: 13,
                        color: AppTheme.accentTeal,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'كل يوم',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppTheme.accentTeal,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(width: 14),
              // العنوان والتفاصيل
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alarm.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: muted
                            ? theme.colorScheme.onSurface.withValues(alpha: 0.45)
                            : theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      tone.nameAr,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                      ),
                    ),
                    if (conflictInfo != null && conflictInfo!.hasConflict) ...[
                      const SizedBox(height: 6),
                      ConflictBadge(
                        compact: true,
                        label:
                            'تعارض مع: ${conflictInfo!.conflictingWeekdays.map((d) => d.shortNameAr).join('، ')}',
                      ),
                    ],
                  ],
                ),
              ),
              // التحكم
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Switch.adaptive(
                    value: alarm.isEnabled,
                    onChanged: onToggle,
                  ),
                  IconButton(
                    tooltip: 'حذف',
                    visualDensity: VisualDensity.compact,
                    iconSize: 19,
                    onPressed: onDelete,
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.45),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
