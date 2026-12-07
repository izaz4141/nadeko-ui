import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import 'io_service_base.dart';

class StubIOService implements IOService {
  const StubIOService();

  Never _unsupported() => throw UnsupportedError('IO is not available here.');

  @override
  Future<String> getConfigDir() async => _unsupported();
  @override
  Future<String> getDownloadsDir() async => _unsupported();
  @override
  Future<String> getDatabasePath() async => _unsupported();
  @override
  Future<String> getTorrentPersistencePath() async => _unsupported();
  @override
  Future<bool> fileExists(String path) async => _unsupported();
  @override
  Future<String> readFile(String path) async => _unsupported();
  @override
  Future<void> writeFile(String path, String content) async => _unsupported();
  @override
  Future<void> createDirectory(String path, {bool recursive = false}) async =>
      _unsupported();
  @override
  Future<bool> directoryExists(String path) async => _unsupported();
  @override
  Future<Uint8List> readFileBytes(String path) async => _unsupported();
  @override
  Future<void> writeFileBytes(String path, Uint8List bytes) async =>
      _unsupported();
  @override
  Future<Uri?> pickDirectory(
    BuildContext context, {
    String? initialPath,
  }) async => null;
  @override
  Future<void> setPermissions(String path, String mode) async {}
  @override
  String? getCookie(String name) => _unsupported();
  @override
  String? getEnv(String env) => _unsupported();
  @override
  Future<PickFileResult?> pickFile({List<String>? allowedExtensions}) async =>
      null;
  @override
  Future<Map<String, dynamic>> readLocalSettings() async => _unsupported();
  @override
  Future<bool> writeLocalSettings(Map<String, dynamic> values) async =>
      _unsupported();
  @override
  Future<String> getTempDir() async => _unsupported();
  @override
  Future<void> downloadBytes(String name, Uint8List bytes) async {}
  @override
  void writeLine(String line) {}
  @override
  void exit(int code) => _unsupported();
}

IOService getIOService({
  required IOServiceConfig config,
  required PickerIO picker,
  LocalSettingsIO? localSettings,
}) => const StubIOService();
