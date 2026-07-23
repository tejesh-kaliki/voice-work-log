import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';

import '../theme/app_theme.dart';

/// Minimize/close controls, drawn in the instrument's own style. The window is
/// frameless (no OS title bar) so it can be a borderless floating pill on
/// Hyprland — but that also means there's no native close/minimize button on
/// desktops that don't manage frameless windows themselves (plain GNOME/Ubuntu
/// left the user with no way to close the app). Draw our own rather than
/// depend on the WM providing chrome for a window that declares it has none.
class WindowControls extends StatelessWidget {
  const WindowControls({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ControlButton(
          icon: Icons.remove_rounded,
          tooltip: 'Minimize',
          onTap: windowManager.minimize,
        ),
        _ControlButton(
          icon: Icons.close_rounded,
          tooltip: 'Close',
          onTap: windowManager.close,
        ),
      ],
    );
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({required this.icon, required this.tooltip, required this.onTap});
  final IconData icon;
  final String tooltip;
  final Future<void> Function() onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(icon, size: 15, color: AppColors.muted),
        ),
      ),
    );
  }
}
