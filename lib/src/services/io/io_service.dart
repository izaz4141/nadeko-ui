import 'io_service_base.dart';
import 'io_service_stub.dart'
    if (dart.library.io) 'io_service_native.dart'
    if (dart.library.js_interop) 'io_service_wasm.dart';

export 'io_service_base.dart';

IOService createIOService({
  required IOServiceConfig config,
  required PickerIO picker,
  LocalSettingsIO? localSettings,
}) =>
    getIOService(config: config, picker: picker, localSettings: localSettings);
