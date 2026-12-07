import 'tray_service.dart';

/// The ordered shutdown sequence, with every step supplied by the app.
///
/// The ordering is the shared mechanic: flush pending state, remove OS
/// integrations, then close the window. What each step does stays app-side.
class AppLifecycle {
  AppLifecycle({
    required this.flushPendingSaves,
    required this.forceCloseWindow,
    this.tray,
    this.disposeSingleInstance,
  });

  final Future<void> Function() flushPendingSaves;
  final Future<void> Function() forceCloseWindow;
  final TrayService? tray;
  final Future<void> Function()? disposeSingleInstance;

  Future<void> initTray() => tray?.init() ?? Future<void>.value();

  Future<void> removeTray() => tray?.dispose() ?? Future<void>.value();

  Future<void> cleanupIntegrations() async {
    await disposeSingleInstance?.call();
    await removeTray();
  }

  Future<void> closeApp() async {
    await flushPendingSaves();
    await cleanupIntegrations();
    await forceCloseWindow();
  }
}
