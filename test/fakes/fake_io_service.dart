import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:nadeko_ui/nadeko_ui.dart';

/// In-memory [IOService] for CLI and picker tests.
class FakeIOService implements IOService {
  FakeIOService({
    Set<String> existingFiles = const {},
    this.env = const {},
    this.cookies = const {},
  }) : existingFiles = {...existingFiles};

  final Set<String> existingFiles;
  final Map<String, String> env;
  final Map<String, String> cookies;

  final List<String> writtenLines = [];
  int? exitCode;

  @override
  Future<bool> fileExists(String path) async => existingFiles.contains(path);

  @override
  void writeLine(String line) => writtenLines.add(line);

  @override
  void exit(int code) => exitCode = code;

  @override
  String? getEnv(String name) => env[name];

  @override
  String? getCookie(String name) => cookies[name];

  @override
  Future<String> getConfigDir() async => '/config';

  @override
  Future<String> getDownloadsDir() async => '/downloads';

  @override
  Future<String> getTempDir() async => '/tmp';

  @override
  Future<String> readFile(String path) async => '';

  @override
  Future<void> writeFile(String path, String content) async =>
      existingFiles.add(path);

  @override
  Future<void> deleteFile(String path) async => existingFiles.remove(path);

  @override
  String get executablePath => '/app';

  @override
  Future<LocalChannel> connect(String host, int port) async =>
      throw UnsupportedError('No sockets in FakeIOService');

  @override
  Future<LocalServer> bind(String host, {int port = 0}) async =>
      throw UnsupportedError('No sockets in FakeIOService');

  @override
  Future<void> createDirectory(String path, {bool recursive = false}) async {}

  @override
  Future<bool> directoryExists(String path) async => false;

  @override
  Future<Uint8List> readFileBytes(String path) async => Uint8List(0);

  @override
  Future<void> writeFileBytes(String path, Uint8List bytes) async {}

  @override
  Future<Uri?> pickDirectory(
    BuildContext context, {
    String? initialPath,
  }) async => null;

  @override
  Future<void> setPermissions(String path, String mode) async {}

  @override
  Future<bool> openPath(String path) async => true;

  @override
  Future<bool> revealInFolder(String path) async => true;

  @override
  Future<PickFileResult?> pickFile({List<String>? allowedExtensions}) async =>
      null;

  @override
  Future<Map<String, dynamic>> readLocalSettings() async => {};

  @override
  Future<bool> writeLocalSettings(Map<String, dynamic> values) async => true;

  @override
  Future<void> downloadBytes(String name, Uint8List bytes) async {}
}
