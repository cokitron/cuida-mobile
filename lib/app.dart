import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'core/theme/typography.dart';

/// Cuida+ root app widget.
class CuidaApp extends StatelessWidget {
  const CuidaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cuida+',
      debugShowCheckedModeBanner: false,
      theme: buildCuidaTheme(),
      home: const _PlaceholderHome(),
    );
  }
}

/// ponytail: minimal placeholder until Phase 2 replaces it with the welcome
/// screen (s01 in the Figma senior flow).
class _PlaceholderHome extends StatelessWidget {
  const _PlaceholderHome();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: Text('Cuida+', style: AppTextStyles.displayXl)),
    );
  }
}
