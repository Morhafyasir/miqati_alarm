import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/app_settings.dart';
import '../providers/alarm_providers.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('الإعدادات'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'سياسة التعارض بين اليومي ومجموعات الأسبوع',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: RadioGroup<DuplicateAlarmPolicy>(
              groupValue: settings.duplicatePolicy,
              onChanged: (value) {
                if (value != null) {
                  notifier.setDuplicatePolicy(value);
                }
              },
              child: Column(
                children: DuplicateAlarmPolicy.values.map((policy) {
                  return RadioListTile<DuplicateAlarmPolicy>(
                    title: Text(
                      policy.titleAr,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(policy.descriptionAr),
                    value: policy,
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'المظهر والافتراضيات',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                SwitchListTile.adaptive(
                  title: const Text('الوضع الداكن'),
                  secondary: const Icon(Icons.dark_mode_outlined),
                  value: settings.useDarkTheme,
                  onChanged: notifier.setDarkTheme,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.snooze_rounded),
                  title: const Text('مدة الغفوة الافتراضية'),
                  trailing: DropdownButton<int>(
                    value: settings.defaultSnoozeMinutes,
                    underline: const SizedBox.shrink(),
                    items: const [3, 5, 10, 15, 20].map((m) {
                      return DropdownMenuItem(
                        value: m,
                        child: Text('$m دقائق'),
                      );
                    }).toList(),
                    onChanged: (v) {
                      if (v != null) notifier.setDefaultSnooze(v);
                    },
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.timer_off_outlined),
                  title: const Text('الإيقاف التلقائي الافتراضي'),
                  trailing: DropdownButton<int>(
                    value: settings.defaultAutoDismissMinutes,
                    underline: const SizedBox.shrink(),
                    items: const [1, 3, 5, 10, 15].map((m) {
                      return DropdownMenuItem(
                        value: m,
                        child: Text('$m دقائق'),
                      );
                    }).toList(),
                    onChanged: (v) {
                      if (v != null) notifier.setDefaultAutoDismiss(v);
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Card(
            child: ListTile(
              leading: const Icon(Icons.security_rounded),
              title: const Text('أذونات النظام والبطارية'),
              subtitle: const Text(
                'افتح إعدادات التطبيق لاستثنائه من قيود البطارية على أجهزة Xiaomi/Samsung/Huawei.',
              ),
              trailing: const Icon(Icons.open_in_new_rounded),
              onTap: () =>
                  ref.read(permissionServiceProvider).openSystemSettings(),
            ),
          ),
        ],
      ),
    );
  }
}
