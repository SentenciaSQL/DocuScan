import 'package:docuscan/core/extensions/context_ext.dart';
import 'package:docuscan/core/widgets/app_card.dart';
import 'package:docuscan/core/widgets/app_page.dart';
import 'package:docuscan/features/settings/domain/app_settings.dart';
import 'package:docuscan/features/settings/presentation/settings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class AppearanceScreen extends ConsumerWidget {
  const AppearanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(settingsControllerProvider).themeMode;
    return Scaffold(
      appBar: AppBar(title: const Text('Appearance')),
      body: AppPage(
        child: RadioGroup<AppThemeMode>(
          groupValue: selected,
          onChanged: (value) {
            if (value != null) {
              ref.read(settingsControllerProvider.notifier).setThemeMode(value);
            }
          },
          child: Column(
            children: [
              for (final mode in AppThemeMode.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    bordered: selected == mode,
                    onTap: () => ref
                        .read(settingsControllerProvider.notifier)
                        .setThemeMode(mode),
                    child: Row(
                      children: [
                        Icon(switch (mode) {
                          AppThemeMode.system =>
                            PhosphorIconsRegular.deviceMobile,
                          AppThemeMode.light => PhosphorIconsRegular.sun,
                          AppThemeMode.dark => PhosphorIconsRegular.moon,
                        }, color: context.colors.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(mode.label, style: context.texts.titleSmall),
                              Text(switch (mode) {
                                AppThemeMode.system =>
                                  'Follow the phone light or dark setting',
                                AppThemeMode.light =>
                                  'Soft off-white surfaces and teal accents',
                                AppThemeMode.dark =>
                                  'Deep navy surfaces for low light',
                              }, style: context.texts.bodySmall),
                            ],
                          ),
                        ),
                        Radio<AppThemeMode>(value: mode),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
