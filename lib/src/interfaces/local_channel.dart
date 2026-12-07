import 'dart:async';

/// A one-shot loopback connection that hands a message to the listener.
abstract interface class LocalChannel {
  Future<void> send(String message);
}

/// The loopback server that receives messages from later instances.
abstract interface class LocalServer {
  int get port;
  Stream<String> get messages;
  Future<void> close();
}

/// Transport and lock-file seam for the single-instance protocol.
abstract interface class LocalChannelIO {
  Future<LocalChannel> connect(int port);
  Future<LocalServer> bind();

  Future<bool> lockExists(String path);
  Future<String> readLock(String path);
  Future<void> writeLock(String path, String content);
  Future<void> deleteLock(String path);

  void exitProcess(int code);
}
