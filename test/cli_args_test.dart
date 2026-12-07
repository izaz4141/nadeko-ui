import 'package:flutter_test/flutter_test.dart';
import 'package:nadeko_ui/nadeko_ui.dart';

import 'fakes/fake_io_service.dart';

bool _isAudio(String path) => path.endsWith('.mp3');

void main() {
  group('parseCliArgs', () {
    test('returns ShowHelp for -h and --help', () async {
      for (final flag in ['-h', '--help']) {
        final action = await parseCliArgs(
          [flag],
          FakeIOService(),
          appName: 'Nadeko',
          usage: 'usage text',
          isTarget: _isAudio,
        );

        expect(action, isA<ShowHelp>());
        expect((action as ShowHelp).usage, 'usage text');
      }
    });

    test('returns ShowVersion for -v and --version', () async {
      for (final flag in ['-v', '--version']) {
        final action = await parseCliArgs(
          [flag],
          FakeIOService(),
          appName: 'Nadeko',
          usage: 'usage text',
          isTarget: _isAudio,
        );

        expect(action, isA<ShowVersion>());
        expect((action as ShowVersion).appName, 'Nadeko');
      }
    });

    test('accepts local paths and file URIs that exist', () async {
      final uri = Uri.file('/music/a.mp3').toString();
      final action = await parseCliArgs(
        ['/music/b.mp3', uri, '/music/missing.mp3', '/music/notes.txt'],
        FakeIOService(
          existingFiles: {'/music/b.mp3', '/music/a.mp3', '/music/notes.txt'},
        ),
        appName: 'Nadeko',
        usage: 'usage text',
        isTarget: _isAudio,
      );

      expect(action, isA<OpenTarget>());
      expect((action as OpenTarget).targets, ['/music/b.mp3', '/music/a.mp3']);
    });

    test('falls back to RunNormally without targets', () async {
      final action = await parseCliArgs(
        [],
        FakeIOService(),
        appName: 'Nadeko',
        usage: 'usage text',
        isTarget: _isAudio,
      );

      expect(action, isA<RunNormally>());
    });
  });

  group('OpenTargetService', () {
    test('takes startup targets once', () {
      final service = OpenTargetService.instance;
      service.setStartupTargets(['/a.mp3']);

      expect(service.takeStartupTargets(), ['/a.mp3']);
      expect(service.takeStartupTargets(), isNull);
    });
  });
}
