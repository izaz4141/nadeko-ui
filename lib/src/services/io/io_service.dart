import '../../interfaces/folder_picker.dart';
import 'base.dart';
import 'stub.dart'
    if (dart.library.io) 'native.dart'
    if (dart.library.js_interop) 'wasm.dart'
    as platform;

export 'base.dart';

IOService createIOService({
  required PickerIO picker,
  String settingsPrefix = 'app.settings.',
  LocalSettingsIO? localSettings,
}) => platform.getIOService(
  picker: picker,
  settingsPrefix: settingsPrefix,
  localSettings: localSettings,
);

/// Builds the platform picker with app-supplied policy.
PickerIO createDefaultPickerIO({
  bool Function()? isRemote,
  FolderPicker folderPicker = const NoopFolderPicker(),
  DirectoryPicker? directoryPicker,
}) => platform.createDefaultPickerIO(
  isRemote: isRemote,
  folderPicker: folderPicker,
  directoryPicker: directoryPicker,
);
