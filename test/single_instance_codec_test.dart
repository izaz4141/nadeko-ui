import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:nadeko_ui/nadeko_ui.dart';

void main() {
  group('single instance codec', () {
    test('an empty handover is the bare focus command', () {
      expect(encodeRequest(const []), focusCommand);
      expect(decodeTargets(focusCommand), isEmpty);
    });

    test('round-trips file targets', () {
      final message = encodeRequest(['/music/a.mp3', '/music/b.flac']);

      expect(jsonDecode(message), {
        'cmd': 'open',
        'paths': ['/music/a.mp3', '/music/b.flac'],
      });
      expect(decodeTargets(message), ['/music/a.mp3', '/music/b.flac']);
    });

    test('drops non-string paths', () {
      final message = jsonEncode({
        'cmd': 'open',
        'paths': ['/ok.mp3', 42, null],
      });

      expect(decodeTargets(message), ['/ok.mp3']);
    });

    test('rejects unknown or malformed messages', () {
      expect(decodeTargets(''), isEmpty);
      expect(decodeTargets('not json'), isEmpty);
      expect(decodeTargets(jsonEncode({'cmd': 'other'})), isEmpty);
      expect(
        decodeTargets(jsonEncode({'cmd': 'open', 'paths': 'nope'})),
        isEmpty,
      );
    });
  });
}
