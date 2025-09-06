import 'package:flutter/material.dart';
import '../../../core/theme/theme.dart';

class AuthenticationShell extends StatelessWidget {
  final Widget child;

  const AuthenticationShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.primaryGradient,
        ),
        child: SafeArea(
          child: child,
        ),
      ),
    );
  }
}