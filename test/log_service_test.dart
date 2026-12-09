import 'package:flutter_test/flutter_test.dart';
import 'package:nadeko_ui/nadeko_ui.dart';

class _MemoryIO implements IOService {
  final Map<String, String> files = {};

  @override
  Future<String> getConfigDir() async => '/config';

  @override
  Future<bool> fileExists(String path) async => files.containsKey(path);

  @override
  Future<String> readFile(String path) async => files[path] ?? '';

  @override
  Future<void> writeFile(String path, String content) async =>
      files[path] = content;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _MemoryIO io;

  setUp(() {
    io = _MemoryIO();
    LogService.logs.value = [];
  });

  test('init loads an existing log file', () async {
    io.files['/config/error.log'] = '[ERROR][25/12/09|10:00:00] boom';

    await LogService.init(io: io);

    expect(LogService.logs.value, hasLength(1));
    expect(LogService.logs.value.single.level, LogLevel.error);
    expect(LogService.logs.value.single.message, 'boom');
  });

  test('records errors into the file and rotates at maxLines', () async {
    await LogService.init(io: io, maxLines: 2);

    LogService.recordLog('[ERROR][25/12/09|10:00:00] first');
    await Future<void>.delayed(Duration.zero);
    LogService.recordLog('[ERROR][25/12/09|10:00:01] second');
    await Future<void>.delayed(Duration.zero);
    LogService.recordLog('[ERROR][25/12/09|10:00:02] third');
    await Future<void>.delayed(Duration.zero);

    final lines = io.files['/config/error.log']!.split('\n');
    expect(lines, hasLength(2));
    expect(lines.last, contains('third'));
  });

  test('clearLogs empties the file and the ring', () async {
    await LogService.init(io: io);
    LogService.recordLog('[ERROR][25/12/09|10:00:00] boom');
    await Future<void>.delayed(Duration.zero);

    await LogService.clearLogs();

    expect(io.files['/config/error.log'], '');
    expect(LogService.logs.value, isEmpty);
  });

  test('memory-only init keeps logs without a file', () async {
    await LogService.init();

    LogService.recordLog('[ERROR][25/12/09|10:00:00] boom');

    expect(LogService.logs.value, hasLength(1));
    expect(io.files, isEmpty);
  });
}
