import 'package:docuscan/app/theme/app_radii.dart';
import 'package:docuscan/core/extensions/context_ext.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

Future<void> showUpcomingFeatureSheet(
  BuildContext context, {
  required String title,
  required String message,
}) {
  return showModalBottomSheet<void>(
    context: context,
    builder: (context) {
      return Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          8,
          24,
          24 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: context.colors.primaryContainer,
                borderRadius: AppRadii.tile,
              ),
              child: Icon(
                PhosphorIconsRegular.camera,
                color: context.colors.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(title, style: context.texts.headlineSmall),
            const SizedBox(height: 8),
            Text(
              message,
              style: context.texts.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Got it'),
            ),
          ],
        ),
      );
    },
  );
}
