import 'package:flutter/material.dart';
import '../../core/constants/alarm_tones.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/time_formatter.dart';
import '../../domain/entities/alarm_item.dart';
import 'conflict_badge.dart';

class DayAlarmItemCard extends StatelessWidget {
  const DayAlarmItemCard({
    super.key,
    required this.item,
    required this.groupEnabled,
    required this.hasConflict,
    required this.onToggle,
    required this.onTap,
    required this.onCopy,
    required this.onDelete,
  });

  final AlarmItem item;
  final bool groupEnabled;
  final bool hasConflict;
  final ValueChanged<bool> onToggle;
  final VoidCallback onTap;
  final VoidCallback onCopy;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tone = AlarmTones.byId(item.toneId);
    final effectiveEnabled = groupEnabled && item.isEnabled;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        TimeFormatter.formatClockOnly(item.hour, item.minute),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: effectiveEnabled
                              ? theme.colorScheme.onSurface
                              : theme.colorScheme.onSurface
                                  .withValues(alpha: 0.38),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        TimeFormatter.periodLabel(item.hour),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: effectiveEnabled
                              ? AppTheme.accentAmber
                              : theme.colorScheme.onSurface
                                  .withValues(alpha: 0.35),
                        ),
                      ),
                    ],
                  ),
                  if (!groupEnabled && item.isEnabled)
                    Text(
                      'اليوم موقوف',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.45),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: effectiveEnabled
                            ? theme.colorScheme.onSurface
                            : theme.colorScheme.onSurface.withValues(alpha: 0.45),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${tone.nameAr} • غفوة ${item.snoozeMinutes} د',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                      ),
                    ),
                    if (hasConflict) ...[
                      const SizedBox(height: 6),
                      const ConflictBadge(
                        compact: true,
                        label: 'بنفس توقيت منبه يومي مستقل',
                      ),
                    ],
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Switch.adaptive(
                    value: item.isEnabled,
                    onChanged: onToggle,
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'نسخ إلى يوم آخر',
                        visualDensity: VisualDensity.compact,
                        iconSize: 18,
                        onPressed: onCopy,
                        icon: const Icon(Icons.copy_rounded),
                      ),
                      IconButton(
                        tooltip: 'حذف',
                        visualDensity: VisualDensity.compact,
                        iconSize: 18,
                        onPressed: onDelete,
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          color:
                              theme.colorScheme.onSurface.withValues(alpha: 0.5),
                        ),
                      ),
                    ],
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
