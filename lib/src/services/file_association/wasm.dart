import '../../interfaces/file_type_registry.dart';
import '../../interfaces/log_sink.dart';
import 'base.dart';

/// Dart has no file association concept on the web, and no way to reach the
/// host to register one.
FileAssociationService getFileAssociationService({
  required FileTypeRegistry registry,
  LogSink? log,
}) => throw UnsupportedError('Cannot create FileAssociationService');
