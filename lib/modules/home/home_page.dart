import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../settings/settings_provider.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final _commandController = TextEditingController();
  final _tasks = <_Task>[
    _Task('Matematik ödevini tamamla', 'Eğitim · Bugün 16:00', false),
    _Task('Proje notlarını gözden geçir', 'Kişisel · Bugün 18:30', false),
    _Task('Su içmeyi hatırla', 'Sağlık · Bugün 20:00', true),
  ];

  @override
  void dispose() {
    _commandController.dispose();
    super.dispose();
  }

  void _sendCommand() {
    final command = _commandController.text.trim();
    if (command.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Önce bir komut yaz.')));
      return;
    }
    _commandController.clear();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
            'Demo yanıtı: “$command” komutunu not ettim. Gerçek AI bağlantısı henüz etkin değil.')));
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 900;
    final profileName =
        ref.watch(appSettingsProvider).asData?.value.profileName ?? '';
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(wide ? 40 : 20, 26, wide ? 40 : 20, 34),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _TopBar(wide: wide),
            const SizedBox(height: 30),
            _WelcomeCard(name: profileName),
            const SizedBox(height: 22),
            _QuickCommand(controller: _commandController, onSend: _sendCommand),
            const SizedBox(height: 27),
            if (wide)
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                    flex: 6,
                    child: _TasksCard(
                        tasks: _tasks,
                        onChanged: (index, value) =>
                            setState(() => _tasks[index].done = value))),
                const SizedBox(width: 18),
                Expanded(flex: 5, child: _ScheduleCard()),
              ])
            else ...[
              _TasksCard(
                  tasks: _tasks,
                  onChanged: (index, value) =>
                      setState(() => _tasks[index].done = value)),
              const SizedBox(height: 18),
              const _ScheduleCard(),
            ],
            const SizedBox(height: 26),
            const _SectionHeading(
                title: 'Yaklaşan hatırlatmalar', action: 'Tümünü gör'),
            const SizedBox(height: 12),
            const _ReminderCard(),
            const SizedBox(height: 26),
            const _SectionHeading(title: 'Hızlı erişim'),
            const SizedBox(height: 12),
            const _ShortcutGrid(),
          ]),
        ),
      ),
    );
  }
}

class _Task {
  _Task(this.title, this.subtitle, this.done);
  final String title;
  final String subtitle;
  bool done;
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.wide});
  final bool wide;
  @override
  Widget build(BuildContext context) {
    const weekdays = [
      'PAZARTESİ',
      'SALI',
      'ÇARŞAMBA',
      'PERŞEMBE',
      'CUMA',
      'CUMARTESİ',
      'PAZAR'
    ];
    const months = [
      'OCAK',
      'ŞUBAT',
      'MART',
      'NİSAN',
      'MAYIS',
      'HAZİRAN',
      'TEMMUZ',
      'AĞUSTOS',
      'EYLÜL',
      'EKİM',
      'KASIM',
      'ARALIK'
    ];
    final now = DateTime.now();
    final dateLabel =
        '${weekdays[now.weekday - 1]}, ${now.day} ${months[now.month - 1]}';
    return Row(children: [
      Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(dateLabel,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: AppColors.muted,
                letterSpacing: 1.4,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 5),
        Text('Genel Bakış',
            style: Theme.of(context)
                .textTheme
                .headlineMedium
                ?.copyWith(fontWeight: FontWeight.w700)),
      ])),
      if (wide) const _ProfileChip(),
      if (!wide)
        IconButton.filledTonal(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Bildirim merkezi demo aşamasında.'))),
            icon: const Icon(Icons.notifications_none_rounded)),
    ]);
  }
}

class _ProfileChip extends StatelessWidget {
  const _ProfileChip();
  @override
  Widget build(BuildContext context) => Row(children: [
        IconButton(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Yeni bildirim yok.'))),
            icon: const Icon(Icons.notifications_none_rounded,
                color: AppColors.muted)),
        const SizedBox(width: 8),
        Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.24),
                shape: BoxShape.circle),
            child: const Center(
                child: Text('S',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w700)))),
        const SizedBox(width: 10),
        const Text('Selam!', style: TextStyle(color: AppColors.muted)),
      ]);
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard({this.name = ''});
  final String name;
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF28245B), Color(0xFF191F39), AppColors.card]),
            border:
                Border.all(color: AppColors.accent.withValues(alpha: 0.28))),
        child: Row(children: [
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.wb_sunny_outlined,
                      color: Color(0xFFFFD17A), size: 19),
                  const SizedBox(width: 8),
                  Text('GÜNÜN GÜZEL GEÇSİN',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: const Color(0xFFD5D2FF),
                          letterSpacing: 1.3,
                          fontWeight: FontWeight.w700))
                ]),
                const SizedBox(height: 14),
                Text(
                    name.isEmpty
                        ? 'Merhaba! Bugün\nher şey yolunda.'
                        : 'Merhaba, $name!\nGünün güzel geçsin.',
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(height: 1.2, fontWeight: FontWeight.w700)),
                const SizedBox(height: 9),
                Text(
                    'Planına göz attım. Önünde 3 görev ve\nkeyifli bir gün var.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFFC0C3D5), height: 1.4)),
              ])),
          const SizedBox(width: 6),
          Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  shape: BoxShape.circle),
              child: const Icon(Icons.auto_awesome_rounded,
                  size: 36, color: Color(0xFFB8AEFF))),
        ]),
      );
}

class _QuickCommand extends StatelessWidget {
  const _QuickCommand({required this.controller, required this.onSend});
  final TextEditingController controller;
  final VoidCallback onSend;
  @override
  Widget build(BuildContext context) => Card(
      child: Padding(
          padding: const EdgeInsets.all(17),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(
              children: [
                const Icon(Icons.auto_awesome_rounded,
                    color: AppColors.accent, size: 19),
                const SizedBox(width: 8),
                Text('LIFE AI’a sor',
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const Spacer(),
                const _DemoTag()
              ],
            ),
            const SizedBox(height: 13),
            Row(children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => onSend(),
                  decoration: const InputDecoration(
                    hintText: 'Bugün neye yardımcı olayım?',
                    prefixIcon:
                        Icon(Icons.chat_bubble_outline_rounded, size: 19),
                    contentPadding: EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(width: 9),
              SizedBox(
                  height: 50,
                  width: 50,
                  child: FilledButton(
                      onPressed: onSend,
                      style: FilledButton.styleFrom(
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15))),
                      child: const Icon(Icons.arrow_upward_rounded))),
            ]),
          ])));
}

class _DemoTag extends StatelessWidget {
  const _DemoTag();
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
          color: AppColors.mint.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20)),
      child: const Text('DEMO',
          style: TextStyle(
              color: AppColors.mint,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8)));
}

class _TasksCard extends StatelessWidget {
  const _TasksCard({required this.tasks, required this.onChanged});
  final List<_Task> tasks;
  final void Function(int, bool) onChanged;
  @override
  Widget build(BuildContext context) => Card(
      child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 14, 12),
          child: Column(children: [
            _CardHeader(
                title: 'Bugünkü görevler',
                trailing:
                    '${tasks.where((task) => task.done).length}/${tasks.length} tamamlandı',
                icon: Icons.task_alt_rounded),
            const SizedBox(height: 8),
            for (var i = 0; i < tasks.length; i++)
              _TaskRow(
                  task: tasks[i], onChanged: (value) => onChanged(i, value)),
          ])));
}

class _TaskRow extends StatelessWidget {
  const _TaskRow({required this.task, required this.onChanged});
  final _Task task;
  final ValueChanged<bool> onChanged;
  @override
  Widget build(BuildContext context) => CheckboxListTile(
        value: task.done,
        onChanged: (value) => onChanged(value ?? false),
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        activeColor: AppColors.mint,
        checkboxShape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
        title: Text(task.title,
            style: TextStyle(
                fontSize: 13,
                color: task.done ? AppColors.muted : AppColors.text,
                decoration: task.done ? TextDecoration.lineThrough : null)),
        subtitle: Text(task.subtitle,
            style: const TextStyle(fontSize: 11, color: AppColors.muted)),
        dense: true,
      );
}

class _ScheduleCard extends StatelessWidget {
  const _ScheduleCard();
  @override
  Widget build(BuildContext context) => Card(
      child: Padding(
          padding: const EdgeInsets.all(18),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const _CardHeader(
                title: 'Günün programı',
                trailing: 'Bugün',
                icon: Icons.calendar_month_outlined),
            const SizedBox(height: 17),
            const _EventRow(
                time: '14:00',
                title: 'Matematik çalışma',
                detail: 'Eğitim · 45 dk',
                color: AppColors.accent),
            const SizedBox(height: 13),
            const _EventRow(
                time: '16:30',
                title: 'Proje zamanı',
                detail: 'Kişisel · 1 saat',
                color: AppColors.mint),
          ])));
}

class _EventRow extends StatelessWidget {
  const _EventRow(
      {required this.time,
      required this.title,
      required this.detail,
      required this.color});
  final String time, title, detail;
  final Color color;
  @override
  Widget build(BuildContext context) => Row(children: [
        Text(time,
            style: const TextStyle(
                color: AppColors.muted,
                fontSize: 12,
                fontWeight: FontWeight.w600)),
        const SizedBox(width: 12),
        Container(
            width: 3,
            height: 36,
            decoration: BoxDecoration(
                color: color, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 11),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 3),
          Text(detail,
              style: const TextStyle(color: AppColors.muted, fontSize: 11))
        ]))
      ]);
}

class _CardHeader extends StatelessWidget {
  const _CardHeader(
      {required this.title, required this.trailing, required this.icon});
  final String title, trailing;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Row(children: [
        Icon(icon, color: AppColors.accent, size: 19),
        const SizedBox(width: 8),
        Expanded(
            child: Text(title,
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700))),
        Text(trailing,
            style: const TextStyle(color: AppColors.muted, fontSize: 11))
      ]);
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, this.action});
  final String title;
  final String? action;
  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(
            child: Text(title,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700))),
        if (action != null)
          TextButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Hatırlatmalar demo verisidir.'))),
              child: Text(action!))
      ]);
}

class _ReminderCard extends StatelessWidget {
  const _ReminderCard();
  @override
  Widget build(BuildContext context) => Card(
      child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 17, vertical: 5),
          leading: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                  color: AppColors.mint.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14)),
              child: const Icon(Icons.notifications_active_outlined,
                  color: AppColors.mint, size: 20)),
          title: const Text('Arkadaşına mesaj at',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          subtitle: const Text('Bugün · 19:00',
              style: TextStyle(color: AppColors.muted, fontSize: 11)),
          trailing:
              const Icon(Icons.chevron_right_rounded, color: AppColors.muted)));
}

class _ShortcutGrid extends StatelessWidget {
  const _ShortcutGrid();
  @override
  Widget build(BuildContext context) {
    const items = [
      ('Eğitim', Icons.school_outlined, AppColors.accent),
      ('Sesli asistan', Icons.graphic_eq_rounded, AppColors.mint),
      ('Akıllı ev', Icons.home_outlined, Color(0xFFFFB25E)),
      ('Hafıza', Icons.bookmark_border_rounded, Color(0xFF63A5FF)),
      ('Ayarlar', Icons.settings_outlined, AppColors.muted),
    ];
    return LayoutBuilder(builder: (context, constraints) {
      final columns = constraints.maxWidth > 560 ? 4 : 2;
      return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: columns,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: columns == 4 ? 1.65 : 1.55,
          children: [
            for (final item in items)
              _ShortcutTile(title: item.$1, icon: item.$2, color: item.$3)
          ]);
    });
  }
}

class _ShortcutTile extends StatelessWidget {
  const _ShortcutTile(
      {required this.title, required this.icon, required this.color});
  final String title;
  final IconData icon;
  final Color color;
  @override
  Widget build(BuildContext context) => Card(
      child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => context.go(switch (title) {
                'Eğitim' => '/education',
                'Sesli asistan' => '/voice',
                'Akıllı ev' => '/smart-home',
                'Ayarlar' => '/settings',
                _ => '/memory',
              }),
          child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(icon, color: color, size: 23),
                    Text(title,
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600))
                  ]))));
}
