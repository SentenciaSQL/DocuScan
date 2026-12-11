import 'package:docuscan/core/extensions/context_ext.dart';
import 'package:docuscan/core/widgets/app_card.dart';
import 'package:docuscan/core/widgets/app_page.dart';
import 'package:docuscan/core/widgets/coming_soon_sheet.dart';
import 'package:docuscan/core/widgets/illustrations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class ScanHubScreen extends StatelessWidget {
  const ScanHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
                  height: 280,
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
                        size: 180,
                      ),
                      Positioned(
                        top: 16,
                        left: 16,
                        right: 16,
                        child: Row(
                          children: [
                            _ViewfinderChip(
                              icon: PhosphorIconsRegular.lightning,
                              label: 'Flash',
                            ),
                            const Spacer(),
                            _ViewfinderChip(
                              icon: PhosphorIconsRegular.cameraRotate,
                              label: 'Flip',
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        bottom: 18,
                        child: Text(
                          'Align the document inside the frame',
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
                  onPressed: () => showUpcomingFeatureSheet(
                    context,
                    title: 'Camera capture is next',
                    message: 'Phase 2 opens the device camera with flash, gallery import, edge detection, and multi-page capture. This screen is the home for that workflow.',
                  ),
                  icon: Icon(PhosphorIconsFill.camera, size: 18),
                  label: const Text('Open camera'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => showUpcomingFeatureSheet(
                    context,
                    title: 'Gallery import is next',
                    message: 'You will be able to pick photos from the gallery and run the same crop and enhance tools as a live capture.',
                  ),
                  icon: Icon(PhosphorIconsRegular.images, size: 18),
                  label: const Text('Choose from gallery'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text('How a scan will work', style: context.texts.titleMedium),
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

class _ViewfinderChip extends StatelessWidget {
  const _ViewfinderChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 12),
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
