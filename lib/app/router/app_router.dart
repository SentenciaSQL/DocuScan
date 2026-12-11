import 'package:docuscan/app/shell/app_shell.dart';
import 'package:docuscan/features/documents/presentation/document_details_screen.dart';
import 'package:docuscan/features/documents/presentation/documents_screen.dart';
import 'package:docuscan/features/documents/presentation/search_screen.dart';
import 'package:docuscan/features/editor/presentation/crop_screen.dart';
import 'package:docuscan/features/editor/presentation/page_editor_screen.dart';
import 'package:docuscan/features/home/presentation/home_screen.dart';
import 'package:docuscan/features/ocr/presentation/ocr_text_screen.dart';
import 'package:docuscan/features/pdf/presentation/pdf_preview_screen.dart';
import 'package:docuscan/features/scanner/presentation/camera_screen.dart';
import 'package:docuscan/features/scanner/presentation/scan_hub_screen.dart';
import 'package:docuscan/features/scanner/presentation/scan_review_screen.dart';
import 'package:docuscan/features/settings/presentation/about_screen.dart';
import 'package:docuscan/features/settings/presentation/appearance_screen.dart';
import 'package:docuscan/features/settings/presentation/legal_screen.dart';
import 'package:docuscan/features/settings/presentation/ocr_prefs_screen.dart';
import 'package:docuscan/features/settings/presentation/profile_screen.dart';
import 'package:docuscan/features/settings/presentation/scanning_prefs_screen.dart';
import 'package:docuscan/features/settings/presentation/settings_screen.dart';
import 'package:docuscan/features/settings/presentation/storage_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/home',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: HomeScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/documents',
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: DocumentsScreen()),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (context, state) => DocumentDetailsScreen(
                      documentId: state.pathParameters['id']!,
                    ),
                    routes: [
                      GoRoute(
                        parentNavigatorKey: _rootNavigatorKey,
                        path: 'text',
                        builder: (context, state) => OcrTextScreen(
                          documentId: state.pathParameters['id']!,
                        ),
                      ),
                      GoRoute(
                        parentNavigatorKey: _rootNavigatorKey,
                        path: 'pdf',
                        builder: (context, state) => PdfPreviewScreen(
                          documentId: state.pathParameters['id']!,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/scan',
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: ScanHubScreen()),
                routes: [
                  GoRoute(
                    parentNavigatorKey: _rootNavigatorKey,
                    path: 'camera',
                    builder: (context, state) => const CameraScreen(),
                  ),
                  GoRoute(
                    parentNavigatorKey: _rootNavigatorKey,
                    path: 'review',
                    builder: (context, state) => const ScanReviewScreen(),
                  ),
                  GoRoute(
                    parentNavigatorKey: _rootNavigatorKey,
                    path: 'edit/:pageId',
                    builder: (context, state) => PageEditorScreen(
                      pageId: state.pathParameters['pageId']!,
                    ),
                  ),
                  GoRoute(
                    parentNavigatorKey: _rootNavigatorKey,
                    path: 'crop/:pageId',
                    builder: (context, state) =>
                        CropScreen(pageId: state.pathParameters['pageId']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: SettingsScreen()),
                routes: [
                  GoRoute(
                    path: 'profile',
                    builder: (context, state) => const ProfileScreen(),
                  ),
                  GoRoute(
                    path: 'appearance',
                    builder: (context, state) => const AppearanceScreen(),
                  ),
                  GoRoute(
                    path: 'scanning',
                    builder: (context, state) => const ScanningPrefsScreen(),
                  ),
                  GoRoute(
                    path: 'ocr',
                    builder: (context, state) => const OcrPrefsScreen(),
                  ),
                  GoRoute(
                    path: 'storage',
                    builder: (context, state) => const StorageScreen(),
                  ),
                  GoRoute(
                    path: 'about',
                    builder: (context, state) => const AboutScreen(),
                  ),
                  GoRoute(
                    path: 'privacy',
                    builder: (context, state) =>
                        const LegalScreen(kind: LegalKind.privacy),
                  ),
                  GoRoute(
                    path: 'terms',
                    builder: (context, state) =>
                        const LegalScreen(kind: LegalKind.terms),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/search',
        builder: (context, state) => const SearchScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
