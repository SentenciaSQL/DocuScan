import 'dart:io';

import 'package:docuscan/core/extensions/context_ext.dart';
import 'package:docuscan/core/widgets/progress_dialog.dart';
import 'package:docuscan/features/documents/data/document_pipeline.dart';
import 'package:docuscan/features/documents/presentation/document_library_controller.dart';
import 'package:docuscan/features/scanner/presentation/scan_actions.dart';
import 'package:docuscan/features/scanner/presentation/scan_session_controller.dart';
import 'package:docuscan/features/settings/domain/app_settings.dart';
import 'package:docuscan/features/settings/presentation/settings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class ScanReviewScreen extends ConsumerWidget {
  const ScanReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(scanSessionProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(session.isEditingExisting ? 'Edit pages' : 'Review pages'),
        actions: [
          TextButton(
            onPressed: session.pages.isEmpty ? null : () => _save(context, ref),
            child: const Text('Save'),
          ),
        ],
      ),
      body: session.pages.isEmpty
          ? const Center(child: Text('No pages yet. Capture or import one.'))
          : ReorderableListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
              itemCount: session.pages.length,
              onReorderItem: (from, to) {
                ref.read(scanSessionProvider.notifier).movePage(from, to);
              },
              itemBuilder: (context, index) {
                final page = session.pages[index];
                return Dismissible(
                  key: ValueKey(page.id),
                  onDismissed: (_) => ref
                      .read(scanSessionProvider.notifier)
                      .removePage(page.id),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      onTap: () => context.push('/scan/edit/${page.id}'),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          File(page.displayPath),
                          width: 56,
                          height: 72,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              Icon(PhosphorIconsRegular.image),
                        ),
                      ),
                      title: Text('Page ${index + 1}'),
                      subtitle: Text(
                        page.edits.filter.label,
                        style: context.texts.bodySmall,
                      ),
                      trailing: Icon(PhosphorIconsRegular.caretRight),
                    ),
                  ),
                );
              },
            ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.push('/scan/camera'),
                  icon: Icon(PhosphorIconsRegular.camera, size: 18),
                  label: const Text('Add page'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => importImagesAndOpenReview(context, ref),
                  icon: Icon(PhosphorIconsRegular.images, size: 18),
                  label: const Text('Gallery'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save(BuildContext context, WidgetRef ref) async {
    try {
      final document = await showProgressTask(
        context: context,
        title: 'Saving document',
        task: (report) {
          return ref
              .read(documentPipelineProvider)
              .saveSession(
                session: ref.read(scanSessionProvider),
                settings: ref.read(settingsControllerProvider),
                onProgress: (progress) =>
                    report(progress.label, progress.value),
              );
        },
      );
      await ref.read(documentLibraryProvider.notifier).upsert(document);
      ref.read(scanSessionProvider.notifier).clear();
      if (context.mounted) {
        context.go('/documents/${document.id}');
      }
    } catch (_) {}
  }
}
