import '../../interfaces/file_type_registry.dart';
import '../../interfaces/log_sink.dart';
import 'base.dart';

FileAssociationService getFileAssociationService({
  required FileTypeRegistry registry,
  LogSink? log,
}) => throw UnsupportedError('Cannot create FileAssociationService');
