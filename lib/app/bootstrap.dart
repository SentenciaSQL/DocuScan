import 'package:docuscan/app/app.dart';
import 'package:docuscan/core/services/app_paths.dart';
import 'package:docuscan/core/services/preferences_service.dart';
import 'package:docuscan/features/documents/data/app_database.dart';
import 'package:docuscan/features/documents/data/document_repository.dart';
import 'package:docuscan/features/documents/presentation/document_library_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  final paths = await loadAppPaths();
  final database = AppDatabase();
  final repository = DocumentRepository(database);
  final library = await repository.loadLibrary();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        appPathsProvider.overrideWithValue(paths),
        appDatabaseProvider.overrideWithValue(database),
        initialLibraryProvider.overrideWithValue(library),
      ],
      child: const DocuScanApp(),
    ),
  );
}
