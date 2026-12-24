import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/time_formatter.dart';
import '../../domain/entities/scheduled_occurrence.dart';
import '../../domain/entities/weekday.dart';

class NextAlarmBanner extends StatelessWidget {
  const NextAlarmBanner({
    super.key,
    required this.occurrence,
  });

  final ScheduledOccurrence? occurrence;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (occurrence == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            colors: isDark
                ? [const Color(0xFF1F264A), const Color(0xFF181D3A)]
                : [const Color(0xFFE8ECFA), const Color(0xFFF1F3FB)],
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.alarm_off_rounded,
              size: 32,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'لا يوجد منبه قادم',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'أضف منبهاً يومياً مستقلاً أو فعّل إحدى مجموعات الأيام.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final occ = occurrence!;
    final diff = occ.triggerAt.difference(DateTime.now());
    final dayName = Weekday.fromIso(occ.triggerAt.weekday).nameAr;
    final formattedTime =
        TimeFormatter.format12h(occ.triggerAt.hour, occ.triggerAt.minute);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Color(0xFF313E88),
            Color(0xFF1E2552),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF313E88).withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: AppTheme.accentAmber.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.alarm_on_rounded,
              color: AppTheme.accentAmber,
              size: 30,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'المنبه القادم • ${TimeFormatter.formatRemaining(diff)}',
                  style: const TextStyle(
                    color: AppTheme.accentAmber,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  occ.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$dayName • $formattedTime • ${occ.groupLabel}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.78),
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
