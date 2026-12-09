import 'package:device_info_plus/device_info_plus.dart';

import '../services/platform_service.dart';

String? _cachedDeviceId;

/// A stable device identifier for the current platform, cached per process.
Future<String> getDeviceId() async {
  final cached = _cachedDeviceId;
  if (cached != null) return cached;

  final deviceInfo = DeviceInfoPlugin();
  var deviceId = '';

  if (PlatformService.isAndroid) {
    deviceId = (await deviceInfo.androidInfo).id;
  } else if (PlatformService.isLinux) {
    deviceId = (await deviceInfo.linuxInfo).id;
  } else if (PlatformService.isWindows) {
    deviceId = (await deviceInfo.windowsInfo).deviceId;
  }

  _cachedDeviceId = deviceId;
  return deviceId;
}
