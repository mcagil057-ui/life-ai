import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import 'daily_task.dart';
import 'daily_tasks_provider.dart';

enum _TaskRange { today, week }

class DailyPage extends ConsumerStatefulWidget {
  const DailyPage({super.key});

  @override
  ConsumerState<DailyPage> createState() => _DailyPageState();
}

class _DailyPageState extends ConsumerState<DailyPage> {
  _TaskRange _range = _TaskRange.today;

  Future<void> _editTask({DailyTask? task}) async {
    final edited = await showModalBottomSheet<DailyTask>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: AppColors.card,
      builder: (context) => _TaskEditor(task: task),
    );
    if (edited == null || !mounted) return;
    await _runAction(
        () => ref.read(dailyTasksProvider.notifier).upsert(edited));
  }

  Future<void> _runAction(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Görev kaydedilemedi. Tekrar deneyebilirsin.'),
        ),
      );
    }
  }

  Future<void> _confirmDelete(DailyTask task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Görev silinsin mi?'),
        content: Text('“${task.title}” görevini kaldırmak istiyor musun?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await _runAction(
          () => ref.read(dailyTasksProvider.notifier).delete(task.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final tasksValue = ref.watch(dailyTasksProvider);
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 720;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 980),
            child: ListView(
              padding:
                  EdgeInsets.fromLTRB(wide ? 32 : 18, 24, wide ? 32 : 18, 32),
              children: [
                _PageHeader(wide: wide, onAdd: () => _editTask()),
                const SizedBox(height: 24),
                tasksValue.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 72),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (error, stackTrace) => _ErrorCard(
                    onRetry: () => ref.invalidate(dailyTasksProvider),
                  ),
                  data: (tasks) => _TasksContent(
                    tasks: tasks,
                    range: _range,
                    onRangeChanged: (value) => setState(() => _range = value),
                    onAdd: () => _editTask(),
                    onEdit: (task) => _editTask(task: task),
                    onDelete: _confirmDelete,
                    onCompleted: (task, value) => _runAction(() => ref
                        .read(dailyTasksProvider.notifier)
                        .setCompleted(task.id, value)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PageHeader extends StatelessWidget {
  const _PageHeader({required this.wide, required this.onAdd});

  final bool wide;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'GÜNLÜK ASİSTAN',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.muted,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                      ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Gününü planla',
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Görevlerini ekle, önceliklendir ve tamamladıkça işaretle.',
                  style: TextStyle(color: AppColors.muted, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          FilledButton.icon(
            key: const ValueKey('daily-add-task'),
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded),
            label: Text(wide ? 'Görev ekle' : 'Ekle'),
          ),
        ],
      );
}

class _TasksContent extends StatelessWidget {
  const _TasksContent({
    required this.tasks,
    required this.range,
    required this.onRangeChanged,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
    required this.onCompleted,
  });

  final List<DailyTask> tasks;
  final _TaskRange range;
  final ValueChanged<_TaskRange> onRangeChanged;
  final VoidCallback onAdd;
  final ValueChanged<DailyTask> onEdit;
  final ValueChanged<DailyTask> onDelete;
  final void Function(DailyTask, bool) onCompleted;

  @override
  Widget build(BuildContext context) {
    final today = DateUtils.dateOnly(DateTime.now());
    final weekStart = today.subtract(Duration(days: today.weekday - 1));
    final weekEnd = weekStart.add(const Duration(days: 7));
    final visibleTasks = tasks.where((task) {
      final date = DateUtils.dateOnly(task.dueDate);
      if (range == _TaskRange.today) return date == today;
      return !date.isBefore(weekStart) && date.isBefore(weekEnd);
    }).toList()
      ..sort((a, b) {
        if (a.isCompleted != b.isCompleted) return a.isCompleted ? 1 : -1;
        final dateOrder = a.dueDate.compareTo(b.dueDate);
        if (dateOrder != 0) return dateOrder;
        return b.priority.index.compareTo(a.priority.index);
      });
    final completed = visibleTasks.where((task) => task.isCompleted).length;
    final progress =
        visibleTasks.isEmpty ? 0.0 : completed / visibleTasks.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ProgressCard(
          total: visibleTasks.length,
          completed: completed,
          progress: progress,
          range: range,
        ),
        const SizedBox(height: 18),
        SegmentedButton<_TaskRange>(
          segments: const [
            ButtonSegment(
              value: _TaskRange.today,
              label: Text('Bugün'),
              icon: Icon(Icons.today_rounded),
            ),
            ButtonSegment(
              value: _TaskRange.week,
              label: Text('Bu hafta'),
              icon: Icon(Icons.date_range_rounded),
            ),
          ],
          selected: {range},
          onSelectionChanged: (selection) => onRangeChanged(selection.first),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: Text(
                range == _TaskRange.today
                    ? 'Bugünkü görevler'
                    : 'Bu haftaki görevler',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            Text(
              '${visibleTasks.length} görev',
              style: const TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (visibleTasks.isEmpty)
          _EmptyTasks(onAdd: onAdd)
        else
          for (final task in visibleTasks) ...[
            _TaskCard(
              task: task,
              showDate: range == _TaskRange.week,
              onTap: () => onEdit(task),
              onCompleted: (value) => onCompleted(task, value),
              onDelete: () => onDelete(task),
            ),
            const SizedBox(height: 9),
          ],
        const SizedBox(height: 18),
        const _StorageHint(),
      ],
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.total,
    required this.completed,
    required this.progress,
    required this.range,
  });

  final int total;
  final int completed;
  final double progress;
  final _TaskRange range;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(Icons.bolt_rounded, color: AppColors.accent),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      range == _TaskRange.today
                          ? 'Bugünkü ilerleme'
                          : 'Haftalık ilerleme',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 7,
                        backgroundColor: AppColors.border,
                        color: AppColors.mint,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Text(
                '$completed/$total',
                style: const TextStyle(
                  color: AppColors.mint,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      );
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.task,
    required this.showDate,
    required this.onTap,
    required this.onCompleted,
    required this.onDelete,
  });

  final DailyTask task;
  final bool showDate;
  final VoidCallback onTap;
  final ValueChanged<bool> onCompleted;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final priorityColor = switch (task.priority) {
      TaskPriority.low => AppColors.muted,
      TaskPriority.normal => AppColors.accent,
      TaskPriority.high => const Color(0xFFFF9A76),
    };
    final priorityLabel = switch (task.priority) {
      TaskPriority.low => 'Düşük',
      TaskPriority.normal => 'Normal',
      TaskPriority.high => 'Yüksek',
    };
    final dateLabel = showDate
        ? MaterialLocalizations.of(context).formatShortDate(task.dueDate)
        : null;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Checkbox(
                value: task.isCompleted,
                onChanged: (value) => onCompleted(value ?? false),
                activeColor: AppColors.mint,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5)),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color:
                            task.isCompleted ? AppColors.muted : AppColors.text,
                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Wrap(
                      spacing: 7,
                      runSpacing: 5,
                      children: [
                        if (dateLabel != null)
                          _MetaPill(
                            icon: Icons.calendar_today_rounded,
                            label: dateLabel,
                            color: AppColors.muted,
                          ),
                        _MetaPill(
                          icon: Icons.flag_rounded,
                          label: priorityLabel,
                          color: priorityColor,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Görevi sil',
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline_rounded, size: 20),
                color: AppColors.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill(
      {required this.icon, required this.label, required this.color});

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 11, color: color),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(color: color, fontSize: 10)),
          ],
        ),
      );
}

class _EmptyTasks extends StatelessWidget {
  const _EmptyTasks({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
          child: Column(
            children: [
              const Icon(Icons.check_circle_outline_rounded,
                  size: 38, color: AppColors.mint),
              const SizedBox(height: 12),
              const Text('Henüz görev yok',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 5),
              const Text(
                'Bir görev ekleyerek planına başlayabilirsin.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.muted, fontSize: 12),
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add_rounded),
                label: const Text('İlk görevi ekle'),
              ),
            ],
          ),
        ),
      );
}

class _StorageHint extends StatelessWidget {
  const _StorageHint();

  @override
  Widget build(BuildContext context) => const Row(
        children: [
          Icon(Icons.lock_outline_rounded, size: 15, color: AppColors.muted),
          SizedBox(width: 7),
          Expanded(
            child: Text(
              'Görevler bu cihazda saklanır.',
              style: TextStyle(color: AppColors.muted, fontSize: 11),
            ),
          ),
        ],
      );
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Text('Görevler yüklenemedi.'),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Tekrar dene'),
              ),
            ],
          ),
        ),
      );
}

class _TaskEditor extends StatefulWidget {
  const _TaskEditor({this.task});
  final DailyTask? task;

  @override
  State<_TaskEditor> createState() => _TaskEditorState();
}

class _TaskEditorState extends State<_TaskEditor> {
  late final TextEditingController _titleController;
  late DateTime _dueDate;
  late TaskPriority _priority;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task?.title ?? '');
    _titleController.addListener(_onTitleChanged);
    _dueDate = widget.task?.dueDate ?? DateUtils.dateOnly(DateTime.now());
    _priority = widget.task?.priority ?? TaskPriority.normal;
  }

  void _onTitleChanged() => setState(() {});

  @override
  void dispose() {
    _titleController.removeListener(_onTitleChanged);
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _chooseDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateUtils.dateOnly(
          DateTime.now().subtract(const Duration(days: 365))),
      lastDate:
          DateUtils.dateOnly(DateTime.now().add(const Duration(days: 3650))),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  void _save() {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;
    final task = DailyTask(
      id: widget.task?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      dueDate: _dueDate,
      priority: _priority,
      isCompleted: widget.task?.isCompleted ?? false,
    );
    Navigator.pop(context, task);
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 600;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
              20, 8, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.task == null ? 'Yeni görev' : 'Görevi düzenle',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                TextField(
                  key: const ValueKey('daily-task-title'),
                  controller: _titleController,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  maxLength: 80,
                  onSubmitted: (_) => _save(),
                  decoration: const InputDecoration(
                    labelText: 'Görev adı',
                    hintText: 'Örn. Matematik ödevini bitir',
                    prefixIcon: Icon(Icons.edit_note_rounded),
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _chooseDate,
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: Text(MaterialLocalizations.of(context)
                      .formatMediumDate(_dueDate)),
                ),
                const SizedBox(height: 16),
                const Text('Öncelik',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final item in TaskPriority.values)
                      ChoiceChip(
                        label: Text(_priorityLabel(item)),
                        selected: _priority == item,
                        onSelected: (_) => setState(() => _priority = item),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    key: const ValueKey('daily-save-task'),
                    onPressed:
                        _titleController.text.trim().isEmpty ? null : _save,
                    icon: const Icon(Icons.check_rounded),
                    label: Text(wide ? 'Görevi kaydet' : 'Kaydet'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _priorityLabel(TaskPriority priority) => switch (priority) {
      TaskPriority.low => 'Düşük',
      TaskPriority.normal => 'Normal',
      TaskPriority.high => 'Yüksek',
    };
