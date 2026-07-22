import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The instrument's own dialog chrome: a small panel card (not a generic
/// Material AlertDialog) so confirmations and settings read as part of the
/// recorder rather than a dropped-in system sheet. Sized to sit comfortably
/// inside the narrow widget window instead of stretching to a phone-sized
/// default.
class InstrumentDialog extends StatelessWidget {
  const InstrumentDialog({
    super.key,
    required this.eyebrow,
    required this.body,
    required this.actions,
  });

  final String eyebrow;
  final Widget body;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.panel,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.panelEdge),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 280),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                eyebrow,
                style: AppType.readout(
                  size: 10,
                  color: AppColors.signal,
                  weight: FontWeight.w700,
                  spacing: 1.5,
                ),
              ),
              const SizedBox(height: 14),
              body,
              const SizedBox(height: 16),
              const Divider(height: 1, color: AppColors.panelEdge),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  for (var i = 0; i < actions.length; i++) ...[
                    if (i > 0) const SizedBox(width: 18),
                    actions[i],
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A dialog action rendered in the instrument's own readout style — uppercase
/// mono, letter-spaced — instead of a Material TextButton.
class DialogAction extends StatelessWidget {
  const DialogAction({
    super.key,
    required this.label,
    required this.onTap,
    this.color = AppColors.muted,
  });

  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        child: Text(
          label,
          style: AppType.readout(size: 11, color: color, weight: FontWeight.w700, spacing: 1),
        ),
      ),
    );
  }
}

/// A recessed instrument-style text field for dialog bodies (transcript
/// edits, server host, etc.) rather than a default Material text field.
class InsetTextField extends StatelessWidget {
  const InsetTextField({
    super.key,
    required this.controller,
    this.maxLines = 1,
    this.minLines,
    this.autofocus = true,
    this.keyboardType,
  });

  final TextEditingController controller;
  final int maxLines;
  final int? minLines;
  final bool autofocus;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.panelEdge),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: TextField(
        controller: controller,
        autofocus: autofocus,
        maxLines: maxLines,
        minLines: minLines,
        keyboardType: keyboardType,
        style: AppType.body(size: 13),
        cursorColor: AppColors.signal,
        decoration: const InputDecoration(border: InputBorder.none, isCollapsed: true),
      ),
    );
  }
}
