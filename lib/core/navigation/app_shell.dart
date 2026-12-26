import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_theme.dart';

class _Destination {
  const _Destination(this.label, this.path, this.icon, this.selectedIcon);
  final String label;
  final String path;
  final IconData icon;
  final IconData selectedIcon;
}

const _destinations = [
  _Destination(
      'Ana sayfa', '/home', Icons.grid_view_outlined, Icons.grid_view_rounded),
  _Destination('AI Asistan', '/assistant', Icons.auto_awesome_outlined,
      Icons.auto_awesome_rounded),
  _Destination('Günlük', '/daily', Icons.check_circle_outline_rounded,
      Icons.check_circle_rounded),
  _Destination(
      'Eğitim', '/education', Icons.school_outlined, Icons.school_rounded),
  _Destination(
      'Sesli', '/voice', Icons.graphic_eq_outlined, Icons.graphic_eq_rounded),
  _Destination(
      'Akıllı ev', '/smart-home', Icons.home_outlined, Icons.home_rounded),
  _Destination('Hafıza', '/memory', Icons.bookmark_border_rounded,
      Icons.bookmark_rounded),
  _Destination(
      'Ayarlar', '/settings', Icons.settings_outlined, Icons.settings_rounded),
];

class AppShell extends StatelessWidget {
  const AppShell({required this.location, required this.child, super.key});
  final String location;
  final Widget child;

  int get _selectedIndex {
    final index = _destinations.indexWhere((item) => item.path == location);
    return index < 0 ? 0 : index;
  }

  void _go(BuildContext context, int index) =>
      context.go(_destinations[index].path);

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    if (!wide) {
      final visible = [0, 1, 2, 3, 4];
      final current = visible.contains(_selectedIndex)
          ? visible.indexOf(_selectedIndex)
          : 0;
      return Scaffold(
        body: SafeArea(child: child),
        bottomNavigationBar: NavigationBar(
          selectedIndex: current,
          onDestinationSelected: (index) => _go(context, visible[index]),
          destinations: visible
              .map((i) => NavigationDestination(
                  icon: Icon(_destinations[i].icon),
                  selectedIcon: Icon(_destinations[i].selectedIcon),
                  label: _destinations[i].label))
              .toList(),
        ),
      );
    }
    return Scaffold(
      body: SafeArea(
        child: Row(children: [
          Container(
            width: 238,
            decoration: const BoxDecoration(
                border: Border(right: BorderSide(color: AppColors.border))),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Padding(
                  padding: EdgeInsets.fromLTRB(24, 26, 16, 28),
                  child: _Brand()),
              Expanded(
                  child: ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      children: [
                    for (var i = 0; i < _destinations.length; i++)
                      Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: _SideItem(
                              item: _destinations[i],
                              selected: i == _selectedIndex,
                              onTap: () => _go(context, i))),
                  ])),
              const Padding(padding: EdgeInsets.all(18), child: _DemoBadge()),
            ]),
          ),
          Expanded(child: child),
        ]),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();
  @override
  Widget build(BuildContext context) => Row(children: [
        Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.auto_awesome_rounded,
                color: Colors.white, size: 20)),
        const SizedBox(width: 11),
        const Text('LIFE AI',
            style: TextStyle(
                fontSize: 17, fontWeight: FontWeight.w700, letterSpacing: 1.2)),
      ]);
}

class _SideItem extends StatelessWidget {
  const _SideItem(
      {required this.item, required this.selected, required this.onTap});
  final _Destination item;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
        color: selected
            ? AppColors.accent.withValues(alpha: 0.16)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: ListTile(
            dense: true,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            leading: Icon(selected ? item.selectedIcon : item.icon,
                color: selected ? AppColors.accent : AppColors.muted, size: 21),
            title: Text(item.label,
                style: TextStyle(
                    color: selected ? Colors.white : AppColors.muted,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400)),
            onTap: onTap),
      );
}

class _DemoBadge extends StatelessWidget {
  const _DemoBadge();
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
          color: AppColors.card, borderRadius: BorderRadius.circular(15)),
      child: const Row(children: [
        Icon(Icons.science_outlined, color: AppColors.mint, size: 19),
        SizedBox(width: 9),
        Expanded(
            child: Text('Demo modu',
                style: TextStyle(color: AppColors.muted, fontSize: 13))),
        Icon(Icons.circle, color: AppColors.mint, size: 8)
      ]));
}
