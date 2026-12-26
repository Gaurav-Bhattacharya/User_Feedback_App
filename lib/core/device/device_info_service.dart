import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';

class DeviceInfoService {
  DeviceInfoService(this._plugin);
  final DeviceInfoPlugin _plugin;

  Future<String> getDeviceSummary() async {
    if (!Platform.isAndroid) {
      return Platform.operatingSystem;
    }
    try {
      final AndroidDeviceInfo info = await _plugin.androidInfo;
      final String brand = info.manufacturer.isNotEmpty
          ? info.manufacturer[0].toUpperCase() + info.manufacturer.substring(1)
          : 'Android';
      return '$brand ${info.model} | Android ${info.version.release} (SDK ${info.version.sdkInt})';
    } catch (_) {
      return 'Android Device (unknown model)';
    }
  }
}