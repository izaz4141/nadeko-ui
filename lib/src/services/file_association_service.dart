import '../interfaces/file_type_registry.dart';
import '../interfaces/log_sink.dart';
import 'file_association/base.dart';
import 'file_association/stub.dart'
    if (dart.library.io) 'file_association/native.dart'
    if (dart.library.js_interop) 'file_association/wasm.dart';

export 'file_association/base.dart';

class FileAssociationServiceFactory {
  static FileAssociationService create({
    required FileTypeRegistry registry,
    LogSink? log,
  }) => getFileAssociationService(registry: registry, log: log);
}
