import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'smart_device.dart';

abstract interface class SmartHomeRepository {
  Future<List<SmartDevice>> loadDevices();
  Future<void> saveDevices(List<SmartDevice> devices);
}

class LocalSmartHomeRepository implements SmartHomeRepository {
  static const _storageKey = 'life_ai.smart_home.devices.v1';

  @override
  Future<List<SmartDevice>> loadDevices() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      await saveDevices(demoSmartDevices);
      return demoSmartDevices;
    }
    try {
      return (jsonDecode(raw) as List<dynamic>)
          .map((item) => SmartDevice.fromJson(
              Map<String, Object?>.from(item as Map<dynamic, dynamic>)))
          .toList();
    } on FormatException {
      return demoSmartDevices;
    } on TypeError {
      return demoSmartDevices;
    }
  }

  @override
  Future<void> saveDevices(List<SmartDevice> devices) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey,
        jsonEncode(devices.map((device) => device.toJson()).toList()));
  }
}
