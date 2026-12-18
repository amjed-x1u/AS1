import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';

/// The app starts here. [ProviderScope] is where Riverpod keeps app state.
void main() {
  runApp(const ProviderScope(child: StudentSystemApp()));
}
