import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

class ParqueoUmsaApp extends StatefulWidget {
  const ParqueoUmsaApp({super.key});

  @override
  State<ParqueoUmsaApp> createState() => _ParqueoUmsaAppState();
}

class _ParqueoUmsaAppState extends State<ParqueoUmsaApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = buildRouter();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Parqueo UMSA',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.light,
      routerConfig: _router,
    );
  }
}