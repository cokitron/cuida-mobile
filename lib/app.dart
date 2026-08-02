import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'l10n/app_localizations.dart';

/// Cuida+ root app widget.
///
/// Spanish-first (es-MX default, en-US secondary — standard 07). All copy
/// flows through the generated localizations, never string literals.
class CuidaApp extends ConsumerWidget {
  const CuidaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Cuida+',
      debugShowCheckedModeBanner: false,
      theme: buildCuidaTheme(),
      locale: const Locale('es', 'MX'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}
