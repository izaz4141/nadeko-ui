import '../../interfaces/file_type_registry.dart';
import '../../interfaces/log_sink.dart';
import '../io/io_service.dart';
import 'base.dart';
import 'stub.dart'
    if (dart.library.io) 'native.dart'
    if (dart.library.js_interop) 'wasm.dart';

export 'base.dart';

class FileAssociationServiceFactory {
  static FileAssociationService create({
    required FileTypeRegistry registry,
    required IOService io,
    LogSink? log,
  }) => getFileAssociationService(registry: registry, io: io, log: log);
}
