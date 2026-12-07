import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

enum SnackType { success, error, info }

/// Top-floating snack inserted into the root overlay.
class AppSnackBar {
  AppSnackBar._();

  /// Extra bottom space reserved by the app, e.g. for a mini player.
  ///
  /// The app updates this notifier when its own chrome changes height. The
  /// package never imports the app's mini player.
  static final ValueNotifier<double> bottomInset = ValueNotifier<double>(0);

  static void show(
    BuildContext context,
    String message, {
    SnackType type = SnackType.info,
    IconData? icon,
    Duration duration = const Duration(seconds: 3),
  }) {
    final colors = Theme.of(context).colorScheme;

    final Color bgColor;
    final Color fgColor;
    final IconData defaultIcon;

    switch (type) {
      case SnackType.success:
        bgColor = Colors.green.shade600;
        fgColor = Colors.white;
        defaultIcon = Icons.check_circle;
      case SnackType.error:
        bgColor = colors.error;
        fgColor = colors.onError;
        defaultIcon = Icons.error;
      case SnackType.info:
        bgColor = colors.primaryContainer;
        fgColor = colors.onPrimaryContainer;
        defaultIcon = Icons.info;
    }

    final overlay = Overlay.of(context, rootOverlay: true);

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (ctx) => _OverlaySnack(
        message: message,
        bgColor: bgColor,
        fgColor: fgColor,
        icon: icon ?? defaultIcon,
        onRequestClose: entry.remove,
        duration: duration,
        inset: bottomInset,
      ),
    );

    overlay.insert(entry);
  }
}

class _OverlaySnack extends StatefulWidget {
  const _OverlaySnack({
    required this.message,
    required this.bgColor,
    required this.fgColor,
    required this.icon,
    required this.duration,
    required this.onRequestClose,
    required this.inset,
  });

  final String message;
  final Color bgColor;
  final Color fgColor;
  final IconData icon;
  final Duration duration;
  final VoidCallback onRequestClose;
  final ValueListenable<double> inset;

  @override
  State<_OverlaySnack> createState() => _OverlaySnackState();
}

class _OverlaySnackState extends State<_OverlaySnack>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<Offset> _offsetAnim;
  late final Animation<double> _fadeAnim;
  Timer? _dismissTimer;

  @override
  void initState() {
    super.initState();

    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _offsetAnim = Tween<Offset>(
      begin: const Offset(0, -0.25),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));

    _fadeAnim = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);

    _ctrl.forward();
    _dismissTimer = Timer(widget.duration, _hide);
  }

  void _hide() {
    _dismissTimer?.cancel();
    _ctrl.reverse().then((_) => widget.onRequestClose());
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return ValueListenableBuilder<double>(
      valueListenable: widget.inset,
      builder: (context, inset, _) {
        final bottomPadding =
            MediaQuery.of(context).padding.bottom + AppTheme.spaceXXL + inset;
        return Positioned(
          bottom: bottomPadding,
          left: 0,
          right: 0,
          child: Center(
            child: SlideTransition(
              position: _offsetAnim,
              child: FadeTransition(
                opacity: _fadeAnim,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 320),
                  child: Material(
                    color: Colors.transparent,
                    child: Container(
                      margin: EdgeInsets.symmetric(
                        horizontal:
                            AppTheme.spaceMD * AppTheme.spaceScale(context),
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal:
                            AppTheme.spaceMD * AppTheme.spaceScale(context),
                        vertical:
                            AppTheme.spaceMD * AppTheme.spaceScale(context),
                      ),
                      decoration: BoxDecoration(
                        color: widget.bgColor,
                        borderRadius: BorderRadius.circular(
                          AppTheme.radiusLG * AppTheme.radiusScale(context),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: colors.shadow.withAlpha(51),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            widget.icon,
                            color: widget.fgColor,
                            size: AppTheme.iconSM * AppTheme.iconScale(context),
                          ),
                          SizedBox(
                            width:
                                AppTheme.spaceSM * AppTheme.spaceScale(context),
                          ),
                          Flexible(
                            child: Text(
                              widget.message,
                              style: textTheme.bodySmall?.copyWith(
                                color: widget.fgColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
