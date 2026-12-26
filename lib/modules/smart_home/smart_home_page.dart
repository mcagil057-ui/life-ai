import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import 'smart_device.dart';
import 'smart_home_provider.dart';

class SmartHomePage extends ConsumerStatefulWidget {
  const SmartHomePage({super.key});

  @override
  ConsumerState<SmartHomePage> createState() => _SmartHomePageState();
}

class _SmartHomePageState extends ConsumerState<SmartHomePage> {
  String _room = 'Tümü';

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(smartDevicesProvider);
    return LayoutBuilder(builder: (context, constraints) {
      final wide = constraints.maxWidth >= 720;
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 980),
          child: ListView(
            padding:
                EdgeInsets.fromLTRB(wide ? 32 : 18, 24, wide ? 32 : 18, 32),
            children: [
              const Text('AKILLI EV',
                  style: TextStyle(
                      color: AppColors.muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5)),
              const SizedBox(height: 5),
              const Text('Evinin durumu',
                  style: TextStyle(fontSize: 25, fontWeight: FontWeight.w700)),
              const SizedBox(height: 5),
              const Text(
                  'Cihazları odalara göre görüntüle ve demo durumlarını değiştir.',
                  style: TextStyle(color: AppColors.muted, fontSize: 13)),
              const SizedBox(height: 20),
              value.when(
                loading: () => const Padding(
                    padding: EdgeInsets.all(48),
                    child: Center(child: CircularProgressIndicator())),
                error: (_, __) => Card(
                    child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(children: [
                          const Text('Cihaz listesi açılamadı.'),
                          TextButton(
                              onPressed: () =>
                                  ref.invalidate(smartDevicesProvider),
                              child: const Text('Tekrar dene'))
                        ]))),
                data: (devices) => _DevicesContent(
                  devices: devices,
                  room: _room,
                  wide: wide,
                  onRoomChanged: (room) => setState(() => _room = room),
                  onPowerChanged: (device, isOn) => _setPower(device, isOn),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Future<void> _setPower(SmartDevice device, bool isOn) async {
    try {
      await ref.read(smartDevicesProvider.notifier).setPower(device.id, isOn);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Demo cihaz durumu kaydedilemedi.')),
        );
      }
    }
  }
}

class _DevicesContent extends StatelessWidget {
  const _DevicesContent(
      {required this.devices,
      required this.room,
      required this.wide,
      required this.onRoomChanged,
      required this.onPowerChanged});

  final List<SmartDevice> devices;
  final String room;
  final bool wide;
  final ValueChanged<String> onRoomChanged;
  final void Function(SmartDevice, bool) onPowerChanged;

  @override
  Widget build(BuildContext context) {
    final rooms = [
      'Tümü',
      ...{for (final device in devices) device.room}
    ];
    final visible = devices
        .where((device) => room == 'Tümü' || device.room == room)
        .toList();
    final active = devices.where((device) => device.isOn).length;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Card(
          child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                        color: AppColors.accent.withValues(alpha: .14),
                        borderRadius: BorderRadius.circular(14)),
                    child: const Icon(Icons.hub_outlined,
                        color: AppColors.accent)),
                const SizedBox(width: 12),
                const Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text('Home Assistant',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      SizedBox(height: 3),
                      Text('Bağlantı kurulmadı',
                          style:
                              TextStyle(color: AppColors.muted, fontSize: 12))
                    ])),
                Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                        color: const Color(0xFFFFB36B).withValues(alpha: .12),
                        borderRadius: BorderRadius.circular(20)),
                    child: const Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.science_outlined,
                          size: 14, color: Color(0xFFFFB36B)),
                      SizedBox(width: 5),
                      Text('Demo',
                          style: TextStyle(
                              color: Color(0xFFFFB36B),
                              fontSize: 11,
                              fontWeight: FontWeight.w700))
                    ])),
              ]))),
      const SizedBox(height: 12),
      Card(
          child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(children: [
                const Icon(Icons.power_settings_new_rounded,
                    color: AppColors.mint),
                const SizedBox(width: 10),
                Expanded(
                    child: Text('$active / ${devices.length} cihaz açık',
                        style: const TextStyle(fontWeight: FontWeight.w600))),
                const Text('Yerel demo',
                    style: TextStyle(color: AppColors.muted, fontSize: 11))
              ]))),
      const SizedBox(height: 17),
      SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            for (final item in rooms)
              Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                      label: Text(item),
                      selected: item == room,
                      onSelected: (_) => onRoomChanged(item)))
          ])),
      const SizedBox(height: 14),
      if (visible.isEmpty)
        const Card(
            child: Padding(
                padding: EdgeInsets.all(22),
                child: Text('Bu odada demo cihaz bulunamadı.',
                    style: TextStyle(color: AppColors.muted))))
      else if (wide)
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: visible.length,
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 330,
              mainAxisExtent: 150,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12),
          itemBuilder: (context, index) => _DeviceCard(
              device: visible[index],
              onChanged: (value) => onPowerChanged(visible[index], value)),
        )
      else
        for (final device in visible) ...[
          _DeviceCard(
              device: device,
              onChanged: (value) => onPowerChanged(device, value)),
          const SizedBox(height: 9),
        ],
      const SizedBox(height: 15),
      const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(Icons.info_outline_rounded, size: 16, color: AppColors.muted),
        SizedBox(width: 8),
        Expanded(
            child: Text(
                'Demo anahtarları sadece bu ekrandaki durumu değiştirip cihazda saklar. Gerçek ev cihazları kontrol edilmiyor; Home Assistant bağlı değil.',
                style: TextStyle(color: AppColors.muted, fontSize: 11)))
      ]),
    ]);
  }
}

class _DeviceCard extends StatelessWidget {
  const _DeviceCard({required this.device, required this.onChanged});
  final SmartDevice device;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final color = device.isOn ? AppColors.mint : AppColors.muted;
    return Card(
        child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
            child: Row(children: [
              Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                      color: color.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(14)),
                  child: Icon(_deviceIcon(device.kind), color: color)),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(device.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text('${device.room} · ${device.isOn ? 'Açık' : 'Kapalı'}',
                        style: const TextStyle(
                            color: AppColors.muted, fontSize: 11))
                  ])),
              Switch.adaptive(
                  key: ValueKey('smart-device-${device.id}'),
                  value: device.isOn,
                  onChanged: onChanged),
            ])));
  }
}

IconData _deviceIcon(SmartDeviceKind kind) => switch (kind) {
      SmartDeviceKind.light => Icons.lightbulb_outline_rounded,
      SmartDeviceKind.plug => Icons.power_outlined,
      SmartDeviceKind.climate => Icons.thermostat_rounded,
      SmartDeviceKind.speaker => Icons.speaker_rounded,
    };
