import 'package:flutter/material.dart';

import 'data/store_controller.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const CampusSafalApp());
}

/// Root widget for Campus Safal launching directly into the live storefront
/// and restoring persisted student auth session.
class CampusSafalApp extends StatefulWidget {
  const CampusSafalApp({super.key});

  @override
  State<CampusSafalApp> createState() => _CampusSafalAppState();
}

class _CampusSafalAppState extends State<CampusSafalApp> {
  late final StoreController _storeController;

  @override
  void initState() {
    super.initState();
    _storeController = StoreController();
    _storeController.restoreSession();
  }

  @override
  void dispose() {
    _storeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StoreScope(
      controller: _storeController,
      child: MaterialApp(
        title: 'Campus Safal',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const HomeScreen(),
      ),
    );
  }
}
