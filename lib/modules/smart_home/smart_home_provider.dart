import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'smart_device.dart';
import 'smart_home_service.dart';

final smartDevicesProvider =
    AsyncNotifierProvider<SmartDevicesNotifier, List<SmartDevice>>(
  SmartDevicesNotifier.new,
);

class SmartDevicesNotifier extends AsyncNotifier<List<SmartDevice>> {
  @override
  FutureOr<List<SmartDevice>> build() =>
      ref.watch(smartHomeServiceProvider).getDevices();

  Future<void> setPower(String id, bool isOn) async {
    final current = state.asData?.value ?? const <SmartDevice>[];
    final next = [
      for (final device in current)
        if (device.id == id) device.copyWith(isOn: isOn) else device,
    ];
    state = AsyncData(next);
    await ref.read(smartHomeServiceProvider).setPower(id, isOn);
  }
}
