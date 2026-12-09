import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../interfaces/local_channel.dart';

class PickFileResult {
  const PickFileResult({this.name, this.bytes, this.path});

  final String? name;
  final Uint8List? bytes;
  final String? path;
}

/// Selects a directory for a browser-based picker.
typedef DirectoryPicker = Future<String?> Function(
  BuildContext context,
  String? initialPath,
);

String directoryPathFromUri(Uri uri) =>
    uri.scheme == 'file' ? uri.toFilePath() : uri.toString();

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

/// Every platform capability the package needs, behind one seam.
///
/// Paths and names are app policy: consumers combine [getConfigDir] with their
/// own layout instead of relying on app-specific helpers.
abstract class IOService {
  Future<String> getConfigDir();
  Future<String> getDownloadsDir();
  Future<String> getTempDir();

  Future<bool> fileExists(String path);
  Future<String> readFile(String path);
  Future<void> writeFile(String path, String content);
  Future<void> deleteFile(String path);
  Future<bool> directoryExists(String path);
  Future<void> createDirectory(String path, {bool recursive = false});
  Future<Uint8List> readFileBytes(String path);
  Future<void> writeFileBytes(String path, Uint8List bytes);

  /// Absolute path of the running executable.
  String get executablePath;

  String? getEnv(String env);
  void writeLine(String line);
  void exit(int code);
  Future<void> setPermissions(String path, String mode);

  /// Opens [path] with the platform's default handler.
  Future<bool> openPath(String path);

  /// Shows [path] in the platform file manager.
  Future<bool> revealInFolder(String path);

  /// Opens a one-shot connection to [host]:[port].
  Future<LocalChannel> connect(String host, int port);

  /// Listens on [host] and an ephemeral port unless one is given.
  Future<LocalServer> bind(String host, {int port = 0});

  Future<Uri?> pickDirectory(BuildContext context, {String? initialPath});
  Future<PickFileResult?> pickFile({List<String>? allowedExtensions});

  Future<Map<String, dynamic>> readLocalSettings();
  Future<bool> writeLocalSettings(Map<String, dynamic> values);
  String? getCookie(String name);
  Future<void> downloadBytes(String name, Uint8List bytes);
}
