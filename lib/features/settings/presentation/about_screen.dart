import 'package:docuscan/core/constants/app_info.dart';
import 'package:docuscan/core/extensions/context_ext.dart';
import 'package:docuscan/core/widgets/app_page.dart';
import 'package:docuscan/core/widgets/illustrations.dart';
import 'package:docuscan/core/widgets/settings_group.dart';
import 'package:docuscan/features/settings/presentation/settings_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final packageInfo = ref.watch(packageInfoProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: AppPage(
        child: Column(
          children: [
            const BrandMark(size: 56),
            const SizedBox(height: 12),
            Text(AppInfo.name, style: context.texts.headlineSmall),
            Text(AppInfo.tagline, style: context.texts.bodySmall),
            const SizedBox(height: 8),
            packageInfo.when(
              data: (info) => Text(
                'Version ${info.version} (${info.buildNumber})',
                style: context.texts.bodySmall,
              ),
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const Text('Version 1.0.0'),
            ),
            SettingsGroup(
              title: 'Legal',
              children: [
                SettingsTile(
                  icon: PhosphorIconsRegular.shieldCheck,
                  title: 'Privacy policy',
                  onTap: () => context.push('/settings/privacy'),
                ),
                SettingsTile(
                  icon: PhosphorIconsRegular.article,
                  title: 'Terms and conditions',
                  onTap: () => context.push('/settings/terms'),
                ),
                SettingsTile(
                  icon: PhosphorIconsRegular.fileText,
                  title: 'Open-source licenses',
                  onTap: () => showLicensePage(
                    context: context,
                    applicationName: AppInfo.name,
                    applicationLegalese: 'Documents stay on this device.',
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
