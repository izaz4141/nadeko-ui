import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:window_manager/window_manager.dart';

import '../interfaces/log_sink.dart';
import '../interfaces/window_policy.dart';
import 'platform_service.dart';

export 'package:window_manager/window_manager.dart'
    show
        ListenerId,
        WindowEvent,
        WindowId,
        WindowMaximizedEvent,
        WindowRestoredEvent;

typedef WindowCloseRequestHandler = FutureOr<void> Function(WindowId id);

/// Window mechanics with the close decision delegated to a [WindowPolicy].
///
/// The package owns show/hide/focus/maximize; the app owns whether closing
/// retreats to the tray and what "really close" means.
class WindowService {
  WindowService({required this.policy, this.log});

  final WindowPolicy policy;
  final LogSink? log;

  final Map<WindowId, ListenerId> _listeners = {};
  final Map<WindowId, WindowCloseRequestHandler> _closeHandlers = {};

  static bool get _isSupported => !kIsWeb && PlatformService.isDesktop;

  Window? window({WindowId? id}) {
    if (!_isSupported) return null;

    final manager = WindowManager.instance;
    final target = id == null
        ? manager.getCurrent() ?? _soleWindow(manager)
        : manager.get(id);
    if (target != null) _attach(target);
    return target;
  }

  Window? _soleWindow(WindowManager manager) {
    final all = manager.getAll();
    return all.length == 1 ? all.single : null;
  }

  void _attach(Window window) {
    _listeners.putIfAbsent(window.id, () => window.addListener(_onWindowEvent));
  }

  void _onWindowEvent(WindowEvent event) {
    if (event is! WindowCloseRequestedEvent) return;

    final handler = _closeHandlers[event.windowId];
    if (handler == null) return;

    event.request.cancel();
    unawaited(Future.sync(() => handler(event.windowId)));
  }

  Future<void> _handleWindowCloseRequest(WindowId id) async {
    if (policy.retreatToTray) {
      hide(id: id);
    } else {
      await policy.onCloseRequested();
    }
  }

  Future<void> initWindow({
    WindowId? id,
    required FutureOr<void> Function() onReady,
  }) async {
    if (!_isSupported) return;

    if (window(id: id) == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        _applyInitialOptions(id: id);
        await onReady();
      });
      return;
    }

    _applyInitialOptions(id: id);
    await onReady();
  }

  void _applyInitialOptions({WindowId? id}) {
    final target = window(id: id);
    if (target == null) return;

    _closeHandlers[target.id] = _handleWindowCloseRequest;
    target.titleBarStyle = TitleBarStyle.hidden;
    target.isWindowControlButtonsVisible = false;
    target.setSize(const Size(975, 570).toNative(), false);
    target.center();
  }

  void show({WindowId? id}) => window(id: id)?.show();

  void hide({WindowId? id}) => window(id: id)?.hide();

  void restore({WindowId? id}) => window(id: id)?.restore();

  void focus({WindowId? id}) => window(id: id)?.focus();

  void focusWindow({WindowId? id}) {
    final target = window(id: id);
    if (target == null) return;

    try {
      target.show();
      target.restore();
      target.focus();
      target.isAlwaysOnTop = true;
      target.isAlwaysOnTop = false;
    } catch (e) {
      log?.call('Failed to focus window: $e', LogLevel.error);
    }
  }

  void minimize({WindowId? id}) => window(id: id)?.minimize();

  void maximize({WindowId? id}) => window(id: id)?.maximize();

  void unmaximize({WindowId? id}) => window(id: id)?.unmaximize();

  void startDragging({WindowId? id}) => window(id: id)?.startDragging();

  void setAlwaysOnTop(bool value, {WindowId? id}) {
    final target = window(id: id);
    if (target != null) target.isAlwaysOnTop = value;
  }

  ListenerId? addListener(
    FutureOr<void> Function(WindowEvent event) listener, {
    WindowId? id,
  }) {
    return window(id: id)?.addListener(listener);
  }

  bool removeListener(ListenerId listenerId, {WindowId? id}) {
    return window(id: id)?.removeListener(listenerId) ?? false;
  }

  bool close({WindowId? id, bool force = false}) {
    final target = window(id: id);
    if (target == null || !Window.isCloseSupported()) return false;
    if (!force) return target.close();

    final listenerId = _listeners.remove(target.id);
    if (listenerId != null) target.removeListener(listenerId);

    final closed = target.close();
    if (!closed && listenerId != null) {
      _listeners[target.id] = target.addListener(_onWindowEvent);
    }
    return closed;
  }

  void forceClose({WindowId? id}) {
    close(id: id, force: true);
  }
}
