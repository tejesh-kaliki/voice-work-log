import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:window_manager/window_manager.dart';

import '../auth/auth_controller.dart';
import '../screens/login_screen.dart';
import '../screens/signup_screen.dart';
import '../screens/otp_screen.dart';
import '../theme/app_theme.dart';
import '../voice/log_store.dart';
import '../widgets/recorder_panel.dart';

part 'app_router.g.dart';

/// GoRoute's default is a Material slide-from-right — built for a phone-sized
/// page stack, not a 320px frameless widget that's also resizing its window
/// at the same moment (see the auth-state listener below). A quick fade reads
/// as a single instrument settling into a new state instead of two unrelated
/// animations fighting each other.
CustomTransitionPage<void> _fadePage(Widget child) {
  return CustomTransitionPage(
    child: child,
    transitionDuration: const Duration(milliseconds: 180),
    reverseTransitionDuration: const Duration(milliseconds: 180),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(opacity: animation, child: child);
    },
  );
}

@riverpod
GoRouter appRouter(Ref ref) {
  // Bridge the auth state into a Listenable so GoRouter re-evaluates redirects.
  final refresh = ValueNotifier<Object?>(null);
  ref.onDispose(refresh.dispose);
  ref.listen(
    authControllerProvider,
    (_, next) {
      refresh.value = next;
      // The auth screens need room to breathe; the mic widget is a small
      // always-on-top pill. Set a sensible default size for whichever state we
      // just landed in — the user can still resize freely afterwards.
      if (next.isLoading) return;
      final loggedIn = next.valueOrNull != null;
      windowManager.setSize(Size(
        WindowSpec.width,
        loggedIn ? WindowSpec.collapsedHeight : WindowSpec.authHeight,
      ));
      // Drop any previously-loaded notes on sign-out so a different user
      // signing in on the same running app doesn't see a stale list.
      if (!loggedIn) ref.invalidate(logStoreProvider);
    },
    fireImmediately: true,
  );
  ref.listen(
    pendingVerificationControllerProvider,
    (_, next) => refresh.value = next,
    fireImmediately: true,
  );

  return GoRouter(
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      if (auth.isLoading) return null; // wait for the initial load
      final loggedIn = auth.valueOrNull != null;
      final awaitingOtp =
          ref.read(pendingVerificationControllerProvider) != null;
      final onOtpScreen = state.matchedLocation == '/verify';
      if (!loggedIn && awaitingOtp) return onOtpScreen ? null : '/verify';
      if (onOtpScreen) return loggedIn ? '/' : '/login';
      final onAuthScreen = state.matchedLocation == '/login' ||
          state.matchedLocation == '/signup';

      if (!loggedIn && !onAuthScreen) return '/login';
      if (loggedIn && onAuthScreen) return '/';
      return null;
    },
    routes: [
      GoRoute(
          path: '/login',
          pageBuilder: (_, __) => _fadePage(const LoginScreen())),
      GoRoute(
          path: '/signup',
          pageBuilder: (_, __) => _fadePage(const SignupScreen())),
      GoRoute(
          path: '/verify',
          pageBuilder: (_, __) => _fadePage(const OtpScreen())),
      // The recorder pill is the entire authed app — it renders its own
      // frameless chrome (drag area, sign-out), so it skips the generic
      // AppShell used by full-window screens. Still needs a Scaffold/Material
      // ancestor for its InkWell/IconButton splashes.
      GoRoute(
        path: '/',
        pageBuilder: (_, __) => _fadePage(
          const Scaffold(
            backgroundColor: Colors.transparent,
            body: RecorderPanel(),
          ),
        ),
      ),
    ],
  );
}
