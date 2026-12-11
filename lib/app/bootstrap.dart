import 'package:docuscan/app/app.dart';
import 'package:docuscan/core/services/app_paths.dart';
import 'package:docuscan/core/services/preferences_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  final paths = await loadAppPaths();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        appPathsProvider.overrideWithValue(paths),
      ],
      child: const DocuScanApp(),
    ),
  );
}
