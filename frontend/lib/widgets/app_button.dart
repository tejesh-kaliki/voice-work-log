import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The instrument's primary action: solid signal-gold, dark readout label —
/// the same accent the mic ring uses while processing, so "go" always reads
/// as the same color in this app.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: Material(
        color: loading ? AppColors.signal.withValues(alpha: 0.6) : AppColors.signal,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: loading ? null : onPressed,
          borderRadius: BorderRadius.circular(10),
          child: Center(
            child: loading
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.ink),
                  )
                : Text(
                    label.toUpperCase(),
                    style: AppType.readout(
                      size: 12,
                      color: AppColors.ink,
                      weight: FontWeight.w700,
                      spacing: 1.5,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
