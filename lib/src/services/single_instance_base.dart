import 'dart:convert';

import '../interfaces/local_channel.dart';
import '../interfaces/log_sink.dart';

/// Sent when a second instance has nothing to hand over.
const String focusCommand = 'focus';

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

/// Keeps the app to one running process.
///
/// The package owns the lock file, the loopback protocol, and the message
/// codec; the app supplies the transport and the lock path so the same logic
/// runs on desktop and in tests.
class SingleInstance {
  SingleInstance({required this.io, required this.lockPath, this.log});

  final LocalChannelIO io;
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

    if (await io.lockExists(path)) {
      try {
        final port = int.parse((await io.readLock(path)).trim());
        final channel = await io.connect(port);
        await channel.send(encodeRequest(startupTargets));
        io.exitProcess(0);
        return;
      } catch (_) {
        // A stale lock file: take over as the main instance.
      }
    }

    final server = await io.bind();
    _server = server;
    await io.writeLock(path, '${server.port}');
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
      await io.deleteLock(await lockPath());
    } catch (_) {
      // Best-effort cleanup during shutdown.
    }
  }
}
