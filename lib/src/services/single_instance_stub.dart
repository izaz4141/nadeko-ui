import '../interfaces/local_channel.dart';

class UnsupportedLocalChannelIO implements LocalChannelIO {
  const UnsupportedLocalChannelIO();

  Never _unsupported() =>
      throw UnsupportedError('Single instance is not supported here.');

  @override
  Future<LocalChannel> connect(int port) async => _unsupported();

  @override
  Future<LocalServer> bind() async => _unsupported();

  @override
  Future<bool> lockExists(String path) async => false;

  @override
  Future<String> readLock(String path) async => _unsupported();

  @override
  Future<void> writeLock(String path, String content) async {}

  @override
  Future<void> deleteLock(String path) async {}

  @override
  void exitProcess(int code) => _unsupported();
}

LocalChannelIO createLocalChannelIO() => const UnsupportedLocalChannelIO();

Future<String> defaultLockPath(String fileName) async => fileName;
