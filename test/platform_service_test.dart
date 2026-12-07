import 'package:flutter_test/flutter_test.dart';
import 'package:nadeko_ui/nadeko_ui.dart';

void main() {
  group('PlatformService.isRemote', () {
    test('treats loopback hosts as local', () {
      expect(
        PlatformService(hostResolver: () => '127.0.0.1').isRemote,
        isFalse,
      );
      expect(
        PlatformService(hostResolver: () => 'localhost').isRemote,
        isFalse,
      );
    });

    test('treats other hosts as remote', () {
      expect(
        PlatformService(hostResolver: () => 'example.com').isRemote,
        isTrue,
      );
      expect(
        PlatformService(hostResolver: () => 'https://example.com:8080')
            .isRemote,
        isTrue,
      );
      expect(
        PlatformService(hostResolver: () => '192.168.1.20').isRemote,
        isTrue,
      );
    });

    test('defaults to loopback when no resolver is supplied', () {
      expect(PlatformService().isRemote, isFalse);
    });
  });
}
