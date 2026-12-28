import 'package:flutter/material.dart';

import 'login_screen.dart';

/// Direct route wrapper opening the unified Auth screen on the Sign Up tab.
class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const LoginScreen(initialIsSignUp: true);
  }
}
