import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens for the voice work-log recorder.
///
/// Identity: a compact tactile field recorder that sits on top of your work.
/// The palette is a warm-cool dark "instrument face"; the amplitude ring is the
/// one place colour and motion are spent.
class AppColors {
  const AppColors._();

  static const ink = Color(0xFF15171C); // window base
  static const panel = Color(0xFF1C1F27); // raised surface
  static const panelEdge = Color(0xFF2A2E39); // hairline separators

  static const face = Color(0xFFE9E4D6); // idle mic + primary text
  static const muted = Color(0xFF7C818F); // mono labels / secondary

  static const live = Color(0xFFFF5C48); // recording signal — used sparingly
  static const signal = Color(0xFFE7B14C); // amplitude ring / processing
  static const good = Color(0xFF5ED2A6); // success flash
}

/// Type roles: Space Mono is the instrument "readout" (status + timestamps);
/// Inter carries transcript body text.
class AppType {
  const AppType._();

  static TextStyle readout({
    double size = 12,
    Color color = AppColors.face,
    FontWeight weight = FontWeight.w400,
    double spacing = 1.5,
  }) =>
      GoogleFonts.spaceMono(
        fontSize: size,
        color: color,
        fontWeight: weight,
        letterSpacing: spacing,
        height: 1.2,
      );

  static TextStyle body({
    double size = 13,
    Color color = AppColors.face,
    FontWeight weight = FontWeight.w400,
  }) =>
      GoogleFonts.inter(
        fontSize: size,
        color: color,
        fontWeight: weight,
        height: 1.35,
      );
}

/// Fixed window geometry. The collapsed pill and the expanded panel share a
/// width; expanding only grows height.
class WindowSpec {
  const WindowSpec._();

  static const double width = 400;
  static const double collapsedHeight = 96;
  static const double expandedHeight = 420;

  /// Login/signup/OTP screens need more room than the collapsed mic pill; the
  /// window grows to this height while unauthenticated and shrinks back down
  /// once the user signs in (see router/app_shell.dart).
  static const double authHeight = 520;
}
