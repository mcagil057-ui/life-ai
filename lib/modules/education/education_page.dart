import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import 'education_entry.dart';
import 'education_provider.dart';

class EducationPage extends ConsumerStatefulWidget {
  const EducationPage({super.key});

  @override
  ConsumerState<EducationPage> createState() => _EducationPageState();
}

class _EducationPageState extends ConsumerState<EducationPage> {
  EducationKind _kind = EducationKind.lesson;

  Future<void> _edit({EducationEntry? entry}) async {
    final result = await showModalBottomSheet<EducationEntry>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: AppColors.card,
      builder: (_) => _EducationEditor(entry: entry, kind: _kind),
    );
    if (result == null || !mounted) return;
    try {
      await ref.read(educationEntriesProvider.notifier).upsert(result);
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Kayıt saklanamadı. Tekrar deneyebilirsin.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final entries = ref.watch(educationEntriesProvider);
    return LayoutBuilder(builder: (context, constraints) {
      final wide = constraints.maxWidth >= 720;
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 980),
          child: ListView(
            padding:
                EdgeInsets.fromLTRB(wide ? 32 : 18, 24, wide ? 32 : 18, 32),
            children: [
              Row(children: [
                const Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text('EĞİTİM ASİSTANI',
                          style: TextStyle(
                              color: AppColors.muted,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.5)),
                      SizedBox(height: 5),
                      Text('Derslerini düzenle',
                          style: TextStyle(
                              fontSize: 25, fontWeight: FontWeight.w700)),
                      SizedBox(height: 5),
                      Text('Programın, sınavların ve notların tek yerde.',
                          style:
                              TextStyle(color: AppColors.muted, fontSize: 13)),
                    ])),
                const SizedBox(width: 8),
                FilledButton.icon(
                    key: const ValueKey('education-add'),
                    onPressed: () => _edit(),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(wide ? 'Kayıt ekle' : 'Ekle')),
              ]),
              const SizedBox(height: 22),
              _Overview(entries: entries.asData?.value ?? const []),
              const SizedBox(height: 18),
              SegmentedButton<EducationKind>(
                segments: const [
                  ButtonSegment(
                      value: EducationKind.lesson,
                      label: Text('Program'),
                      icon: Icon(Icons.calendar_view_week_rounded)),
                  ButtonSegment(
                      value: EducationKind.exam,
                      label: Text('Sınav'),
                      icon: Icon(Icons.quiz_outlined)),
                  ButtonSegment(
                      value: EducationKind.homework,
                      label: Text('Ödev'),
                      icon: Icon(Icons.assignment_outlined)),
                  ButtonSegment(
                      value: EducationKind.note,
                      label: Text('Notlar'),
                      icon: Icon(Icons.notes_rounded)),
                ],
                selected: {_kind},
                onSelectionChanged: (value) =>
                    setState(() => _kind = value.first),
                showSelectedIcon: false,
              ),
              const SizedBox(height: 16),
              entries.when(
                loading: () => const Padding(
                    padding: EdgeInsets.all(48),
                    child: Center(child: CircularProgressIndicator())),
                error: (_, __) => Card(
                    child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(children: [
                          const Text('Eğitim kayıtları yüklenemedi.'),
                          TextButton(
                              onPressed: () =>
                                  ref.invalidate(educationEntriesProvider),
                              child: const Text('Tekrar dene'))
                        ]))),
                data: (all) {
                  final visible = all
                      .where((item) => item.kind == _kind)
                      .toList()
                    ..sort((a, b) => a.date.compareTo(b.date));
                  if (visible.isEmpty)
                    return _EmptyEducation(kind: _kind, onAdd: () => _edit());
                  return Column(children: [
                    for (final entry in visible) ...[
                      _EntryCard(
                        entry: entry,
                        onEdit: () => _edit(entry: entry),
                        onDelete: () => ref
                            .read(educationEntriesProvider.notifier)
                            .delete(entry.id),
                        onComplete: (value) => ref
                            .read(educationEntriesProvider.notifier)
                            .setCompleted(entry.id, value),
                      ),
                      const SizedBox(height: 9),
                    ],
                    const SizedBox(height: 10),
                    const Row(children: [
                      Icon(Icons.lock_outline_rounded,
                          size: 15, color: AppColors.muted),
                      SizedBox(width: 7),
                      Text('Eğitim kayıtları bu cihazda saklanır.',
                          style:
                              TextStyle(color: AppColors.muted, fontSize: 11))
                    ]),
                  ]);
                },
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _Overview extends StatelessWidget {
  const _Overview({required this.entries});
  final List<EducationEntry> entries;
  @override
  Widget build(BuildContext context) {
    final now = DateUtils.dateOnly(DateTime.now());
    final nextExam = entries
        .where((item) =>
            item.kind == EducationKind.exam &&
            !DateUtils.dateOnly(item.date).isBefore(now))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    final unfinished = entries
        .where(
            (item) => item.kind == EducationKind.homework && !item.isCompleted)
        .length;
    return Card(
        child: Padding(
            padding: const EdgeInsets.all(17),
            child: Wrap(spacing: 22, runSpacing: 12, children: [
              _Metric(
                  icon: Icons.event_available_rounded,
                  color: AppColors.accent,
                  value:
                      '${entries.where((item) => item.kind == EducationKind.lesson).length}',
                  label: 'Ders kaydı'),
              _Metric(
                  icon: Icons.assignment_late_outlined,
                  color: AppColors.mint,
                  value: '$unfinished',
                  label: 'Açık ödev'),
              _Metric(
                  icon: Icons.flag_outlined,
                  color: const Color(0xFFFFB36B),
                  value: nextExam.isEmpty
                      ? '—'
                      : MaterialLocalizations.of(context)
                          .formatShortDate(nextExam.first.date),
                  label: 'Sıradaki sınav'),
            ])));
  }
}

class _Metric extends StatelessWidget {
  const _Metric(
      {required this.icon,
      required this.color,
      required this.value,
      required this.label});
  final IconData icon;
  final Color color;
  final String value;
  final String label;
  @override
  Widget build(BuildContext context) => SizedBox(
      width: 160,
      child: Row(children: [
        Icon(icon, color: color),
        const SizedBox(width: 10),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.muted, fontSize: 11))
          ]),
        ),
      ]));
}

class _EntryCard extends StatelessWidget {
  const _EntryCard(
      {required this.entry,
      required this.onEdit,
      required this.onDelete,
      required this.onComplete});
  final EducationEntry entry;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<bool> onComplete;
  @override
  Widget build(BuildContext context) {
    final color = switch (entry.kind) {
      EducationKind.lesson => AppColors.accent,
      EducationKind.exam => const Color(0xFFFFB36B),
      EducationKind.homework => AppColors.mint,
      EducationKind.note => const Color(0xFF9AA4B5)
    };
    return Card(
        child: ListTile(
      onTap: onEdit,
      leading: entry.kind == EducationKind.homework
          ? Checkbox(
              value: entry.isCompleted,
              onChanged: (value) => onComplete(value ?? false),
              activeColor: AppColors.mint)
          : CircleAvatar(
              backgroundColor: color.withValues(alpha: .14),
              child: Icon(_iconFor(entry.kind), color: color, size: 19)),
      title: Text(entry.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
              fontWeight: FontWeight.w600,
              decoration:
                  entry.isCompleted ? TextDecoration.lineThrough : null)),
      subtitle: Text(
          '${entry.subject}  ·  ${MaterialLocalizations.of(context).formatMediumDate(entry.date)}',
          style: const TextStyle(color: AppColors.muted, fontSize: 12)),
      trailing: PopupMenuButton<String>(
          tooltip: 'Kayıt seçenekleri',
          onSelected: (value) {
            if (value == 'edit') onEdit();
            if (value == 'delete') onDelete();
          },
          itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Düzenle')),
                PopupMenuItem(value: 'delete', child: Text('Sil'))
              ]),
    ));
  }
}

class _EmptyEducation extends StatelessWidget {
  const _EmptyEducation({required this.kind, required this.onAdd});
  final EducationKind kind;
  final VoidCallback onAdd;
  @override
  Widget build(BuildContext context) => Card(
      child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
          child: Column(children: [
            Icon(_iconFor(kind), size: 37, color: AppColors.accent),
            const SizedBox(height: 12),
            Text('${_kindName(kind)} henüz yok',
                style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 5),
            const Text('Bir kayıt ekleyerek başlayabilirsin.',
                style: TextStyle(color: AppColors.muted, fontSize: 12)),
            const SizedBox(height: 13),
            OutlinedButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Kayıt ekle'))
          ])));
}

class _EducationEditor extends StatefulWidget {
  const _EducationEditor({this.entry, required this.kind});
  final EducationEntry? entry;
  final EducationKind kind;
  @override
  State<_EducationEditor> createState() => _EducationEditorState();
}

class _EducationEditorState extends State<_EducationEditor> {
  late final TextEditingController _subject;
  late final TextEditingController _title;
  late DateTime _date;
  @override
  void initState() {
    super.initState();
    _subject = TextEditingController(text: widget.entry?.subject ?? '');
    _title = TextEditingController(text: widget.entry?.title ?? '');
    _subject.addListener(_onChanged);
    _title.addListener(_onChanged);
    _date = widget.entry?.date ?? DateTime.now();
  }

  void _onChanged() => setState(() {});

  @override
  void dispose() {
    _subject.removeListener(_onChanged);
    _title.removeListener(_onChanged);
    _subject.dispose();
    _title.dispose();
    super.dispose();
  }

  Future<void> _chooseDate() async {
    final value = await showDatePicker(
        context: context,
        initialDate: _date,
        firstDate: DateTime.now().subtract(const Duration(days: 365)),
        lastDate: DateTime.now().add(const Duration(days: 3650)));
    if (value != null) setState(() => _date = value);
  }

  void _save() {
    final subject = _subject.text.trim();
    final title = _title.text.trim();
    if (subject.isEmpty || title.isEmpty) return;
    Navigator.pop(
        context,
        EducationEntry(
            id: widget.entry?.id ??
                DateTime.now().microsecondsSinceEpoch.toString(),
            kind: widget.entry?.kind ?? widget.kind,
            subject: subject,
            title: title,
            date: _date,
            isCompleted: widget.entry?.isCompleted ?? false));
  }

  @override
  Widget build(BuildContext context) => Center(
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
                        widget.entry == null
                            ? '${_kindName(widget.kind)} ekle'
                            : 'Kaydı düzenle',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 16),
                    TextField(
                        controller: _subject,
                        autofocus: true,
                        textCapitalization: TextCapitalization.words,
                        maxLength: 50,
                        decoration: const InputDecoration(
                            labelText: 'Ders',
                            hintText: 'Örn. Matematik',
                            prefixIcon: Icon(Icons.school_outlined))),
                    const SizedBox(height: 8),
                    TextField(
                        controller: _title,
                        textCapitalization: TextCapitalization.sentences,
                        maxLength: 140,
                        maxLines: widget.kind == EducationKind.note ? 4 : 2,
                        decoration: InputDecoration(
                            labelText:
                                _titleHint(widget.entry?.kind ?? widget.kind),
                            hintText: widget.kind == EducationKind.note
                                ? 'Hatırlamak istediğin konular…'
                                : null,
                            prefixIcon: const Icon(Icons.edit_note_rounded))),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                        onPressed: _chooseDate,
                        icon: const Icon(Icons.calendar_month_outlined),
                        label: Text(MaterialLocalizations.of(context)
                            .formatMediumDate(_date))),
                    const SizedBox(height: 18),
                    SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                            key: const ValueKey('education-save'),
                            onPressed: _subject.text.trim().isEmpty ||
                                    _title.text.trim().isEmpty
                                ? null
                                : _save,
                            icon: const Icon(Icons.check_rounded),
                            label: const Text('Kaydet'))),
                  ])))));
}

String _kindName(EducationKind kind) => switch (kind) {
      EducationKind.lesson => 'Ders',
      EducationKind.exam => 'Sınav',
      EducationKind.homework => 'Ödev',
      EducationKind.note => 'Not'
    };
String _titleHint(EducationKind kind) => switch (kind) {
      EducationKind.lesson => 'Ders başlığı',
      EducationKind.exam => 'Sınav konusu',
      EducationKind.homework => 'Ödev açıklaması',
      EducationKind.note => 'Not içeriği'
    };
IconData _iconFor(EducationKind kind) => switch (kind) {
      EducationKind.lesson => Icons.menu_book_rounded,
      EducationKind.exam => Icons.quiz_outlined,
      EducationKind.homework => Icons.assignment_outlined,
      EducationKind.note => Icons.notes_rounded
    };
