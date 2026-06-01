import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'providers/app_state.dart';
import 'routes/app_router.dart';

class RusticKitchenApp extends StatefulWidget {
  const RusticKitchenApp({super.key});

  @override
  State<RusticKitchenApp> createState() => _RusticKitchenAppState();
}

class _RusticKitchenAppState extends State<RusticKitchenApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = AppRouter.router(context.read<AppState>());
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    debugShowCheckedModeBanner: false,
    title: 'Rustic Kitchen',
    theme: AppTheme.light(),
    routerConfig: _router,
  );
}
