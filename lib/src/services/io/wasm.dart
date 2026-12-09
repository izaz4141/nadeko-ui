import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as html;

import '../../interfaces/folder_picker.dart';
import '../../interfaces/local_channel.dart';
import 'base.dart';

class WasmIOService implements IOService {
  WasmIOService({
    required this.picker,
    required this.settingsPrefix,
    required this.localSettings,
  });

  final PickerIO picker;
  final String settingsPrefix;
  final LocalSettingsIO localSettings;

  Never _noFilesystem() => throw UnsupportedError(
    'Filesystem access is not supported in WASM. Use the app API service.',
  );

  @override
  String? getEnv(String env) => _noFilesystem();

  @override
  Future<String> getConfigDir() async => _noFilesystem();

  @override
  Future<String> getDownloadsDir() async => _noFilesystem();

  @override
  Future<String> getTempDir() async => _noFilesystem();

  @override
  Future<bool> fileExists(String path) async => _noFilesystem();

  @override
  Future<String> readFile(String path) async => _noFilesystem();

  @override
  Future<void> writeFile(String path, String content) async => _noFilesystem();

  @override
  Future<void> deleteFile(String path) async => _noFilesystem();

  @override
  Future<void> createDirectory(String path, {bool recursive = false}) async =>
      _noFilesystem();

  @override
  Future<bool> directoryExists(String path) async => _noFilesystem();

  @override
  Future<Uint8List> readFileBytes(String path) async => _noFilesystem();

  @override
  Future<void> writeFileBytes(String path, Uint8List bytes) async =>
      _noFilesystem();

  @override
  String get executablePath => '';

  @override
  Future<LocalChannel> connect(String host, int port) async => _noFilesystem();

  @override
  Future<LocalServer> bind(String host, {int port = 0}) async =>
      _noFilesystem();

  @override
  Future<Uri?> pickDirectory(
    BuildContext context, {
    String? initialPath,
  }) async {
    final path = await picker.pickDirectory(context, initialPath: initialPath);
    return path == null ? null : Uri.file(path);
  }

  @override
  Future<void> setPermissions(String path, String mode) async {}

  @override
  Future<bool> openPath(String path) async => false;

  @override
  Future<bool> revealInFolder(String path) async => false;

  @override
  Future<PickFileResult?> pickFile({List<String>? allowedExtensions}) =>
      picker.pickFile(allowedExtensions: allowedExtensions);

  @override
  Future<void> downloadBytes(String name, Uint8List bytes) async {
    final blob = html.Blob(
      [bytes.toJS].toJS,
      html.BlobPropertyBag(type: 'application/octet-stream'),
    );
    final url = html.URL.createObjectURL(blob);
    final anchor = html.HTMLAnchorElement()
      ..href = url
      ..download = name;
    html.document.body?.appendChild(anchor);
    anchor.click();
    anchor.remove();
    html.URL.revokeObjectURL(url);
  }

  @override
  String? getCookie(String name) {
    final rawCookies = html.window.document.cookie;
    if (rawCookies.isEmpty) return null;

    for (final cookie in rawCookies.split(';')) {
      final pair = cookie.split('=');
      if (pair.length == 2 && pair[0].trim() == name) return pair[1].trim();
    }
    return null;
  }

  @override
  void writeLine(String line) {
    // ignore: avoid_print
    print(line);
  }

  @override
  Future<Map<String, dynamic>> readLocalSettings() => localSettings.read();

  @override
  Future<bool> writeLocalSettings(Map<String, dynamic> values) =>
      localSettings.write(values);

  @override
  void exit(int code) {
    throw UnsupportedError('Cannot exit the process in WASM.');
  }
}

/// `localStorage`-backed settings with a configurable key prefix.
class BrowserLocalSettingsIO implements LocalSettingsIO {
  const BrowserLocalSettingsIO({required this.prefix});

  final String prefix;

  @override
  Future<Map<String, dynamic>> read() async {
    final result = <String, dynamic>{};
    try {
      final storage = html.window.localStorage;
      for (var i = 0; i < storage.length; i++) {
        final name = storage.key(i);
        if (name == null || !name.startsWith(prefix)) continue;
        final raw = storage.getItem(name);
        if (raw == null) continue;
        try {
          result[name.substring(prefix.length)] = jsonDecode(raw);
        } catch (_) {
          // One unreadable entry must not lose the rest.
        }
      }
    } catch (_) {
      return <String, dynamic>{};
    }
    return result;
  }

  @override
  Future<bool> write(Map<String, dynamic> values) async {
    if (values.isEmpty) return true;
    var failed = false;
    try {
      final storage = html.window.localStorage;
      for (final entry in values.entries) {
        try {
          storage.setItem('$prefix${entry.key}', jsonEncode(entry.value));
        } catch (_) {
          failed = true;
        }
      }
    } catch (_) {
      return false;
    }
    return !failed;
  }
}

/// `<input type="file">` picker.
///
/// Browsers have no portable directory chooser, so apps may provide one.
class BrowserFilePickerIO implements PickerIO {
  const BrowserFilePickerIO({this.directoryPicker});

  final DirectoryPicker? directoryPicker;

  @override
  Future<String?> pickDirectory(
    BuildContext context, {
    String? initialPath,
  }) async => directoryPicker?.call(context, initialPath);

  @override
  Future<PickFileResult?> pickFile({List<String>? allowedExtensions}) {
    final completer = Completer<PickFileResult?>();
    final input = html.HTMLInputElement();
    input.type = 'file';
    if (allowedExtensions != null) {
      input.accept = allowedExtensions.map((e) => '.$e').join(',');
    }
    input.onChange.listen((_) {
      final file = input.files?.item(0);
      if (file == null) {
        completer.complete(null);
        input.remove();
        return;
      }
      final reader = html.FileReader();
      reader.addEventListener(
        'load',
        ((html.Event event) {
          final dataUrl = reader.result.dartify() as String?;
          if (dataUrl == null) {
            completer.complete(null);
          } else {
            final comma = dataUrl.indexOf(',');
            final base64 = comma >= 0 ? dataUrl.substring(comma + 1) : dataUrl;
            completer.complete(
              PickFileResult(bytes: base64Decode(base64), name: file.name),
            );
          }
          input.remove();
        }).toJS,
      );
      reader.readAsDataURL(file);
    });
    input.click();
    return completer.future;
  }
}

PickerIO createDefaultPickerIO({
  bool Function()? isRemote,
  FolderPicker folderPicker = const NoopFolderPicker(),
  DirectoryPicker? directoryPicker,
}) => BrowserFilePickerIO(directoryPicker: directoryPicker);

IOService getIOService({
  required PickerIO picker,
  String settingsPrefix = 'app.settings.',
  LocalSettingsIO? localSettings,
}) => WasmIOService(
  picker: picker,
  settingsPrefix: settingsPrefix,
  localSettings:
      localSettings ?? BrowserLocalSettingsIO(prefix: settingsPrefix),
);
