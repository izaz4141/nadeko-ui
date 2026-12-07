import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

class PickFileResult {
  const PickFileResult({this.name, this.bytes, this.path});

  final String? name;
  final Uint8List? bytes;
  final String? path;
}

String directoryPathFromUri(Uri uri) =>
    uri.scheme == 'file' ? uri.toFilePath() : uri.toString();

/// Platform-specific inputs that differ per app.
class IOServiceConfig {
  const IOServiceConfig({
    required this.databaseFileName,
    this.dataSubdir = 'data',
    this.torrentDirName = 'torrent_data',
    this.settingsPrefix = 'app.settings.',
  });

  /// File name of the app database inside the data directory.
  final String databaseFileName;

  /// Subdirectory under the config dir that holds the DB and torrent state.
  final String dataSubdir;

  /// Directory name used for torrent resume data.
  final String torrentDirName;

  /// Browser local-storage prefix used by the web build.
  final String settingsPrefix;

  String databasePath(String configDir) =>
      '$configDir/$dataSubdir/$databaseFileName';

  String torrentPersistencePath(String configDir) =>
      '$configDir/$dataSubdir/$torrentDirName';
}

/// Folder/file picker seam.
abstract interface class PickerIO {
  Future<String?> pickDirectory(BuildContext context, {String? initialPath});

  Future<PickFileResult?> pickFile({List<String>? allowedExtensions});
}

/// Device-local settings seam (browser local storage on web).
abstract interface class LocalSettingsIO {
  Future<Map<String, dynamic>> read();
  Future<bool> write(Map<String, dynamic> values);
}

class NoopLocalSettingsIO implements LocalSettingsIO {
  const NoopLocalSettingsIO();

  @override
  Future<Map<String, dynamic>> read() async => <String, dynamic>{};

  @override
  Future<bool> write(Map<String, dynamic> values) async => false;
}

class NoopPickerIO implements PickerIO {
  const NoopPickerIO();

  @override
  Future<String?> pickDirectory(
    BuildContext context, {
    String? initialPath,
  }) async => null;

  @override
  Future<PickFileResult?> pickFile({List<String>? allowedExtensions}) async =>
      null;
}

abstract class IOService {
  Future<String> getConfigDir();
  Future<String> getDownloadsDir();
  Future<String> getDatabasePath();
  Future<String> getTorrentPersistencePath();
  Future<bool> fileExists(String path);
  Future<String> readFile(String path);
  Future<void> writeFile(String path, String content);
  Future<void> createDirectory(String path, {bool recursive = false});
  Future<bool> directoryExists(String path);
  Future<Uint8List> readFileBytes(String path);
  Future<void> writeFileBytes(String path, Uint8List bytes);
  Future<Uri?> pickDirectory(BuildContext context, {String? initialPath});
  Future<void> setPermissions(String path, String mode);
  String? getCookie(String name);
  String? getEnv(String env);
  Future<PickFileResult?> pickFile({List<String>? allowedExtensions});
  Future<Map<String, dynamic>> readLocalSettings();
  Future<bool> writeLocalSettings(Map<String, dynamic> values);
  Future<String> getTempDir();
  Future<void> downloadBytes(String name, Uint8List bytes);
  void writeLine(String line);
  void exit(int code);
}
