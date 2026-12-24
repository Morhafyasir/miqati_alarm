import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/alarm_tones.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/time_formatter.dart';
import '../../domain/entities/alarm_item.dart';
import '../../domain/entities/daily_alarm.dart';
import '../../domain/entities/weekday.dart';
import '../providers/alarm_providers.dart';
import '../providers/settings_provider.dart';
import '../widgets/conflict_badge.dart';

enum AlarmEditorMode { daily, weekday }

class AlarmEditorScreen extends ConsumerStatefulWidget {
  const AlarmEditorScreen({
    super.key,
    required this.initialMode,
    this.initialWeekday,
    this.editingDaily,
    this.editingItem,
  });

  final AlarmEditorMode initialMode;
  final Weekday? initialWeekday;
  final DailyAlarm? editingDaily;
  final AlarmItem? editingItem;

  @override
  ConsumerState<AlarmEditorScreen> createState() => _AlarmEditorScreenState();
}

class _AlarmEditorScreenState extends ConsumerState<AlarmEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _noteController;

  late AlarmEditorMode _mode;
  late Weekday _selectedWeekday;
  late TimeOfDay _selectedTime;
  late String _selectedToneId;
  late double _volume;
  late int _fadeInSeconds;
  late bool _vibrate;
  late int _snoozeMinutes;
  late int _autoDismissMinutes;
  late bool _isEnabled;
  bool _saving = false;

  bool get _isEditing =>
      widget.editingDaily != null || widget.editingItem != null;

  @override
  void initState() {
    super.initState();
    final defaults = ref.read(settingsProvider);

    if (widget.editingDaily != null) {
      final d = widget.editingDaily!;
      _mode = AlarmEditorMode.daily;
      _selectedWeekday = widget.initialWeekday ?? Weekday.saturday;
      _selectedTime = TimeOfDay(hour: d.hour, minute: d.minute);
      _titleController = TextEditingController(text: d.title);
      _noteController = TextEditingController(text: d.note ?? '');
      _selectedToneId = d.toneId;
      _volume = d.volume;
      _fadeInSeconds = d.fadeInSeconds;
      _vibrate = d.vibrate;
      _snoozeMinutes = d.snoozeMinutes;
      _autoDismissMinutes = d.autoDismissMinutes;
      _isEnabled = d.isEnabled;
    } else if (widget.editingItem != null) {
      final i = widget.editingItem!;
      _mode = AlarmEditorMode.weekday;
      _selectedWeekday = i.groupWeekday;
      _selectedTime = TimeOfDay(hour: i.hour, minute: i.minute);
      _titleController = TextEditingController(text: i.title);
      _noteController = TextEditingController(text: i.note ?? '');
      _selectedToneId = i.toneId;
      _volume = i.volume;
      _fadeInSeconds = i.fadeInSeconds;
      _vibrate = i.vibrate;
      _snoozeMinutes = i.snoozeMinutes;
      _autoDismissMinutes = i.autoDismissMinutes;
      _isEnabled = i.isEnabled;
    } else {
      final nowPlus = DateTime.now().add(const Duration(minutes: 5));
      _mode = widget.initialMode;
      _selectedWeekday =
          widget.initialWeekday ?? Weekday.fromIso(nowPlus.weekday);
      _selectedTime = TimeOfDay(hour: nowPlus.hour, minute: nowPlus.minute);
      _titleController = TextEditingController();
      _noteController = TextEditingController();
      _selectedToneId = AlarmTones.defaultToneId;
      _volume = 0.85;
      _fadeInSeconds = 3;
      _vibrate = true;
      _snoozeMinutes = defaults.defaultSnoozeMinutes;
      _autoDismissMinutes = defaults.defaultAutoDismissMinutes;
      _isEnabled = true;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  String? _previewConflictMessage() {
    final board = ref.watch(alarmBoardProvider);
    final key = TimeFormatter.timeKey(_selectedTime.hour, _selectedTime.minute);

    if (_mode == AlarmEditorMode.daily) {
      final days = board.weekdayItems
          .where((item) =>
              item.isEnabled &&
              board.groupFor(item.groupWeekday).isEnabled &&
              item.timeKey == key)
          .map((e) => e.groupWeekday)
          .toSet();
      if (days.isEmpty) return null;
      final names = Weekday.orderedSatToFri
          .where(days.contains)
          .map((e) => e.nameAr)
          .join('، ');
      return 'يوجد منبه بنفس هذا الوقت في: $names';
    } else {
      final hasDaily = board.dailyAlarms.any(
        (d) => d.isEnabled && d.timeKey == key,
      );
      if (!hasDaily) return null;
      return 'يوجد منبه يومي مستقل بنفس هذا التوقيت (${TimeFormatter.format12h(_selectedTime.hour, _selectedTime.minute)})';
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);

    try {
      final notifier = ref.read(alarmBoardProvider.notifier);
      final title = _titleController.text.trim();
      final note = _noteController.text.trim();

      if (_mode == AlarmEditorMode.daily) {
        // عند تحويل منبه يومي تابع ليوم إلى منبه يومي مستقل أثناء التعديل
        if (widget.editingItem != null) {
          await notifier.deleteWeekdayItem(widget.editingItem!.id);
        }
        await notifier.upsertDailyAlarm(
          existingId: widget.editingDaily?.id,
          title: title,
          hour: _selectedTime.hour,
          minute: _selectedTime.minute,
          isEnabled: _isEnabled,
          toneId: _selectedToneId,
          volume: _volume,
          fadeInSeconds: _fadeInSeconds,
          vibrate: _vibrate,
          snoozeMinutes: _snoozeMinutes,
          autoDismissMinutes: _autoDismissMinutes,
          note: note,
        );
      } else {
        if (widget.editingDaily != null) {
          await notifier.deleteDailyAlarm(widget.editingDaily!.id);
        }
        await notifier.upsertWeekdayItem(
          existingId: widget.editingItem?.id,
          weekday: _selectedWeekday,
          title: title,
          hour: _selectedTime.hour,
          minute: _selectedTime.minute,
          isEnabled: _isEnabled,
          toneId: _selectedToneId,
          volume: _volume,
          fadeInSeconds: _fadeInSeconds,
          vibrate: _vibrate,
          snoozeMinutes: _snoozeMinutes,
          autoDismissMinutes: _autoDismissMinutes,
          note: note,
        );
      }

      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final conflictMsg = _previewConflictMessage();

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'تعديل المنبه' : 'إضافة منبه جديد'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
          children: [
            // منتقي الوقت البارز
            Card(
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: _pickTime,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Column(
                    children: [
                      Text(
                        'وقت الرنين (اضغط للتغيير)',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.6),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            TimeFormatter.formatClockOnly(
                              _selectedTime.hour,
                              _selectedTime.minute,
                            ),
                            style: const TextStyle(
                              fontSize: 54,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            TimeFormatter.periodLabel(_selectedTime.hour),
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.accentAmber,
                            ),
                          ),
                        ],
                      ),
                      if (conflictMsg != null) ...[
                        const SizedBox(height: 10),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: ConflictBadge(label: conflictMsg),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // نوع المنبه: يومي مستقل أو ضمن يوم محدد
            Text(
              'نوع المنبه',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            SegmentedButton<AlarmEditorMode>(
              segments: const [
                ButtonSegment(
                  value: AlarmEditorMode.daily,
                  icon: Icon(Icons.repeat_rounded),
                  label: Text('يومي مستقل'),
                ),
                ButtonSegment(
                  value: AlarmEditorMode.weekday,
                  icon: Icon(Icons.calendar_today_rounded),
                  label: Text('ضمن يوم محدد'),
                ),
              ],
              selected: {_mode},
              onSelectionChanged: (selection) {
                setState(() => _mode = selection.first);
              },
            ),
            if (_mode == AlarmEditorMode.weekday) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: Weekday.orderedSatToFri.map((day) {
                  return ChoiceChip(
                    label: Text(day.nameAr),
                    selected: _selectedWeekday == day,
                    onSelected: (_) => setState(() => _selectedWeekday = day),
                  );
                }).toList(),
              ),
            ],
            const SizedBox(height: 16),

            // العنوان والملاحظة
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'عنوان المنبه',
                hintText: 'مثال: أذكار الصباح، موعد الدواء، الدوام...',
                prefixIcon: Icon(Icons.label_outline_rounded),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(16)),
                ),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'الرجاء إدخال عنوان للمنبه';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: 'ملاحظة اختيارية',
                prefixIcon: Icon(Icons.notes_rounded),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(16)),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // النغمة ومستوى الصوت
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: _selectedToneId,
                      decoration: const InputDecoration(
                        labelText: 'نغمة التنبيه',
                        prefixIcon: Icon(Icons.music_note_rounded),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(14)),
                        ),
                      ),
                      items: AlarmTones.all.map((t) {
                        return DropdownMenuItem(
                          value: t.id,
                          child: Text(t.nameAr),
                        );
                      }).toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _selectedToneId = v);
                      },
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        const Icon(Icons.volume_up_rounded, size: 20),
                        const SizedBox(width: 8),
                        Text('مستوى الصوت: ${(_volume * 100).round()}%'),
                      ],
                    ),
                    Slider(
                      value: _volume,
                      min: 0.2,
                      max: 1.0,
                      divisions: 8,
                      onChanged: (v) => setState(() => _volume = v),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.trending_up_rounded, size: 20),
                        const SizedBox(width: 8),
                        Text('تدرّج الصوت: $_fadeInSeconds ثوانٍ'),
                      ],
                    ),
                    Slider(
                      value: _fadeInSeconds.toDouble(),
                      min: 0,
                      max: 15,
                      divisions: 15,
                      onChanged: (v) => setState(() => _fadeInSeconds = v.round()),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // الاهتزاز، الغفوة، الإيقاف التلقائي
            Card(
              child: Column(
                children: [
                  SwitchListTile.adaptive(
                    title: const Text('الاهتزاز'),
                    secondary: const Icon(Icons.vibration_rounded),
                    value: _vibrate,
                    onChanged: (v) => setState(() => _vibrate = v),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.snooze_rounded),
                    title: const Text('مدة الغفوة'),
                    trailing: DropdownButton<int>(
                      value: _snoozeMinutes,
                      underline: const SizedBox.shrink(),
                      items: const [3, 5, 10, 15, 20].map((m) {
                        return DropdownMenuItem(
                          value: m,
                          child: Text('$m دقائق'),
                        );
                      }).toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _snoozeMinutes = v);
                      },
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.timer_off_outlined),
                    title: const Text('مدة الرنين التلقائي'),
                    trailing: DropdownButton<int>(
                      value: _autoDismissMinutes,
                      underline: const SizedBox.shrink(),
                      items: const [1, 3, 5, 10, 15].map((m) {
                        return DropdownMenuItem(
                          value: m,
                          child: Text('$m دقائق'),
                        );
                      }).toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _autoDismissMinutes = v);
                      },
                    ),
                  ),
                  const Divider(height: 1),
                  SwitchListTile.adaptive(
                    title: const Text('تفعيل المنبه مباشرة بعد الحفظ'),
                    value: _isEnabled,
                    onChanged: (v) => setState(() => _isEnabled = v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            FilledButton.icon(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              icon: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check_rounded),
              label: Text(
                _isEditing ? 'حفظ التعديلات' : 'حفظ وجدولة المنبه',
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
