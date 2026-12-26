import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'smart_device.dart';
import 'smart_home_repository.dart';

/// Contract for future Home Assistant adapters. The current implementation
/// changes only locally stored demo device states.
abstract interface class SmartHomeService {
  Future<List<SmartDevice>> getDevices();
  Future<void> setPower(String deviceId, bool isOn);
}

class DemoSmartHomeService implements SmartHomeService {
  DemoSmartHomeService(this._repository);

  final SmartHomeRepository _repository;

  @override
  Future<List<SmartDevice>> getDevices() => _repository.loadDevices();

  @override
  Future<void> setPower(String deviceId, bool isOn) async {
    final devices = await _repository.loadDevices();
    await _repository.saveDevices([
      for (final device in devices)
        if (device.id == deviceId) device.copyWith(isOn: isOn) else device,
    ]);
  }
}

final smartHomeRepositoryProvider =
    Provider<SmartHomeRepository>((ref) => LocalSmartHomeRepository());

final smartHomeServiceProvider = Provider<SmartHomeService>(
  (ref) => DemoSmartHomeService(ref.watch(smartHomeRepositoryProvider)),
);
