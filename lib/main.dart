import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Web: build the semantics tree without waiting for a screen-reader opt-in
  // (docs.flutter.dev — "Users can skip this step if you programmatically
  // auto-enable accessibility"). Cuida+ a11y-first standard; harmless on
  // mobile where AT presence already enables semantics.
  SemanticsBinding.instance.ensureSemantics();
  runApp(const ProviderScope(child: CuidaApp()));
}
