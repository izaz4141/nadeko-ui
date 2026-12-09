import 'package:flutter/foundation.dart';
import 'package:tray_manager/tray_manager.dart';

import '../interfaces/log_sink.dart';
import '../interfaces/tray_config.dart';
import 'platform_service.dart';

export '../interfaces/tray_config.dart';

/// Builds and owns the system tray from an app-supplied [TrayConfig].
class TrayService {
  TrayService({required this.config, this.log});

  final TrayConfig config;
  final LogSink? log;

  TrayIcon? _icon;
  Menu? _menu;

  Future<void> init() async {
    if (kIsWeb || _icon != null) return;

    final icon = TrayIcon.createWithIdentifier(config.appId);
    if (icon == null) return;
    _icon = icon;

    final image = ImageAsset.fromAsset(
      PlatformService.isWindows ? config.iconWindows : config.iconOther,
    );
    if (image != null) {
      icon.icon = image;
    }

    icon.setTooltip(config.tooltip);

    final menu = Menu.create();
    if (menu != null) {
      for (final action in config.actions) {
        final item = MenuItem.createWithLabelAndType(
          action.label,
          MenuItemType.normal,
        );
        if (item == null) continue;
        item.addListener((event) async {
          if (event is MenuItemClickedEvent) await action.onSelected();
        });
        menu.addItem(item);
      }
      icon.setContextMenu(menu);
      _menu = menu;
    }

    icon.setContextMenuTrigger(ContextMenuTrigger.rightClicked);
    icon.addListener((event) {
      if (event is TrayIconClickedEvent) {
        final onClick = config.onIconClicked;
        if (onClick != null) onClick();
      }
    });
    icon.setVisible(true);
  }

  Future<void> dispose() async {
    if (kIsWeb) return;
    try {
      _icon?.dispose();
      _menu?.dispose();
    } catch (e) {
      log?.call('Failed to dispose tray: $e', LogLevel.warning);
    }
    _icon = null;
    _menu = null;
  }
}
