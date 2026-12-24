import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/alarm_item.dart';
import '../../domain/entities/weekday.dart';
import '../providers/alarm_providers.dart';
import '../widgets/day_alarm_item_card.dart';
import 'alarm_editor_screen.dart';

class DayDetailScreen extends ConsumerWidget {
  const DayDetailScreen({
    super.key,
    required this.weekday,
  });

  final Weekday weekday;

  Future<void> _editCustomLabel(
    BuildContext context,
    WidgetRef ref,
    String? currentLabel,
  ) async {
    final controller = TextEditingController(text: currentLabel ?? '');
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('تسمية مجموعة يوم ${weekday.nameAr}'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'مثال: يوم دوام، محاضرات، إجازة...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result != null) {
      await ref
          .read(alarmBoardProvider.notifier)
          .updateDayGroupLabel(weekday, result);
    }
  }

  Future<void> _copyToOtherDays(
    BuildContext context,
    WidgetRef ref,
    AlarmItem source,
  ) async {
    final selected = <Weekday>{};
    final otherDays = Weekday.orderedSatToFri
        .where((d) => d != source.groupWeekday)
        .toList();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text('نسخ "${source.title}" إلى...'),
          content: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: otherDays.map((day) {
              final isSelected = selected.contains(day);
              return FilterChip(
                label: Text(day.nameAr),
                selected: isSelected,
                onSelected: (v) {
                  setState(() {
                    if (v) {
                      selected.add(day);
                    } else {
                      selected.remove(day);
                    }
                  });
                },
              );
            }).toList(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: selected.isEmpty ? null : () => Navigator.pop(ctx, true),
              child: const Text('نسخ'),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true && selected.isNotEmpty) {
      await ref
          .read(alarmBoardProvider.notifier)
          .copyItemToWeekdays(source, selected.toList());
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'تم نسخ المنبه إلى: ${selected.map((d) => d.nameAr).join('، ')}',
            ),
          ),
        );
      }
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    AlarmItem item,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف المنبه'),
        content: Text('هل تريد حذف "${item.title}" من يوم ${weekday.nameAr}؟'),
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
      await ref.read(alarmBoardProvider.notifier).deleteWeekdayItem(item.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final board = ref.watch(alarmBoardProvider);
    final group = board.groupFor(weekday);
    final items = board.itemsFor(weekday);
    final activeCount = board.activeCountFor(weekday);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'يوم ${weekday.nameAr}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            if (group.customLabel?.isNotEmpty == true)
              Text(
                group.customLabel!,
                style: theme.textTheme.bodySmall,
              ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'تعديل وصف المجموعة',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _editCustomLabel(context, ref, group.customLabel),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          // مفتاح تفعيل/تعطيل اليوم بالكامل
          Card(
            child: SwitchListTile.adaptive(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              title: Text(
                group.isEnabled ? 'مجموعة اليوم مفعّلة' : 'مجموعة اليوم موقوفة',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                group.isEnabled
                    ? '$activeCount منبه نشط من أصل ${items.length}'
                    : 'جميع منبهات هذا اليوم موقوفة مؤقتاً دون حذفها',
              ),
              secondary: Icon(
                group.isEnabled
                    ? Icons.notifications_active_rounded
                    : Icons.notifications_off_outlined,
                color: group.isEnabled ? AppTheme.accentTeal : null,
              ),
              value: group.isEnabled,
              onChanged: (v) => ref
                  .read(alarmBoardProvider.notifier)
                  .toggleDayGroup(weekday, v),
            ),
          ),
          const SizedBox(height: 16),

          if (items.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  children: [
                    Icon(
                      Icons.alarm_add_rounded,
                      size: 46,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.35),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'لا توجد منبهات في يوم ${weekday.nameAr}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'أضف منبهات خاصة بهذا اليوم مثل الاستيقاظ أو الدوام أو التمارين.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...items.map(
              (item) => DayAlarmItemCard(
                item: item,
                groupEnabled: group.isEnabled,
                hasConflict: board.conflictingWeekdayItemIds.contains(item.id),
                onToggle: (v) => ref
                    .read(alarmBoardProvider.notifier)
                    .toggleWeekdayItem(item, v),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AlarmEditorScreen(
                        initialMode: AlarmEditorMode.weekday,
                        initialWeekday: weekday,
                        editingItem: item,
                      ),
                    ),
                  );
                },
                onCopy: () => _copyToOtherDays(context, ref, item),
                onDelete: () => _confirmDelete(context, ref, item),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AlarmEditorScreen(
                initialMode: AlarmEditorMode.weekday,
                initialWeekday: weekday,
              ),
            ),
          );
        },
        icon: const Icon(Icons.add_rounded),
        label: Text('إضافة لـ ${weekday.nameAr}'),
      ),
    );
  }
}
