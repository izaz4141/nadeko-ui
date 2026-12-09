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
