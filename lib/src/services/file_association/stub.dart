import '../../interfaces/file_type_registry.dart';
import '../../interfaces/log_sink.dart';
import '../io/io_service.dart';
import 'base.dart';

FileAssociationService getFileAssociationService({
  required FileTypeRegistry registry,
  required IOService io,
  LogSink? log,
}) => throw UnsupportedError('Cannot create FileAssociationService');
