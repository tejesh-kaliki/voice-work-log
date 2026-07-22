import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

import 'api/server_config.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await windowManager.ensureInitialized();

  // Start at the larger login/signup size; the mic widget shrinks the window
  // down to WindowSpec.collapsedHeight once the user is authenticated (see
  // router/app_shell.dart).
  const options = WindowOptions(
    size: Size(WindowSpec.width, WindowSpec.authHeight),
    minimumSize: Size(WindowSpec.width, WindowSpec.collapsedHeight),
    center: false,
    backgroundColor: Colors.transparent,
    skipTaskbar: false,
    titleBarStyle: TitleBarStyle.hidden,
    alwaysOnTop: true,
  );
  await windowManager.waitUntilReadyToShow(options, () async {
    await windowManager.setAsFrameless();
    await windowManager.setAlwaysOnTop(true);
    await windowManager.setResizable(true);
    await windowManager.show();
  });

  // Seed the server host from disk before the first frame, so the very first
  // network call (auth's "am I logged in?" check) already targets whatever
  // host the user last pointed the app at, rather than the compiled-in
  // default followed by a jarring switch.
  final container = ProviderContainer();
  final storedHost = await container.read(serverHostStorageProvider).read();
  if (storedHost != null && storedHost.isNotEmpty) {
    await container.read(serverHostProvider.notifier).setHost(storedHost);
  }

  runApp(UncontrolledProviderScope(
      container: container, child: const VoiceWorkLogApp()));
}

class VoiceWorkLogApp extends ConsumerWidget {
  const VoiceWorkLogApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'Voice Work Log',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.transparent,
        splashFactory: NoSplash.splashFactory,
        colorScheme: ColorScheme.fromSeed(
          brightness: Brightness.dark,
          seedColor: AppColors.signal,
          primary: AppColors.signal,
          surface: AppColors.panel,
          onSurface: AppColors.face,
          error: AppColors.live,
        ),
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: AppColors.signal,
          selectionHandleColor: AppColors.signal,
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: AppColors.panel,
          contentTextStyle: AppType.body(size: 13, color: AppColors.face),
          actionTextColor: AppColors.signal,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: AppColors.panelEdge),
          ),
        ),
        popupMenuTheme: PopupMenuThemeData(
          color: AppColors.panel,
          textStyle: AppType.body(size: 13, color: AppColors.face),
        ),
      ),
      routerConfig: router,
    );
  }
}
