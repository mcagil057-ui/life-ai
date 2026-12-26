import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import 'memory_entry.dart';
import 'memory_provider.dart';

class MemoryPage extends ConsumerStatefulWidget {
  const MemoryPage({super.key});

  @override
  ConsumerState<MemoryPage> createState() => _MemoryPageState();
}

class _MemoryPageState extends ConsumerState<MemoryPage> {
  final _search = TextEditingController();
  MemoryCategory? _category;

  @override
  void initState() {
    super.initState();
    _search.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _search.removeListener(_refresh);
    _search.dispose();
    super.dispose();
  }

  Future<void> _edit({MemoryEntry? entry}) async {
    final result = await showModalBottomSheet<MemoryEntry>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: AppColors.card,
      builder: (_) => _MemoryEditor(entry: entry),
    );
    if (result == null || !mounted) return;
    try {
      await ref.read(memoryEntriesProvider.notifier).upsert(result);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Bilgi kaydedilemedi. Tekrar deneyebilirsin.')),
        );
      }
    }
  }

  Future<void> _delete(MemoryEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kaydı sil?'),
        content: Text('“${entry.title}” kaydını kaldırmak istiyor musun?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Vazgeç')),
          FilledButton.tonal(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Sil')),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await ref.read(memoryEntriesProvider.notifier).delete(entry.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(memoryEntriesProvider);
    return LayoutBuilder(builder: (context, constraints) {
      final wide = constraints.maxWidth >= 720;
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 980),
          child: ListView(
            padding:
                EdgeInsets.fromLTRB(wide ? 32 : 18, 24, wide ? 32 : 18, 32),
            children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text('DİJİTAL HAFIZA',
                          style: TextStyle(
                              color: AppColors.muted,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.5)),
                      SizedBox(height: 5),
                      Text('Aklında kalsın',
                          style: TextStyle(
                              fontSize: 25, fontWeight: FontWeight.w700)),
                      SizedBox(height: 5),
                      Text(
                          'Notlarını, projelerini ve fikirlerini bir arada tut.',
                          style:
                              TextStyle(color: AppColors.muted, fontSize: 13)),
                    ])),
                const SizedBox(width: 8),
                FilledButton.icon(
                    key: const ValueKey('memory-add'),
                    onPressed: () => _edit(),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(wide ? 'Kaydet' : 'Ekle')),
              ]),
              const SizedBox(height: 18),
              TextField(
                key: const ValueKey('memory-search'),
                controller: _search,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Hafızanda ara…',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _search.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Aramayı temizle',
                          onPressed: _search.clear,
                          icon: const Icon(Icons.close_rounded)),
                ),
              ),
              const SizedBox(height: 13),
              SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(children: [
                    _CategoryFilter(
                        label: 'Tümü',
                        selected: _category == null,
                        onTap: () => setState(() => _category = null)),
                    for (final category in MemoryCategory.values) ...[
                      const SizedBox(width: 7),
                      _CategoryFilter(
                          label: _categoryLabel(category),
                          selected: _category == category,
                          onTap: () => setState(() => _category = category)),
                    ],
                  ])),
              const SizedBox(height: 16),
              value.when(
                loading: () => const Padding(
                    padding: EdgeInsets.all(48),
                    child: Center(child: CircularProgressIndicator())),
                error: (_, __) => Card(
                    child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(children: [
                          const Text('Hafıza kayıtları yüklenemedi.'),
                          TextButton(
                              onPressed: () =>
                                  ref.invalidate(memoryEntriesProvider),
                              child: const Text('Tekrar dene'))
                        ]))),
                data: (entries) {
                  final query = _search.text.trim().toLowerCase();
                  final filtered = entries.where((entry) {
                    final matchesCategory =
                        _category == null || entry.category == _category;
                    final matchesSearch = query.isEmpty ||
                        '${entry.title} ${entry.content}'
                            .toLowerCase()
                            .contains(query);
                    return matchesCategory && matchesSearch;
                  }).toList()
                    ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
                  if (filtered.isEmpty)
                    return _EmptyMemory(
                        hasEntries: entries.isNotEmpty, onAdd: () => _edit());
                  return Column(children: [
                    Align(
                        alignment: Alignment.centerLeft,
                        child: Text('${filtered.length} kayıt bulundu',
                            style: const TextStyle(
                                color: AppColors.muted, fontSize: 12))),
                    const SizedBox(height: 9),
                    for (final entry in filtered) ...[
                      _MemoryCard(
                          entry: entry,
                          onTap: () => _edit(entry: entry),
                          onDelete: () => _delete(entry)),
                      const SizedBox(height: 9),
                    ],
                    const SizedBox(height: 8),
                    const Row(children: [
                      Icon(Icons.lock_outline_rounded,
                          size: 15, color: AppColors.muted),
                      SizedBox(width: 7),
                      Expanded(
                          child: Text('Hafıza kayıtları bu cihazda saklanır.',
                              style: TextStyle(
                                  color: AppColors.muted, fontSize: 11)))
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

class _CategoryFilter extends StatelessWidget {
  const _CategoryFilter(
      {required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => ChoiceChip(
      label: Text(label), selected: selected, onSelected: (_) => onTap());
}

class _MemoryCard extends StatelessWidget {
  const _MemoryCard(
      {required this.entry, required this.onTap, required this.onDelete});
  final MemoryEntry entry;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  @override
  Widget build(BuildContext context) {
    final color = _categoryColor(entry.category);
    return Card(
        child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: onTap,
            child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                              color: color.withValues(alpha: .13),
                              borderRadius: BorderRadius.circular(13)),
                          child: Icon(_categoryIcon(entry.category),
                              color: color, size: 19)),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(entry.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                            if (entry.content.trim().isNotEmpty) ...[
                              const SizedBox(height: 5),
                              Text(entry.content,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      color: AppColors.muted,
                                      fontSize: 12,
                                      height: 1.35))
                            ],
                            const SizedBox(height: 8),
                            Row(children: [
                              Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                      color: color.withValues(alpha: .1),
                                      borderRadius: BorderRadius.circular(16)),
                                  child: Text(_categoryLabel(entry.category),
                                      style: TextStyle(
                                          color: color,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600))),
                              const SizedBox(width: 8),
                              Text(
                                  MaterialLocalizations.of(context)
                                      .formatShortDate(entry.updatedAt),
                                  style: const TextStyle(
                                      color: AppColors.muted, fontSize: 10))
                            ]),
                          ])),
                      PopupMenuButton<String>(
                          tooltip: 'Kayıt seçenekleri',
                          onSelected: (value) {
                            if (value == 'edit') onTap();
                            if (value == 'delete') onDelete();
                          },
                          itemBuilder: (_) => const [
                                PopupMenuItem(
                                    value: 'edit', child: Text('Düzenle')),
                                PopupMenuItem(
                                    value: 'delete', child: Text('Sil'))
                              ]),
                    ]))));
  }
}

class _EmptyMemory extends StatelessWidget {
  const _EmptyMemory({required this.hasEntries, required this.onAdd});
  final bool hasEntries;
  final VoidCallback onAdd;
  @override
  Widget build(BuildContext context) => Card(
      child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
          child: Column(children: [
            const Icon(Icons.bookmark_add_outlined,
                size: 38, color: AppColors.accent),
            const SizedBox(height: 11),
            Text(hasEntries ? 'Eşleşen kayıt yok' : 'Hafızan henüz boş',
                style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 5),
            Text(
                hasEntries
                    ? 'Arama veya kategori filtresini değiştirebilirsin.'
                    : 'Bir bilgi, proje veya fikri kaydederek başlayabilirsin.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted, fontSize: 12)),
            if (!hasEntries) ...[
              const SizedBox(height: 13),
              OutlinedButton.icon(
                  onPressed: onAdd,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('İlk kaydı ekle'))
            ]
          ])));
}

class _MemoryEditor extends StatefulWidget {
  const _MemoryEditor({this.entry});
  final MemoryEntry? entry;
  @override
  State<_MemoryEditor> createState() => _MemoryEditorState();
}

class _MemoryEditorState extends State<_MemoryEditor> {
  late final TextEditingController _title;
  late final TextEditingController _content;
  late MemoryCategory _category;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.entry?.title ?? '');
    _content = TextEditingController(text: widget.entry?.content ?? '');
    _category = widget.entry?.category ?? MemoryCategory.note;
    _title.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _title.removeListener(_refresh);
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  void _save() {
    final title = _title.text.trim();
    if (title.isEmpty) return;
    Navigator.pop(
        context,
        MemoryEntry(
          id: widget.entry?.id ??
              DateTime.now().microsecondsSinceEpoch.toString(),
          title: title,
          content: _content.text.trim(),
          category: _category,
          updatedAt: DateTime.now(),
        ));
  }

  @override
  Widget build(BuildContext context) => Center(
      child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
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
                            ? 'Yeni hafıza kaydı'
                            : 'Kaydı düzenle',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 16),
                    TextField(
                        key: const ValueKey('memory-title'),
                        controller: _title,
                        autofocus: true,
                        textCapitalization: TextCapitalization.sentences,
                        maxLength: 90,
                        decoration: const InputDecoration(
                            labelText: 'Başlık',
                            hintText: 'Örn. Yaz projesi',
                            prefixIcon: Icon(Icons.title_rounded))),
                    const SizedBox(height: 8),
                    TextField(
                        key: const ValueKey('memory-content'),
                        controller: _content,
                        textCapitalization: TextCapitalization.sentences,
                        minLines: 3,
                        maxLines: 7,
                        maxLength: 1000,
                        decoration: const InputDecoration(
                            labelText: 'İçerik',
                            hintText: 'Hatırlamak istediğin bilgiyi yaz…',
                            alignLabelWithHint: true,
                            prefixIcon: Icon(Icons.notes_rounded))),
                    const SizedBox(height: 10),
                    const Text('Kategori',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Wrap(spacing: 7, runSpacing: 5, children: [
                      for (final category in MemoryCategory.values)
                        ChoiceChip(
                            label: Text(_categoryLabel(category)),
                            selected: _category == category,
                            onSelected: (_) =>
                                setState(() => _category = category))
                    ]),
                    const SizedBox(height: 18),
                    SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                            key: const ValueKey('memory-save'),
                            onPressed:
                                _title.text.trim().isEmpty ? null : _save,
                            icon: const Icon(Icons.check_rounded),
                            label: const Text('Kaydet'))),
                  ])))));
}

String _categoryLabel(MemoryCategory category) => switch (category) {
      MemoryCategory.note => 'Not',
      MemoryCategory.important => 'Önemli',
      MemoryCategory.project => 'Proje',
      MemoryCategory.idea => 'Fikir'
    };
Color _categoryColor(MemoryCategory category) => switch (category) {
      MemoryCategory.note => AppColors.accent,
      MemoryCategory.important => const Color(0xFFFFB36B),
      MemoryCategory.project => AppColors.mint,
      MemoryCategory.idea => const Color(0xFF63A5FF)
    };
IconData _categoryIcon(MemoryCategory category) => switch (category) {
      MemoryCategory.note => Icons.notes_rounded,
      MemoryCategory.important => Icons.push_pin_outlined,
      MemoryCategory.project => Icons.work_outline_rounded,
      MemoryCategory.idea => Icons.lightbulb_outline_rounded
    };
