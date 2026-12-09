import 'dart:convert';
import 'dart:io';
// Prefixed so `exit` can reach `dart:io` without calling itself.
import 'dart:io' as io;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:open_filex/open_filex.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:synchronized/synchronized.dart';

import '../../interfaces/folder_picker.dart';
import '../../interfaces/local_channel.dart';
import 'base.dart';

/// File-system implementation for desktop and mobile.
class NativeIOService implements IOService {
  NativeIOService({
    required this.picker,
    this.localSettings = const NoopLocalSettingsIO(),
  });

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
  Future<String> getTempDir() async => (await getTemporaryDirectory()).path;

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
  Future<void> deleteFile(String path) async {
    final file = File(path);
    if (await file.exists()) await file.delete();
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
  String get executablePath => Platform.resolvedExecutable;

  @override
  Future<LocalChannel> connect(String host, int port) async {
    final socket = await Socket.connect(host, port);
    return _SocketChannel(socket);
  }

  @override
  Future<LocalServer> bind(String host, {int port = 0}) async {
    final server = await ServerSocket.bind(host, port);
    return _SocketServer(server);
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
  Future<bool> openPath(String path) async {
    try {
      if (Platform.isAndroid || Platform.isIOS) {
        final result = await OpenFilex.open(path);
        return result.type == ResultType.done;
      }
      if (Platform.isWindows) {
        await Process.run('cmd', ['/c', 'start', '', path]);
      } else if (Platform.isMacOS) {
        await Process.run('open', [path]);
      } else {
        await Process.run('xdg-open', [path]);
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> revealInFolder(String path) async {
    try {
      if (Platform.isWindows) {
        await Process.run('explorer', ['/select,', path]);
        return true;
      }
      if (Platform.isMacOS) {
        await Process.run('open', ['-R', path]);
        return true;
      }
      if (Platform.isLinux) {
        await Process.run('xdg-open', [File(path).parent.path]);
        return true;
      }
      final result = await OpenFilex.open(File(path).parent.path);
      return result.type == ResultType.done;
    } catch (_) {
      return false;
    }
  }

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

class _SocketChannel implements LocalChannel {
  _SocketChannel(this._socket);

  final Socket _socket;

  @override
  Future<void> send(String message) async {
    _socket.write(message);
    await _socket.flush();
    await _socket.close();
  }
}

class _SocketServer implements LocalServer {
  _SocketServer(this._server);

  final ServerSocket _server;

  @override
  int get port => _server.port;

  @override
  Stream<String> get messages => _server.asyncMap(_readAll);

  Future<String> _readAll(Socket socket) async {
    final buffer = StringBuffer();
    await for (final data in socket) {
      buffer.write(utf8.decode(data, allowMalformed: true));
    }
    return buffer.toString();
  }

  @override
  Future<void> close() => _server.close();
}

PickerIO createDefaultPickerIO({
  bool Function()? isRemote,
  FolderPicker folderPicker = const NoopFolderPicker(),
  DirectoryPicker? directoryPicker,
}) =>
    FilePickerIO(isRemote: isRemote ?? () => false, folderPicker: folderPicker);

IOService getIOService({
  required PickerIO picker,
  String settingsPrefix = 'app.settings.',
  LocalSettingsIO? localSettings,
}) => NativeIOService(
  picker: picker,
  localSettings: localSettings ?? const NoopLocalSettingsIO(),
);
