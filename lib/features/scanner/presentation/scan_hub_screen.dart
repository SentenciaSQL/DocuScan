import 'package:docuscan/core/extensions/context_ext.dart';
import 'package:docuscan/core/widgets/app_card.dart';
import 'package:docuscan/core/widgets/app_page.dart';
import 'package:docuscan/core/widgets/illustrations.dart';
import 'package:docuscan/features/scanner/presentation/scan_actions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class ScanHubScreen extends ConsumerWidget {
  const ScanHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Scan', style: context.texts.headlineMedium),
          const SizedBox(height: 6),
          Text(
            'Line up the page, capture, then refine. Multi-page documents stay together.',
            style: context.texts.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 22),
          AppCard(
            color: context.colors.surfaceContainerLow,
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                Container(
                  height: 220,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFF101820),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const EmptyIllustration(
                        kind: EmptyIllustrationKind.scan,
                        size: 160,
                      ),
                      Positioned(
                        bottom: 18,
                        child: Text(
                          'Automatic edges on Android (ML Kit) and iOS (VisionKit)',
                          textAlign: TextAlign.center,
                          style: context.texts.bodySmall?.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: () => captureAndOpenReview(context, ref),
                  icon: Icon(PhosphorIconsFill.scan, size: 18),
                  label: const Text('Scan document'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => importImagesAndOpenReview(context, ref),
                  icon: Icon(PhosphorIconsRegular.images, size: 18),
                  label: const Text('Choose from gallery'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => openManualCamera(context, ref),
                  icon: Icon(PhosphorIconsRegular.camera, size: 18),
                  label: const Text('Manual camera'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => importFilesAndOpenReview(context, ref),
                  icon: Icon(PhosphorIconsRegular.fileImage, size: 18),
                  label: const Text('Import image files'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text('How a scan works', style: context.texts.titleMedium),
          const SizedBox(height: 10),
          const _StepTile(
            index: '1',
            title: 'Capture pages',
            body: 'Photograph each page or import from the gallery.',
          ),
          const _StepTile(
            index: '2',
            title: 'Crop and enhance',
            body: 'Adjust edges, rotate, and apply a document filter.',
          ),
          const _StepTile(
            index: '3',
            title: 'Recognize and save',
            body: 'Extract text locally, then generate a PDF in your library.',
          ),
        ],
      ),
    );
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({
    required this.index,
    required this.title,
    required this.body,
  });

  final String index;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: context.colors.primaryContainer,
              foregroundColor: context.colors.primary,
              child: Text(index, style: context.texts.titleSmall),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: context.texts.titleSmall),
                  Text(body, style: context.texts.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
