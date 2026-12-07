import 'dart:async';

/// One entry in the tray context menu.
class TrayAction {
  const TrayAction({
    required this.id,
    required this.label,
    required this.onSelected,
  });

  final String id;
  final String label;
  final FutureOr<void> Function() onSelected;
}

/// Everything the tray needs that differs per app.
class TrayConfig {
  const TrayConfig({
    required this.appId,
    required this.tooltip,
    required this.iconWindows,
    required this.iconOther,
    required this.actions,
    this.onIconClicked,
  });

  /// Stable identifier, e.g. `id.example.app`.
  final String appId;
  final String tooltip;

  /// `.ico` asset used on Windows.
  final String iconWindows;

  /// `.png`/`.svg` asset used elsewhere.
  final String iconOther;

  final List<TrayAction> actions;

  /// What a left click on the icon does. Defaults to doing nothing.
  final FutureOr<void> Function()? onIconClicked;
}
