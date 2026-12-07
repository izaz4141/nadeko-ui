# nadeko-ui

Shared Flutter widgets and portable services for Nadeko apps.

The package owns **mechanism**; each app owns **policy**. There are no pages, no
app shell, no `rinf` bindings, and no imports from an app.

## What is here

| Area | Exports |
| --- | --- |
| Theme | `AppTheme` |
| Widgets | `SectionHeader`, `ListTextField`, `AccountSwitcher`, `AppSnackBar`, `PermissionDialog`, `WindowControls` |
| Platform | `PlatformService` + `HostResolver` |
| Logging | `AppLogger`, `LogService`, `LogSink` |
| IO | `IOService`, `IOServiceConfig`, `PickerIO`, `LocalSettingsIO` |
| Desktop | `WindowService`, `WindowPolicy`, `TrayService`, `TrayConfig`, `AppLifecycle` |
| Process | `SingleInstance`, `LocalChannelIO`, CLI parsing, file associations |
| Updates | `Updater`, `UpdateBackend`, `VersionInfo` |

## Usage

```yaml
dependencies:
  nadeko_ui:
    path: ../nadeko-ui
```

```dart
import 'package:nadeko_ui/nadeko_ui.dart';

void main() {
  final policy = CloseWindowPolicy(() async {
    await lifecycle.closeApp();
  });

  final windows = WindowService(policy: policy);
  final tray = TrayService(config: myTrayConfig);
  final lifecycle = AppLifecycle(
    tray: tray,
    flushPendingSaves: settings.flushPendingSaves,
    forceCloseWindow: windows.forceClose,
    disposeSingleInstance: singleInstance.dispose,
  );
}
```

## Policy seams

The app supplies everything that differs between products:

- `HostResolver` — how to read the configured server host.
- `WindowPolicy` — retreat to tray vs close, and what closing means.
- `TrayConfig` — icon assets, tooltip, and menu actions.
- `FileTypeRegistry` — extensions, description, and ProgId.
- `UpdateBackend` — where releases come from and how to install them.
- `LogSink` — where formatted log lines go.
- `LocalChannelIO` — the single-instance transport and lock storage.
- `IOServiceConfig` — database file name and settings prefix.

## Development

```sh
fvm flutter pub get
fvm flutter analyze
fvm flutter test
fvm dart format -o none --set-exit-if-changed lib test
```
