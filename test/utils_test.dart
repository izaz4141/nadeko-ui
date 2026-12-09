import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:nadeko_ui/nadeko_ui.dart';

void main() {
  group('formatBytes', () {
    test('keeps whole bytes below 1 KB', () {
      expect(formatBytes(0), '0 B');
      expect(formatBytes(512), '512 B');
    });

    test('uses binary units with the requested decimals', () {
      expect(formatBytes(1024), '1.0 KB');
      expect(formatBytes(1536), '1.5 KB');
      expect(formatBytes(1536, decimals: 0), '2 KB');
      expect(formatBytes(1024 * 1024), '1.0 MB');
      expect(formatBytes(1024 * 1024 * 1024), '1.0 GB');
    });
  });

  test('formatSpeed uses binary units', () {
    expect(formatSpeed(0), '0.0 B/s');
    expect(formatSpeed(1024), '1.0 KB/s');
    expect(formatSpeed(1024 * 1024), '1.0 MB/s');
  });

  group('formatDuration', () {
    test('is empty for a missing duration', () {
      expect(formatDuration(null), '--:--');
    });

    test('drops the hour part below one hour', () {
      expect(formatDuration(65), '01:05');
    });

    test('keeps hours from one hour up', () {
      expect(formatDuration(3661), '01:01:01');
    });
  });

  test('formatTimestamp falls back to the input', () {
    expect(formatTimestamp('not-a-date'), 'not-a-date');
  });

  test('converts between snake and camel case', () {
    expect(snakeToCamel('hello_world'), 'helloWorld');
    expect(camelToSnake('helloWorld'), 'hello_world');
  });

  group('isUrl', () {
    test('accepts http, https, and magnet links', () {
      expect(isUrl('https://example.com/path'), isTrue);
      expect(isUrl('http://127.0.0.1:8080'), isTrue);
      expect(isUrl('magnet:?xt=urn:btih:abc'), isTrue);
    });

    test('rejects plain text and local paths', () {
      expect(isUrl('not a url'), isFalse);
      expect(isUrl('/music/a.mp3'), isFalse);
    });
  });

  test('isLocalHost recognises loopback names', () {
    expect(isLocalHost(' 127.0.0.1 '), isTrue);
    expect(isLocalHost('localhost'), isTrue);
    expect(isLocalHost('10.0.0.5'), isFalse);
  });

  group('path helpers', () {
    test('basename handles both separators', () {
      expect(basename('/music/a.mp3'), 'a.mp3');
      expect(basename(r'C:\music\a.mp3'), 'a.mp3');
    });

    test('extension ignores dotfiles and lowercases', () {
      expect(extension('/music/a.MP3'), '.mp3');
      expect(extension('/music/.hidden'), '');
      expect(extension('/music/plain'), '');
    });

    test('pathStyling replaces the home prefix', () {
      expect(pathStyling('/home/alice/music/a.mp3'), '~/music/a.mp3');
      expect(pathStyling('/srv/music/a.mp3'), '/srv/music/a.mp3');
    });
  });

  group('decodeBytes', () {
    test('accepts base64 strings', () {
      expect(decodeBytes(base64Encode([1, 2, 3])), [1, 2, 3]);
    });

    test('accepts byte lists', () {
      expect(decodeBytes([1, 2, 3]), Uint8List.fromList([1, 2, 3]));
    });

    test('returns null for unsupported values', () {
      expect(decodeBytes(null), isNull);
      expect(decodeBytes(42), isNull);
    });
  });
}
