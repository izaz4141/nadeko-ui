import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Shows the active account/host and lets the user switch.
///
/// The package does not know about settings or account dialogs; the app
/// supplies the values and the tap handler.
class AccountSwitcher extends StatelessWidget {
  const AccountSwitcher({
    super.key,
    required this.username,
    required this.host,
    this.onTap,
    this.onSwitch,
    this.personIcon = Icons.person,
    this.switchIcon = Icons.swap_horiz,
  });

  final String? username;
  final String host;
  final VoidCallback? onTap;
  final VoidCallback? onSwitch;
  final IconData personIcon;
  final IconData switchIcon;

  String get _displayHost {
    if (kIsWeb) return Uri.base.origin;
    if (host == '127.0.0.1' || host == 'localhost') return 'Local Session';
    return host;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final displayHost = _displayHost;

    return InkWell(
      onTap: () {
        onSwitch?.call();
        onTap?.call();
      },
      borderRadius: BorderRadius.circular(AppTheme.radiusMD),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            CircleAvatar(
              radius: AppTheme.radiusMD * AppTheme.radiusScale(context),
              backgroundColor: colors.primaryContainer,
              child: Icon(
                personIcon,
                size: AppTheme.iconMD * AppTheme.iconScale(context),
                color: colors.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: AppTheme.spaceMD),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    username ?? displayHost,
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colors.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    displayHost,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(
              switchIcon,
              size: AppTheme.iconMD * AppTheme.iconScale(context),
              color: colors.primary,
            ),
          ],
        ),
      ),
    );
  }
}
