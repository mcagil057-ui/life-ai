import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../memory/memory_provider.dart';
import 'app_settings.dart';
import 'settings_provider.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  Future<void> _editName(
      BuildContext context, WidgetRef ref, String current) async {
    final value = await showDialog<String>(
      context: context,
      builder: (_) => _ProfileNameDialog(initialName: current),
    );
    if (value == null) return;
    final settings =
        ref.read(appSettingsProvider).asData?.value ?? const AppSettings();
    await ref
        .read(appSettingsProvider.notifier)
        .saveSettings(settings.copyWith(profileName: value));
  }

  Future<void> _clearMemory(
      BuildContext context, WidgetRef ref, int count) async {
    if (count == 0) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hafıza kayıtları silinsin mi?'),
        content: Text('$count kayıt bu cihazdan kalıcı olarak silinecek.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Vazgeç')),
          FilledButton.tonal(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Kayıtları sil')),
        ],
      ),
    );
    if (confirmed == true)
      await ref.read(memoryEntriesProvider.notifier).clearAll();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings =
        ref.watch(appSettingsProvider).asData?.value ?? const AppSettings();
    final memoryCount =
        ref.watch(memoryEntriesProvider).asData?.value.length ?? 0;
    return LayoutBuilder(builder: (context, constraints) {
      final wide = constraints.maxWidth >= 720;
      return Center(
          child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 880),
              child: ListView(
                  padding: EdgeInsets.fromLTRB(
                      wide ? 32 : 18, 24, wide ? 32 : 18, 32),
                  children: [
                    const Text('AYARLAR',
                        style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.5)),
                    const SizedBox(height: 5),
                    const Text('LIFE AI’ı kişiselleştir',
                        style: TextStyle(
                            fontSize: 25, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 5),
                    const Text('Tercihlerin bu cihazda saklanır.',
                        style: TextStyle(color: AppColors.muted, fontSize: 13)),
                    const SizedBox(height: 22),
                    _SectionLabel(title: 'Profil'),
                    Card(
                        child: ListTile(
                      leading: const CircleAvatar(
                          backgroundColor: Color(0x267665F5),
                          child: Icon(Icons.person_outline_rounded,
                              color: AppColors.accent)),
                      title: Text(
                          settings.profileName.isEmpty
                              ? 'Adını ekle'
                              : settings.profileName,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: const Text('Yalnızca bu cihazda saklanır',
                          style:
                              TextStyle(color: AppColors.muted, fontSize: 12)),
                      trailing: const Icon(Icons.edit_outlined,
                          color: AppColors.muted, size: 19),
                      onTap: () =>
                          _editName(context, ref, settings.profileName),
                    )),
                    const SizedBox(height: 17),
                    _SectionLabel(title: 'Görünüm'),
                    const Card(
                        child: ListTile(
                      leading: Icon(Icons.dark_mode_outlined,
                          color: AppColors.accent),
                      title: Text('Koyu tema',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text('LIFE AI için şu an kullanılabilen tema',
                          style:
                              TextStyle(color: AppColors.muted, fontSize: 12)),
                      trailing: Icon(Icons.check_circle_rounded,
                          color: AppColors.mint),
                    )),
                    const SizedBox(height: 17),
                    _SectionLabel(title: 'AI tercihleri'),
                    Card(
                        child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Yanıt uzunluğu',
                                      style: TextStyle(
                                          fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 4),
                                  const Text(
                                      'Bu tercih demo sohbet yanıtlarına uygulanır.',
                                      style: TextStyle(
                                          color: AppColors.muted,
                                          fontSize: 11)),
                                  const SizedBox(height: 13),
                                  SegmentedButton<AiResponseStyle>(
                                    segments: const [
                                      ButtonSegment(
                                          value: AiResponseStyle.concise,
                                          label: Text('Kısa')),
                                      ButtonSegment(
                                          value: AiResponseStyle.balanced,
                                          label: Text('Dengeli')),
                                      ButtonSegment(
                                          value: AiResponseStyle.detailed,
                                          label: Text('Ayrıntılı')),
                                    ],
                                    selected: {settings.aiResponseStyle},
                                    onSelectionChanged: (selection) => ref
                                        .read(appSettingsProvider.notifier)
                                        .saveSettings(settings.copyWith(
                                            aiResponseStyle: selection.first)),
                                  ),
                                ]))),
                    const SizedBox(height: 17),
                    _SectionLabel(title: 'Bildirimler'),
                    const Card(
                        child: ListTile(
                      leading: Icon(Icons.notifications_none_rounded,
                          color: AppColors.muted),
                      title: Text('Cihaz bildirimleri bağlı değil',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(
                          'Görev ve sınav hatırlatmaları şu an uygulama içinde görünür; telefon bildirimi gönderilmez.',
                          style:
                              TextStyle(color: AppColors.muted, fontSize: 12)),
                      isThreeLine: true,
                    )),
                    const SizedBox(height: 17),
                    _SectionLabel(title: 'Gizlilik ve hafıza'),
                    Card(
                        child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Icon(Icons.shield_outlined,
                                            color: AppColors.mint, size: 20),
                                        SizedBox(width: 10),
                                        Expanded(
                                            child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                              Text('Yerel veri',
                                                  style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.w700)),
                                              SizedBox(height: 4),
                                              Text(
                                                  'Görevler, eğitim kayıtları, hafıza notları ve bu ayarlar bu tarayıcıda saklanır. Hesaplar arasında eşitlenmez.',
                                                  style: TextStyle(
                                                      color: AppColors.muted,
                                                      fontSize: 12,
                                                      height: 1.4))
                                            ]))
                                      ]),
                                  const SizedBox(height: 13),
                                  const Divider(
                                      height: 1, color: AppColors.border),
                                  const SizedBox(height: 9),
                                  ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: const Icon(
                                        Icons.delete_outline_rounded,
                                        color: Color(0xFFFF9A76)),
                                    title: const Text('Hafıza kayıtlarını sil'),
                                    subtitle: Text('$memoryCount kayıt',
                                        style: const TextStyle(
                                            color: AppColors.muted,
                                            fontSize: 12)),
                                    trailing: OutlinedButton(
                                        onPressed: memoryCount == 0
                                            ? null
                                            : () => _clearMemory(
                                                context, ref, memoryCount),
                                        child: const Text('Temizle')),
                                  ),
                                ]))),
                    const SizedBox(height: 10),
                    const Center(
                        child: Text('LIFE AI · Demo modu',
                            style: TextStyle(
                                color: AppColors.muted, fontSize: 11))),
                  ])));
    });
  }
}

class _ProfileNameDialog extends StatefulWidget {
  const _ProfileNameDialog({required this.initialName});
  final String initialName;

  @override
  State<_ProfileNameDialog> createState() => _ProfileNameDialogState();
}

class _ProfileNameDialogState extends State<_ProfileNameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Profil adı'),
        content: TextField(
          controller: _controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          maxLength: 40,
          decoration: const InputDecoration(
            labelText: 'Adın',
            hintText: 'Örn. Deniz',
          ),
          onSubmitted: (_) => Navigator.pop(context, _controller.text.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, _controller.text.trim()),
            child: const Text('Kaydet'),
          ),
        ],
      );
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.title});
  final String title;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(title,
          style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.muted)));
}
