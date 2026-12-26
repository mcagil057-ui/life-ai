import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../modules/home/home_page.dart';
import '../../modules/assistant/assistant_page.dart';
import 'app_shell.dart';

final appRouter = GoRouter(
  initialLocation: '/home',
  routes: [
    ShellRoute(
      builder: (context, state, child) =>
          AppShell(location: state.uri.path, child: child),
      routes: [
        GoRoute(path: '/home', builder: (context, state) => const HomePage()),
        GoRoute(
          path: '/assistant',
          builder: (context, state) => const AssistantPage(),
        ),
        GoRoute(
            path: '/daily',
            builder: (context, state) => const ModulePreviewPage(
                title: 'Günlük Asistan',
                icon: Icons.check_circle_outline_rounded)),
        GoRoute(
            path: '/education',
            builder: (context, state) => const ModulePreviewPage(
                title: 'Eğitim', icon: Icons.school_outlined)),
        GoRoute(
            path: '/voice',
            builder: (context, state) => const ModulePreviewPage(
                title: 'Sesli Asistan', icon: Icons.graphic_eq_rounded)),
        GoRoute(
            path: '/smart-home',
            builder: (context, state) => const ModulePreviewPage(
                title: 'Akıllı Ev', icon: Icons.home_outlined)),
        GoRoute(
            path: '/memory',
            builder: (context, state) => const ModulePreviewPage(
                title: 'Dijital Hafıza', icon: Icons.bookmark_border_rounded)),
        GoRoute(
            path: '/settings',
            builder: (context, state) => const ModulePreviewPage(
                title: 'Ayarlar', icon: Icons.settings_outlined)),
      ],
    ),
  ],
);

class ModulePreviewPage extends StatelessWidget {
  const ModulePreviewPage({required this.title, required this.icon, super.key});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 48, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 18),
            Text(title, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 10),
            Text(
                'Bu modül LIFE AI demo uygulamasında sıradaki geliştirme adımlarından biri.',
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: const Color(0xFF9AA4B5))),
            const SizedBox(height: 22),
            OutlinedButton.icon(
                onPressed: () => context.go('/home'),
                icon: const Icon(Icons.arrow_back_rounded),
                label: const Text('Ana sayfaya dön')),
          ]),
        ),
      ),
    );
  }
}
