import 'dart:async';
import 'dart:io';
// Prefixed so `exit` can reach `dart:io` without calling itself.
import 'dart:io' as io;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:synchronized/synchronized.dart';

import '../../interfaces/folder_picker.dart';
import 'io_service_base.dart';

/// File-system implementation for desktop and mobile.
class NativeIOService implements IOService {
  NativeIOService({
    required this.config,
    required this.picker,
    this.localSettings = const NoopLocalSettingsIO(),
  });

  final IOServiceConfig config;
  final PickerIO picker;
  final LocalSettingsIO localSettings;

  final Map<String, Lock> _fileLocks = {};

  Lock _getLock(String path) =>
      _fileLocks.putIfAbsent(path, () => Lock(reentrant: true));

  @override
  String? getEnv(String env) {
    final value = Platform.environment[env];
    return value == null || value.isEmpty ? null : value;
  }

  @override
  Future<String> getConfigDir() async {
    final dir = await getApplicationSupportDirectory();
    return dir.path;
  }

  @override
  Future<String> getDownloadsDir() async {
    final downloads = await getDownloadsDirectory();
    return downloads?.path ?? '';
  }

  @override
  Future<String> getDatabasePath() async =>
      config.databasePath(await getConfigDir());

  @override
  Future<String> getTorrentPersistencePath() async =>
      config.torrentPersistencePath(await getConfigDir());

  @override
  Future<bool> fileExists(String path) => File(path).exists();

  @override
  Future<String> readFile(String path) =>
      _getLock(path).synchronized(() => File(path).readAsString());

  @override
  Future<void> writeFile(String path, String content) async {
    await File(path).parent.create(recursive: true);
    await _getLock(path).synchronized(() => File(path).writeAsString(content));
  }

  @override
  Future<void> createDirectory(String path, {bool recursive = false}) =>
      Directory(path).create(recursive: recursive);

  @override
  Future<bool> directoryExists(String path) => Directory(path).exists();

  @override
  Future<Uint8List> readFileBytes(String path) =>
      _getLock(path).synchronized(() => File(path).readAsBytes());

  @override
  Future<void> writeFileBytes(String path, Uint8List bytes) async {
    await File(path).parent.create(recursive: true);
    await _getLock(path).synchronized(() => File(path).writeAsBytes(bytes));
  }

  @override
  Future<Uri?> pickDirectory(
    BuildContext context, {
    String? initialPath,
  }) async {
    final path = await picker.pickDirectory(context, initialPath: initialPath);
    return path == null ? null : Uri.file(path);
  }

  @override
  Future<PickFileResult?> pickFile({List<String>? allowedExtensions}) =>
      picker.pickFile(allowedExtensions: allowedExtensions);

  @override
  Future<void> setPermissions(String path, String mode) async {
    if (!Platform.isLinux) return;
    await Process.run('chmod', [mode, path]);
  }

  @override
  Future<String> getTempDir() async => (await getTemporaryDirectory()).path;

  @override
  Future<void> downloadBytes(String name, Uint8List bytes) async {}

  @override
  Future<Map<String, dynamic>> readLocalSettings() => localSettings.read();

  @override
  Future<bool> writeLocalSettings(Map<String, dynamic> values) =>
      localSettings.write(values);

  @override
  void writeLine(String line) => stdout.writeln(line);

  @override
  void exit(int code) => io.exit(code);

  @override
  String? getCookie(String name) {
    throw UnsupportedError('There is no cookie in the native app.');
  }
}

/// Picker that uses `file_picker`, falling back to the app's folder dialog
/// when the configured host is remote.
class FilePickerIO implements PickerIO {
  const FilePickerIO({
    required this.isRemote,
    this.folderPicker = const NoopFolderPicker(),
  });

  final bool Function() isRemote;
  final FolderPicker folderPicker;

  @override
  Future<String?> pickDirectory(
    BuildContext context, {
    String? initialPath,
  }) async {
    if (isRemote()) return folderPicker.pick(context, startPath: initialPath);
    final uri = await FilePicker.pickDirectory(initialDirectory: initialPath);
    return uri?.toFilePath();
  }

  @override
  Future<PickFileResult?> pickFile({List<String>? allowedExtensions}) async {
    final file = await FilePicker.pickFile(
      type: allowedExtensions == null ? FileType.any : FileType.custom,
      allowedExtensions: allowedExtensions,
    );
    if (file == null) return null;
    return PickFileResult(
      path: file.path,
      bytes: await File(file.path!).readAsBytes(),
      name: file.name,
    );
  }
}

IOService getIOService({
  required IOServiceConfig config,
  required PickerIO picker,
  LocalSettingsIO? localSettings,
}) => NativeIOService(
  config: config,
  picker: picker,
  localSettings: localSettings ?? const NoopLocalSettingsIO(),
);
