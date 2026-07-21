import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

import 'theme/app_theme.dart';
import 'widgets/recorder_panel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await windowManager.ensureInitialized();

  const options = WindowOptions(
    size: Size(WindowSpec.width, WindowSpec.collapsedHeight),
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
    await windowManager.setResizable(false);
    await windowManager.show();
  });

  runApp(const ProviderScope(child: VoiceWorkLogApp()));
}

class VoiceWorkLogApp extends StatelessWidget {
  const VoiceWorkLogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Voice Work Log',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.transparent,
        splashFactory: NoSplash.splashFactory,
      ),
      // Transparent scaffold so the window's rounded corners show through.
      home: const Scaffold(
        backgroundColor: Colors.transparent,
        body: RecorderPanel(),
      ),
    );
  }
}
