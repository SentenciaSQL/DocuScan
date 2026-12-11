import 'package:docuscan/core/extensions/context_ext.dart';
import 'package:docuscan/core/widgets/app_page.dart';
import 'package:docuscan/core/widgets/settings_group.dart';
import 'package:docuscan/features/settings/domain/app_settings.dart';
import 'package:docuscan/features/settings/presentation/settings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class OcrPrefsScreen extends ConsumerWidget {
  const OcrPrefsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Text recognition')),
      body: AppPage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'OCR runs on the device with Google ML Kit. English, Spanish, French, and Portuguese share the Latin recognizer.',
              style: context.texts.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            RadioGroup<OcrLanguage>(
              groupValue: settings.ocrLanguage,
              onChanged: (value) {
                if (value != null) controller.setOcrLanguage(value);
              },
              child: SettingsGroup(
                title: 'Language',
                children: [
                  for (final language in OcrLanguage.values)
                    SettingsTile(
                      icon: PhosphorIconsRegular.translate,
                      title: language.label,
                      trailing: Radio<OcrLanguage>(value: language),
                      onTap: () => controller.setOcrLanguage(language),
                    ),
                ],
              ),
            ),
            SettingsGroup(
              title: 'Processing',
              children: [
                SettingsTile(
                  icon: PhosphorIconsRegular.magicWand,
                  title: 'Automatic OCR after scanning',
                  subtitle: 'Extract text as soon as a document is saved',
                  trailing: Switch(
                    value: settings.autoOcr,
                    onChanged: controller.setAutoOcr,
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
