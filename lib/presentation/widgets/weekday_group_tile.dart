import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/day_alarm_group.dart';

class WeekdayGroupTile extends StatelessWidget {
  const WeekdayGroupTile({
    super.key,
    required this.group,
    required this.activeCount,
    required this.totalCount,
    required this.conflictCount,
    required this.isToday,
    required this.onTap,
    required this.onToggle,
  });

  final DayAlarmGroup group;
  final int activeCount;
  final int totalCount;
  final int conflictCount;
  final bool isToday;
  final VoidCallback onTap;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEnabled = group.isEnabled;

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isToday
              ? AppTheme.accentAmber.withValues(alpha: 0.75)
              : theme.colorScheme.onSurface.withValues(alpha: 0.08),
          width: isToday ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          group.weekday.nameAr,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: isEnabled
                                ? theme.colorScheme.onSurface
                                : theme.colorScheme.onSurface
                                    .withValues(alpha: 0.45),
                          ),
                        ),
                        if (isToday)
                          const Text(
                            'اليوم',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppTheme.accentAmber,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Transform.scale(
                    scale: 0.82,
                    child: Switch.adaptive(
                      value: isEnabled,
                      onChanged: onToggle,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (group.customLabel?.isNotEmpty == true) ...[
                Text(
                  group.customLabel!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(height: 4),
              ],
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: (isEnabled && activeCount > 0
                              ? AppTheme.accentTeal
                              : theme.colorScheme.onSurface)
                          .withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      !isEnabled
                          ? 'موقوف'
                          : (totalCount == 0
                              ? 'لا توجد منبهات'
                              : '$activeCount نشط من $totalCount'),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isEnabled && activeCount > 0
                            ? AppTheme.accentTeal
                            : theme.colorScheme.onSurface
                                .withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                  if (conflictCount > 0) ...[
                    const SizedBox(width: 6),
                    const Tooltip(
                      message: 'يوجد تعارض مع منبه يومي مستقل',
                      child: Icon(
                        Icons.warning_amber_rounded,
                        size: 16,
                        color: AppTheme.warningCoral,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
