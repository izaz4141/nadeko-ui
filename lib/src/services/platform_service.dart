import 'package:flutter/foundation.dart';

import '../interfaces/host_resolver.dart';

/// Pure platform getters plus remote-host detection.
///
/// The app supplies [HostResolver]; the package never reads app settings.
class PlatformService {
  PlatformService({this.hostResolver});

  final HostResolver? hostResolver;

  static bool get isWeb => kIsWeb;

  static bool get isDesktop =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.linux ||
          defaultTargetPlatform == TargetPlatform.macOS);

  static bool get isMobile =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static bool get isLinux =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.linux;

  static bool get isWindows =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.windows;

  static bool get isMacOS =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.macOS;

  static bool get isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static bool get isIOS =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  /// True when the configured host is not loopback.
  bool get isRemote {
    if (kIsWeb) return true;

    var hostname = hostResolver?.call() ?? '127.0.0.1';
    if (hostname.contains('://')) {
      try {
        hostname = Uri.parse(hostname).host;
      } on FormatException {
        // Keep the raw value; it is still compared as a hostname.
      }
    }
    return hostname != '127.0.0.1' && hostname != 'localhost';
  }
}
