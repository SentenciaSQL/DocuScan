import 'package:docuscan/core/constants/app_info.dart';
import 'package:docuscan/core/extensions/context_ext.dart';
import 'package:docuscan/core/utils/formatters.dart';
import 'package:docuscan/core/widgets/app_avatar.dart';
import 'package:docuscan/core/widgets/app_card.dart';
import 'package:docuscan/core/widgets/app_empty_state.dart';
import 'package:docuscan/core/widgets/app_page.dart';
import 'package:docuscan/core/widgets/coming_soon_sheet.dart';
import 'package:docuscan/core/widgets/document_tile.dart';
import 'package:docuscan/core/widgets/illustrations.dart';
import 'package:docuscan/core/widgets/section_header.dart';
import 'package:docuscan/core/widgets/stat_card.dart';
import 'package:docuscan/features/documents/presentation/document_library_controller.dart';
import 'package:docuscan/features/settings/presentation/settings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final library = ref.watch(documentLibraryProvider);
    final name = settings.greetingName;
    final greeting = greetingFor(DateTime.now());

    return AppPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const BrandMark(),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name.isEmpty ? greeting : '$greeting, $name',
                      style: context.texts.headlineSmall,
                    ),
                    Text(AppInfo.tagline, style: context.texts.bodySmall),
                  ],
                ),
              ),
              AppAvatar(
                name: name.isEmpty ? AppInfo.name : name,
                onTap: () => context.go('/settings/profile'),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Settings',
                onPressed: () => context.go('/settings'),
                icon: Icon(PhosphorIconsRegular.gearSix),
              ),
            ],
          ),
          const SizedBox(height: 22),
          AppCard(
            color: context.colors.primary,
            padding: const EdgeInsets.fromLTRB(20, 20, 16, 18),
            child: Row(
              children: [
                const ScanHeroArt(size: 88),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Scan a document',
                        style: context.texts.titleLarge?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Capture pages, crop automatically, and save a clean PDF.',
                        style: context.texts.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.86),
                        ),
                      ),
                      const SizedBox(height: 14),
                      FilledButton(
                        onPressed: () => context.go('/scan'),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: context.colors.primary,
                          minimumSize: const Size(0, 44),
                        ),
                        child: const Text('Start scanning'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              StatCard(
                label: 'Documents',
                value: '${library.documents.length}',
                icon: PhosphorIconsRegular.files,
              ),
              const SizedBox(width: 10),
              StatCard(
                label: 'Pages scanned',
                value: '${library.totalPages}',
                icon: PhosphorIconsRegular.stack,
              ),
              const SizedBox(width: 10),
              StatCard(
                label: 'This week',
                value: '${library.recentCount}',
                icon: PhosphorIconsRegular.clockCountdown,
              ),
            ],
          ),
          const SizedBox(height: 8),
          const SectionHeader(title: 'Quick actions'),
          Row(
            children: [
              _QuickAction(
                icon: PhosphorIconsRegular.camera,
                label: 'Scan',
                onTap: () => context.go('/scan'),
              ),
              const SizedBox(width: 10),
              _QuickAction(
                icon: PhosphorIconsRegular.filePdf,
                label: 'Import PDF',
                onTap: () => showUpcomingFeatureSheet(
                  context,
                  title: 'PDF import is next',
                  message: 'File import lands with the document pipeline. For now, the library is ready to receive files locally.',
                ),
              ),
              const SizedBox(width: 10),
              _QuickAction(
                icon: PhosphorIconsRegular.image,
                label: 'Import image',
                onTap: () => showUpcomingFeatureSheet(
                  context,
                  title: 'Image import is next',
                  message: 'JPG, JPEG, and PNG import will join the scanner workflow so every page uses the same editor.',
                ),
              ),
              const SizedBox(width: 10),
              _QuickAction(
                icon: PhosphorIconsRegular.magnifyingGlass,
                label: 'Search',
                onTap: () => context.push('/search'),
              ),
            ],
          ),
          SectionHeader(
            title: 'Recent documents',
            actionLabel: library.documents.isEmpty ? null : 'See all',
            onAction: () => context.go('/documents'),
          ),
          if (library.recent.isEmpty)
            AppEmptyState(
              title: 'Nothing here yet',
              message: 'Your latest scans will live here with thumbnails, page counts, and PDF status.',
              actionLabel: 'Go to scanner',
              onAction: () => context.go('/scan'),
            )
          else
            ...library.recent.map(
              (document) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: DocumentListTile(
                  document: document,
                  folderName:
                      library.folderById(document.folderId)?.name ?? 'Library',
                  onTap: () => context.push('/documents/${document.id}'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Column(
          children: [
            Icon(icon, color: context.colors.primary),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: context.texts.labelMedium,
            ),
          ],
        ),
      ),
    );
  }
}
