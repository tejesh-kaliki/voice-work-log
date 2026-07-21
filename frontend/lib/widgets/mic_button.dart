import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../voice/recorder_controller.dart';

/// The mic control. Its ring is the app's signature: while recording it is a
/// live amplitude meter that breathes with your voice; while processing it is a
/// single rotating sweep.
class MicButton extends StatefulWidget {
  const MicButton({
    super.key,
    required this.phase,
    required this.amplitude,
    required this.onTap,
    this.diameter = 60,
  });

  final RecorderPhase phase;
  final double amplitude;
  final VoidCallback onTap;
  final double diameter;

  @override
  State<MicButton> createState() => _MicButtonState();
}

class _MicButtonState extends State<MicButton> with SingleTickerProviderStateMixin {
  late final AnimationController _spin =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))
        ..repeat();

  // Smoothed amplitude so the ring eases rather than jitters.
  double _smoothed = 0;

  @override
  void didUpdateWidget(covariant MicButton old) {
    super.didUpdateWidget(old);
    _smoothed = _smoothed + (widget.amplitude - _smoothed) * 0.4;
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  Color get _accent {
    switch (widget.phase) {
      case RecorderPhase.recording:
        return AppColors.live;
      case RecorderPhase.processing:
        return AppColors.signal;
      case RecorderPhase.success:
        return AppColors.good;
      case RecorderPhase.error:
        return AppColors.live;
      case RecorderPhase.idle:
        return AppColors.face;
    }
  }

  IconData get _icon {
    switch (widget.phase) {
      case RecorderPhase.recording:
        return Icons.stop_rounded;
      case RecorderPhase.success:
        return Icons.check_rounded;
      case RecorderPhase.error:
        return Icons.priority_high_rounded;
      case RecorderPhase.processing:
      case RecorderPhase.idle:
        return Icons.mic_none_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ringSize = widget.diameter + 26;
    return Semantics(
      button: true,
      label: switch (widget.phase) {
        RecorderPhase.recording => 'Stop recording',
        RecorderPhase.processing => 'Transcribing',
        _ => 'Start recording',
      },
      child: GestureDetector(
        onTap: widget.onTap,
        child: SizedBox(
          width: ringSize,
          height: ringSize,
          child: AnimatedBuilder(
            animation: _spin,
            builder: (context, _) {
              return CustomPaint(
                painter: _RingPainter(
                  phase: widget.phase,
                  amplitude: _smoothed,
                  rotation: _spin.value * 2 * math.pi,
                  accent: _accent,
                ),
                child: Center(
                  child: Container(
                    width: widget.diameter,
                    height: widget.diameter,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.panel,
                      border: Border.all(color: AppColors.panelEdge),
                    ),
                    child: Icon(_icon, color: _accent, size: 26),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.phase,
    required this.amplitude,
    required this.rotation,
    required this.accent,
  });

  final RecorderPhase phase;
  final double amplitude;
  final double rotation;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final baseR = size.width / 2 - 10;

    // Static track for every state.
    canvas.drawCircle(
      center,
      baseR,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = AppColors.panelEdge,
    );

    switch (phase) {
      case RecorderPhase.recording:
        _paintAmplitude(canvas, center, baseR);
      case RecorderPhase.processing:
        _paintSweep(canvas, center, baseR);
      case RecorderPhase.idle:
      case RecorderPhase.success:
      case RecorderPhase.error:
        // Quiet: a solid accent ring, thicker for success/error emphasis.
        canvas.drawCircle(
          center,
          baseR,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = phase == RecorderPhase.idle ? 2 : 2.5
            ..color = accent.withValues(alpha: phase == RecorderPhase.idle ? 0.5 : 1),
        );
    }
  }

  /// A breathing outer glow plus radial ticks whose length tracks the level.
  void _paintAmplitude(Canvas canvas, Offset center, double baseR) {
    final level = amplitude.clamp(0.0, 1.0);

    // Expanding glow ring.
    canvas.drawCircle(
      center,
      baseR + 2 + level * 10,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 + level * 3
        ..color = accent.withValues(alpha: 0.15 + level * 0.55),
    );

    // Solid inner ring so the control always reads as "live".
    canvas.drawCircle(
      center,
      baseR,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = accent,
    );

    // Radial ticks around the ring — a level meter made circular.
    const ticks = 36;
    final tickPaint = Paint()
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..color = accent.withValues(alpha: 0.7);
    for (var i = 0; i < ticks; i++) {
      final a = (i / ticks) * 2 * math.pi;
      final len = 2 + level * 8 * (0.6 + 0.4 * math.sin(i * 1.3));
      final r0 = baseR + 4;
      final p0 = center + Offset(math.cos(a), math.sin(a)) * r0;
      final p1 = center + Offset(math.cos(a), math.sin(a)) * (r0 + len);
      canvas.drawLine(p0, p1, tickPaint);
    }
  }

  /// A single rotating sweep for the processing state.
  void _paintSweep(Canvas canvas, Offset center, double baseR) {
    final rect = Rect.fromCircle(center: center, radius: baseR);
    final sweep = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: 2 * math.pi,
        transform: GradientRotation(rotation),
        colors: [accent.withValues(alpha: 0), accent],
      ).createShader(rect);
    canvas.drawArc(rect, rotation, math.pi * 1.4, false, sweep);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.phase != phase ||
      old.amplitude != amplitude ||
      old.rotation != rotation ||
      old.accent != accent;
}
