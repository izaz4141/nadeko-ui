import 'package:material_ui/material_ui.dart';

/// Minimize / maximize / close buttons.
///
/// Deliberately plugin-free: the app subscribes to its window service and
/// supplies the state and callbacks.
class WindowControls extends StatelessWidget {
  const WindowControls({
    super.key,
    required this.isMaximized,
    required this.onMinimize,
    required this.onToggleMaximize,
    required this.onClose,
  });

  final bool isMaximized;
  final VoidCallback onMinimize;
  final VoidCallback onToggleMaximize;
  final VoidCallback onClose;

  Widget _button({
    required IconData icon,
    required VoidCallback onPressed,
    required ColorScheme colors,
    Color? hoverColor,
  }) {
    return InkWell(
      onTap: onPressed,
      hoverColor: hoverColor ?? colors.onSurface.withAlpha(26),
      child: SizedBox(
        width: kToolbarHeight,
        height: kToolbarHeight,
        child: Icon(icon, color: colors.onSurface),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _button(
          icon: Icons.minimize_rounded,
          onPressed: onMinimize,
          colors: colors,
        ),
        _button(
          icon: isMaximized
              ? Icons.filter_none_rounded
              : Icons.crop_square_rounded,
          onPressed: onToggleMaximize,
          colors: colors,
        ),
        _button(
          icon: Icons.close_rounded,
          onPressed: onClose,
          hoverColor: colors.error.withAlpha(26),
          colors: colors,
        ),
      ],
    );
  }
}
