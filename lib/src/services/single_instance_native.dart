import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../interfaces/local_channel.dart';

/// Socket-backed [LocalChannelIO] for desktop and mobile.
class SocketLocalChannelIO implements LocalChannelIO {
  const SocketLocalChannelIO();

  @override
  Future<LocalChannel> connect(int port) async {
    final socket = await Socket.connect(InternetAddress.loopbackIPv4, port);
    return _SocketChannel(socket);
  }

  @override
  Future<LocalServer> bind() async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    return _SocketServer(server);
  }

  @override
  Future<bool> lockExists(String path) => File(path).exists();

  @override
  Future<String> readLock(String path) => File(path).readAsString();

  @override
  Future<void> writeLock(String path, String content) async {
    await File(path).parent.create(recursive: true);
    await File(path).writeAsString(content, flush: true);
  }

  @override
  Future<void> deleteLock(String path) async {
    final file = File(path);
    if (await file.exists()) await file.delete();
  }

  @override
  void exitProcess(int code) => exit(code);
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

LocalChannelIO createLocalChannelIO() => const SocketLocalChannelIO();

/// Resolves the lock file the app named into its support directory.
Future<String> defaultLockPath(String fileName) async {
  final dir = await getApplicationSupportDirectory();
  return '${dir.path}/$fileName';
}
