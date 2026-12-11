import 'package:docuscan/core/extensions/context_ext.dart';
import 'package:docuscan/core/services/app_paths.dart';
import 'package:docuscan/core/utils/formatters.dart';
import 'package:docuscan/core/widgets/app_page.dart';
import 'package:docuscan/core/widgets/settings_group.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

final storageStatsProvider = FutureProvider<StorageStats>((ref) async {
  final paths = ref.watch(appPathsProvider);
  final documents = await directorySize(paths.documents);
  final cache = await directorySize(paths.temporary);
  return StorageStats(
    documentsBytes: documents,
    cacheBytes: cache,
    documentsPath: paths.documents.path,
    cachePath: paths.temporary.path,
  );
});

class StorageStats {
  const StorageStats({
    required this.documentsBytes,
    required this.cacheBytes,
    required this.documentsPath,
    required this.cachePath,
  });

  final int documentsBytes;
  final int cacheBytes;
  final String documentsPath;
  final String cachePath;
}

class StorageScreen extends ConsumerWidget {
  const StorageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(storageStatsProvider);
    final paths = ref.watch(appPathsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Storage')),
      body: AppPage(
        child: stats.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Text('Could not read storage details.'),
          data: (data) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Documents stay in application storage on this device. Paths are shown so you can understand local usage — they are not shared.',
                  style: context.texts.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                SettingsGroup(
                  title: 'Usage',
                  children: [
                    SettingsTile(
                      icon: PhosphorIconsRegular.folder,
                      title: 'Documents',
                      subtitle: formatBytes(data.documentsBytes),
                    ),
                    SettingsTile(
                      icon: PhosphorIconsRegular.broom,
                      title: 'Temporary files',
                      subtitle: formatBytes(data.cacheBytes),
                    ),
                  ],
                ),
                SettingsGroup(
                  title: 'Cleanup',
                  children: [
                    SettingsTile(
                      icon: PhosphorIconsRegular.trash,
                      title: 'Clear temporary files',
                      subtitle: 'Removes cache used while editing and generating PDFs',
                      onTap: () async {
                        if (paths.temporary.existsSync()) {
                          await for (final entity in paths.temporary.list()) {
                            await entity.delete(recursive: true);
                          }
                        }
                        ref.invalidate(storageStatsProvider);
                        if (context.mounted) {
                          context.showToast('Temporary files cleared');
                        }
                      },
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
