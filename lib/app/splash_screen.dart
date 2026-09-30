import 'package:flutter/material.dart';

import 'theme.dart';

/// Shown while the saved session is checked. The animated Orbit A (brand
/// book, "First load") replaces this mark in phase A1.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(dimension: 56, child: CircularProgressIndicator(color: Brand.orange, strokeWidth: 3)),
            SizedBox(height: 24),
            Text('The Artistry360', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
          ],
        ),
      ),
    );
  }
}
