import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nadeko_ui/nadeko_ui.dart';
import 'package:nadeko_ui/src/services/io/io_service_native.dart';

class _FakePicker implements PickerIO {
  const _FakePicker();

  @override
  Future<String?> pickDirectory(
    BuildContext context, {
    String? initialPath,
  }) async => '/picked';

  @override
  Future<PickFileResult?> pickFile({List<String>? allowedExtensions}) async =>
      null;
}

void main() {
  late Directory temp;
  late NativeIOService io;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('nadeko_io_');
    io = NativeIOService(
      config: const IOServiceConfig(databaseFileName: 'app.db'),
      picker: const _FakePicker(),
    );
  });

  tearDown(() async {
    if (await temp.exists()) await temp.delete(recursive: true);
  });

  test('writes and reads text through nested directories', () async {
    final path = '${temp.path}/nested/a.txt';

    await io.writeFile(path, 'hello');

    expect(await io.fileExists(path), isTrue);
    expect(await io.readFile(path), 'hello');
    expect(await io.directoryExists('${temp.path}/nested'), isTrue);
  });

  test('writes and reads bytes', () async {
    final path = '${temp.path}/bytes.bin';
    final bytes = Uint8List.fromList([1, 2, 3, 4]);

    await io.writeFileBytes(path, bytes);

    expect(await io.readFileBytes(path), bytes);
  });

  test('creates directories recursively', () async {
    final path = '${temp.path}/a/b/c';

    await io.createDirectory(path, recursive: true);

    expect(await io.directoryExists(path), isTrue);
  });

  testWidgets('pickDirectory converts a picked path to a Uri', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      Builder(
        builder: (ctx) {
          context = ctx;
          return const SizedBox();
        },
      ),
    );

    final picked = await io.pickDirectory(context);

    expect(picked, Uri.file('/picked'));
  });
}
