import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'router/app_router.dart';

void main() {
  runApp(const ProviderScope(child: VocieWorkLogApp()));
}

class VocieWorkLogApp extends ConsumerWidget {
  const VocieWorkLogApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'Vocie Work Log',
      theme: ThemeData(useMaterial3: true),
      routerConfig: router,
    );
  }
}
