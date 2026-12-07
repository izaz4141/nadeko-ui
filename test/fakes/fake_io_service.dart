import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:nadeko_ui/nadeko_ui.dart';

/// In-memory [IOService] for CLI and picker tests.
class FakeIOService implements IOService {
  FakeIOService({
    this.existingFiles = const {},
    this.env = const {},
    this.cookies = const {},
  });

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
  Future<String> getDatabasePath() async => '/config/data/app.db';

  @override
  Future<String> getTorrentPersistencePath() async => '/config/data/torrents';

  @override
  Future<String> getTempDir() async => '/tmp';

  @override
  Future<String> readFile(String path) async => '';

  @override
  Future<void> writeFile(String path, String content) async {}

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
  Future<PickFileResult?> pickFile({List<String>? allowedExtensions}) async =>
      null;

  @override
  Future<Map<String, dynamic>> readLocalSettings() async => {};

  @override
  Future<bool> writeLocalSettings(Map<String, dynamic> values) async => true;

  @override
  Future<void> downloadBytes(String name, Uint8List bytes) async {}
}
