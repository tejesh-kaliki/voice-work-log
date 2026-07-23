import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

import '../api/server_config.dart';
import '../theme/app_theme.dart';
import 'instrument_dialog.dart';
import 'window_controls.dart';

/// Shared chrome for the signed-out screens (login/signup/verify), so they
/// read as the same instrument as the recorder pill instead of a bolted-on
/// system auth flow. A small wordmark row doubles as the window's drag handle
/// (there's no OS title bar — the window is frameless) and carries the
/// server-host control, since this is a self-hosted, LAN app with no fixed
/// home server — like Mastodon or Matrix, the user picks one before signing in.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.footer,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.ink,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DragToMoveArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 12, 0),
                child: Row(
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.panel,
                        border: Border.all(color: AppColors.panelEdge),
                      ),
                      child: const Icon(Icons.mic_none_rounded, size: 13, color: AppColors.signal),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'VOICE WORK LOG',
                      style: AppType.readout(size: 10, color: AppColors.muted, spacing: 2),
                    ),
                    const Spacer(),
                    const _ServerBadge(),
                    const SizedBox(width: 4),
                    const WindowControls(),
                  ],
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppType.body(size: 22, color: AppColors.face, weight: FontWeight.w600),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 6),
                        Text(subtitle!, style: AppType.body(size: 13, color: AppColors.muted)),
                      ],
                      const SizedBox(height: 24),
                      child,
                      if (footer != null) ...[
                        const SizedBox(height: 16),
                        footer!,
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A secondary, low-emphasis action (e.g. "Create an account") in the
/// instrument's own readout style, instead of Material's default indigo
/// TextButton.
class AuthLink extends StatelessWidget {
  const AuthLink({super.key, required this.label, required this.onTap, this.muted = false});
  final String label;
  final VoidCallback onTap;

  /// True for de-emphasized escapes (e.g. "Cancel"); false (default gold) for
  /// the alternate path a signed-out user is actually likely to take.
  final bool muted;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          label,
          style: AppType.readout(
            size: 11,
            color: muted ? AppColors.muted : AppColors.signal,
            spacing: 0.5,
          ),
        ),
      ),
    );
  }
}

/// Shows the host the app is currently pointed at (trimmed of scheme, so a
/// LAN address like `192.168.1.20:8080` reads as a short tag) and opens the
/// edit dialog on tap.
class _ServerBadge extends ConsumerWidget {
  const _ServerBadge();

  static String _short(String host) =>
      host.replaceFirst(RegExp(r'^https?://'), '');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final host = ref.watch(serverHostProvider);
    return InkWell(
      onTap: () => _openServerDialog(context, ref),
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.dns_outlined, size: 11, color: AppColors.muted),
            const SizedBox(width: 4),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 96),
              child: Text(
                _short(host),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppType.readout(size: 9, color: AppColors.muted, spacing: 0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _openServerDialog(BuildContext context, WidgetRef ref) async {
  final controller = TextEditingController(text: ref.read(serverHostProvider));
  final result = await showDialog<String>(
    context: context,
    builder: (context) => InstrumentDialog(
      eyebrow: 'SERVER',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Point the app at your own Voice Work Log backend.',
            style: AppType.body(size: 12, color: AppColors.muted),
          ),
          const SizedBox(height: 12),
          InsetTextField(
            controller: controller,
            keyboardType: TextInputType.url,
          ),
        ],
      ),
      actions: [
        DialogAction(label: 'CANCEL', onTap: () => Navigator.of(context).pop()),
        DialogAction(
          label: 'SAVE',
          color: AppColors.signal,
          onTap: () => Navigator.of(context).pop(controller.text.trim()),
        ),
      ],
    ),
  );
  if (result != null && result.isNotEmpty) {
    await ref.read(serverHostProvider.notifier).setHost(result);
  }
}
