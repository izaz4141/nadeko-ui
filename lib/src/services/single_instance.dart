import 'dart:convert';

import '../interfaces/local_channel.dart';
import '../interfaces/log_sink.dart';
import 'io/io_service.dart';

/// Sent when a second instance has nothing to hand over.
const String focusCommand = 'focus';

/// The host the single-instance protocol listens on.
const String _singleInstanceHost = '127.0.0.1';

/// What a second instance sends over the socket.
String encodeRequest(List<String> targets) {
  if (targets.isEmpty) return focusCommand;
  return jsonEncode({'cmd': 'open', 'paths': targets});
}

/// Recovers the file list from a request, or an empty list if it is not one.
List<String> decodeTargets(String message) {
  try {
    final decoded = jsonDecode(message);
    if (decoded is! Map) return const [];
    if (decoded['cmd'] != 'open') return const [];
    final paths = decoded['paths'];
    if (paths is! List) return const [];
    return [
      for (final path in paths)
        if (path is String) path,
    ];
  } catch (_) {
    return const [];
  }
}

/// Resolves [fileName] inside the service's config directory.
Future<String> defaultLockPath(IOService io, String fileName) async =>
    '${await io.getConfigDir()}/$fileName';

/// Keeps the app to one running process.
///
/// The package owns the lock file and the loopback protocol; the app supplies
/// the [IOService] and the lock path so the same logic runs on every target.
class SingleInstance {
  SingleInstance({required this.io, required this.lockPath, this.log});

  final IOService io;
  final Future<String> Function() lockPath;
  final LogSink? log;

  LocalServer? _server;

  /// Initializes the single-instance mechanism.
  ///
  /// If another instance is already running, forwards [startupTargets] to it
  /// and exits. Otherwise listens for later instances: [onFocus] runs when one
  /// asks to come forward, [onOpenTargets] when one hands over files.
  Future<void> init(
    void Function() onFocus,
    void Function(List<String> targets) onOpenTargets, {
    List<String> startupTargets = const [],
  }) async {
    final path = await lockPath();

    if (await io.fileExists(path)) {
      try {
        final port = int.parse((await io.readFile(path)).trim());
        final channel = await io.connect(_singleInstanceHost, port);
        await channel.send(encodeRequest(startupTargets));
        io.exit(0);
        return;
      } catch (_) {
        // A stale lock file: take over as the main instance.
      }
    }

    final server = await io.bind(_singleInstanceHost);
    _server = server;
    await io.writeFile(path, '${server.port}');
    server.messages.listen(
      (String message) => _handleRequest(message, onFocus, onOpenTargets),
    );
  }

  void _handleRequest(
    String request,
    void Function() onFocus,
    void Function(List<String> targets) onOpenTargets,
  ) {
    final message = request.trim();
    if (message.isEmpty) return;

    if (message == focusCommand) {
      onFocus();
      return;
    }

    final targets = decodeTargets(message);
    if (targets.isEmpty) {
      log?.call(
        'Ignoring unrecognised single instance request: $message',
        LogLevel.warning,
      );
      return;
    }

    // Opening a file should also bring the window forward, which is what the
    // user asked for by double clicking it.
    onFocus();
    onOpenTargets(targets);
  }

  Future<void> dispose() async {
    try {
      await _server?.close();
      _server = null;
      await io.deleteFile(await lockPath());
    } catch (_) {
      // Best-effort cleanup during shutdown.
    }
  }
}
