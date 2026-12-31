import 'package:flutter/material.dart';

import 'screens/landing/landing_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

class CraveApp extends StatefulWidget {
  const CraveApp({super.key});

  @override
  State<CraveApp> createState() => _CraveAppState();
}

class _CraveAppState extends State<CraveApp> {
  final AppState _state = AppState();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _state,
      child: MaterialApp(
        title: 'CRAVE',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const LandingScreen(),
      ),
    );
  }
}
