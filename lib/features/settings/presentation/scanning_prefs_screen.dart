import 'package:docuscan/core/extensions/context_ext.dart';
import 'package:docuscan/core/widgets/app_page.dart';
import 'package:docuscan/core/widgets/settings_group.dart';
import 'package:docuscan/features/settings/domain/app_settings.dart';
import 'package:docuscan/features/settings/presentation/settings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class ScanningPrefsScreen extends ConsumerWidget {
  const ScanningPrefsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Scanning preferences')),
      body: AppPage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'These defaults apply when a scan is saved. You can still change them per document later.',
              style: context.texts.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            RadioGroup<PdfQuality>(
              groupValue: settings.pdfQuality,
              onChanged: (value) {
                if (value != null) controller.setPdfQuality(value);
              },
              child: SettingsGroup(
                title: 'PDF quality',
                children: [
                  for (final quality in PdfQuality.values)
                    SettingsTile(
                      icon: PhosphorIconsRegular.filePdf,
                      title: quality.label,
                      subtitle: quality.hint,
                      trailing: Radio<PdfQuality>(value: quality),
                      onTap: () => controller.setPdfQuality(quality),
                    ),
                ],
              ),
            ),
            RadioGroup<PageSizePreset>(
              groupValue: settings.pageSize,
              onChanged: (value) {
                if (value != null) controller.setPageSize(value);
              },
              child: SettingsGroup(
                title: 'Page size',
                children: [
                  for (final size in PageSizePreset.values)
                    SettingsTile(
                      icon: PhosphorIconsRegular.resize,
                      title: size.label,
                      trailing: Radio<PageSizePreset>(value: size),
                      onTap: () => controller.setPageSize(size),
                    ),
                ],
              ),
            ),
            RadioGroup<DefaultImageFilter>(
              groupValue: settings.imageFilter,
              onChanged: (value) {
                if (value != null) controller.setImageFilter(value);
              },
              child: SettingsGroup(
                title: 'Image filter',
                children: [
                  for (final filter in DefaultImageFilter.values)
                    SettingsTile(
                      icon: PhosphorIconsRegular.dropHalf,
                      title: filter.label,
                      trailing: Radio<DefaultImageFilter>(value: filter),
                      onTap: () => controller.setImageFilter(filter),
                    ),
                ],
              ),
            ),
            SettingsGroup(
              title: 'Naming',
              children: [
                SettingsTile(
                  icon: PhosphorIconsRegular.textT,
                  title: 'Automatic document naming',
                  subtitle: 'Use the date and page count when you save a scan',
                  trailing: Switch(
                    value: settings.autoNameDocuments,
                    onChanged: controller.setAutoNameDocuments,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
