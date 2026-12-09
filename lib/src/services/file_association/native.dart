import 'package:win32_registry/win32_registry.dart';

import '../../interfaces/file_type_registry.dart';
import '../../interfaces/log_sink.dart';
import '../io/io_service.dart';
import '../platform_service.dart';
import 'base.dart';

/// Offers the running build to Windows as a handler for the registered types.
///
/// The formats go into the *Open with* list only, so a handler the user already
/// had is left alone. Nothing here writes a default value under
/// `Software\Classes\.mp3`, and `UserChoice` is hash protected anyway, so the
/// user always picks the app themselves.
class _FileAssociationNative implements FileAssociationService {
  _FileAssociationNative({required this.registry, required this.io, this.log});

  final FileTypeRegistry registry;
  final IOService io;
  final LogSink? log;

  static const String _commandSuffix = r'\shell\open\command';

  String get _progIdPath => 'Software\\Classes\\${registry.progId}';
  String get _commandPath => '$_progIdPath$_commandSuffix';

  List<String> get _openWithPaths => [
    for (final ext in registry.extensions)
      'Software\\Classes\\.$ext\\OpenWithProgids',
  ];

  @override
  bool isRegistered() {
    // Linux and macOS register through their desktop entry and Info.plist
    // instead, so there is nothing this process can check or change there.
    if (PlatformService.isLinux || PlatformService.isMacOS) return true;

    if (!PlatformService.isWindows) return false;

    final command = _command();
    try {
      if (_readDefault(_commandPath) != command) return false;
      return _openWithPaths.every(
        (path) => _readValue(path, registry.progId) == '',
      );
    } catch (e) {
      _log('File association lookup failed: $e', LogLevel.error);
      return false;
    }
  }

  @override
  Future<void> register() async {
    if (PlatformService.isLinux || PlatformService.isMacOS) return;
    if (!PlatformService.isWindows) return;
    try {
      final command = _command();
      final exe = io.executablePath;
      _registerProgId(exe, command);
      _registerOpenWith();
    } catch (e, s) {
      _log('Failed to register file association: $e\n$s', LogLevel.error);
      rethrow;
    }

    if (!isRegistered()) {
      _log('File association did not take effect', LogLevel.error);
    }
  }

  void _log(String message, LogLevel level) => log?.call(message, level);

  String _command() => '"${io.executablePath}" "%1"';

  String? _readDefault(String path) => _readValue(path, '');

  String? _readValue(String path, String name) {
    final key = CURRENT_USER.open(
      path,
      config: const RegistryOpenConfig(access: RegistryAccess.read),
    );
    try {
      return (key.getValue(name) as StringValue?)?.value;
    } finally {
      key.close();
    }
  }

  // `create` is not implied by calling `create()`: supplying a config drops
  // that method's own default, and a config without it opens rather than
  // creates, which fails on the first run when the key does not exist yet.
  RegistryKey _create(String path) => CURRENT_USER.create(
    path,
    config: const RegistryOpenConfig(
      access: RegistryAccess.readWrite,
      create: true,
    ),
  );

  void _write(String path, Map<String, RegistryValue> values) {
    final key = _create(path);
    try {
      for (final entry in values.entries) {
        key.setValue(entry.key, entry.value);
      }
    } finally {
      key.close();
    }
  }

  /// Registers through a ProgId of our own, so the extension keys only gain an
  /// `OpenWithProgids` entry and keep whatever default they had.
  void _registerProgId(String exe, String command) {
    _write(_progIdPath, {
      // The empty name is the key's default value.
      '': StringValue(registry.description),
      'FriendlyTypeName': StringValue(registry.description),
      'Extensions': MultiStringValue([
        for (final ext in registry.extensions) '.$ext',
      ]),
      'Icon': StringValue('$exe,0'),
    });

    _write(_commandPath, {'': StringValue(command)});
  }

  void _registerOpenWith() {
    for (final path in _openWithPaths) {
      // An empty value is how Windows records "this ProgId can open this type".
      _write(path, {registry.progId: const StringValue('')});
    }
  }
}

FileAssociationService getFileAssociationService({
  required FileTypeRegistry registry,
  required IOService io,
  LogSink? log,
}) => _FileAssociationNative(registry: registry, io: io, log: log);
