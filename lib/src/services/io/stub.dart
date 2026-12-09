import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import '../../interfaces/folder_picker.dart';
import '../../interfaces/local_channel.dart';
import 'base.dart';

class StubIOService implements IOService {
  const StubIOService();

  Never _unsupported() => throw UnsupportedError('IO is not available here.');

  @override
  Future<String> getConfigDir() async => _unsupported();
  @override
  Future<String> getDownloadsDir() async => _unsupported();
  @override
  Future<String> getTempDir() async => _unsupported();
  @override
  Future<bool> fileExists(String path) async => _unsupported();
  @override
  Future<String> readFile(String path) async => _unsupported();
  @override
  Future<void> writeFile(String path, String content) async => _unsupported();
  @override
  Future<void> deleteFile(String path) async => _unsupported();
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
  String get executablePath => '';
  @override
  Future<LocalChannel> connect(String host, int port) async => _unsupported();
  @override
  Future<LocalServer> bind(String host, {int port = 0}) async => _unsupported();
  @override
  Future<Uri?> pickDirectory(
    BuildContext context, {
    String? initialPath,
  }) async => null;
  @override
  Future<void> setPermissions(String path, String mode) async {}
  @override
  Future<bool> openPath(String path) async => false;
  @override
  Future<bool> revealInFolder(String path) async => false;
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
  Future<void> downloadBytes(String name, Uint8List bytes) async {}
  @override
  void writeLine(String line) {}
  @override
  void exit(int code) => _unsupported();
}

PickerIO createDefaultPickerIO({
  bool Function()? isRemote,
  FolderPicker folderPicker = const NoopFolderPicker(),
  DirectoryPicker? directoryPicker,
}) => const NoopPickerIO();

IOService getIOService({
  required PickerIO picker,
  String settingsPrefix = 'app.settings.',
  LocalSettingsIO? localSettings,
}) => const StubIOService();
