import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nadeko_ui/nadeko_ui.dart';
import 'package:nadeko_ui/src/services/io/native.dart';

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
    io = NativeIOService(picker: const _FakePicker());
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

  test('deletes an existing file and ignores a missing one', () async {
    final path = '${temp.path}/gone.txt';
    await io.writeFile(path, 'x');

    await io.deleteFile(path);

    expect(await io.fileExists(path), isFalse);
    await io.deleteFile(path);
  });

  test('binds and connects over an explicit host', () async {
    final server = await io.bind('127.0.0.1');
    addTearDown(server.close);
    final received = server.messages.first;

    final channel = await io.connect('127.0.0.1', server.port);
    await channel.send('hello');

    expect(await received, 'hello');
  });
}
