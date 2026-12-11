import 'package:docuscan/core/constants/app_info.dart';
import 'package:docuscan/core/extensions/context_ext.dart';
import 'package:docuscan/core/widgets/app_avatar.dart';
import 'package:docuscan/core/widgets/app_card.dart';
import 'package:docuscan/core/widgets/app_page.dart';
import 'package:docuscan/core/widgets/settings_group.dart';
import 'package:docuscan/core/services/biometric_lock.dart';
import 'package:docuscan/features/settings/domain/app_settings.dart';
import 'package:docuscan/features/settings/presentation/settings_controller.dart';
import 'package:docuscan/features/subscription/data/local_subscription_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

final packageInfoProvider = FutureProvider<PackageInfo>((ref) {
  return PackageInfo.fromPlatform();
});

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final subscription = ref.watch(subscriptionSnapshotProvider);
    final packageInfo = ref.watch(packageInfoProvider);
    final name = settings.greetingName;

    return AppPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Settings', style: context.texts.headlineMedium),
          const SizedBox(height: 16),
          AppCard(
            onTap: () => context.push('/settings/profile'),
            child: Row(
              children: [
                AppAvatar(name: name.isEmpty ? AppInfo.name : name, size: 52),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name.isEmpty ? 'Add your name' : name,
                        style: context.texts.titleMedium,
                      ),
                      Text(
                        'Personalize greetings on Home',
                        style: context.texts.bodySmall,
                      ),
                    ],
                  ),
                ),
                Icon(
                  PhosphorIconsRegular.caretRight,
                  size: 16,
                  color: context.colors.onSurfaceVariant,
                ),
              ],
            ),
          ),
          SettingsGroup(
            title: 'Appearance',
            children: [
              SettingsTile(
                icon: PhosphorIconsRegular.palette,
                title: 'Theme',
                subtitle: settings.themeMode.label,
                onTap: () => context.push('/settings/appearance'),
              ),
            ],
          ),
          SettingsGroup(
            title: 'Scanning',
            children: [
              SettingsTile(
                icon: PhosphorIconsRegular.slidersHorizontal,
                title: 'Scanning preferences',
                subtitle:
                    '${settings.pageSize.label} · ${settings.pdfQuality.label} quality',
                onTap: () => context.push('/settings/scanning'),
              ),
              SettingsTile(
                icon: PhosphorIconsRegular.translate,
                title: 'Text recognition',
                subtitle: settings.ocrLanguage.label,
                onTap: () => context.push('/settings/ocr'),
              ),
            ],
          ),
          SettingsGroup(
            title: 'Library',
            children: [
              SettingsTile(
                icon: PhosphorIconsRegular.hardDrives,
                title: 'Storage',
                subtitle: 'Local files, cache, and cleanup',
                onTap: () => context.push('/settings/storage'),
              ),
            ],
          ),
          SettingsGroup(
            title: 'Privacy',
            children: [
              SettingsTile(
                icon: PhosphorIconsRegular.lock,
                title: 'App lock',
                subtitle: settings.biometricLock
                    ? 'Require Face ID, Touch ID, or passcode'
                    : 'Lock the library when you leave the app',
                trailing: Switch(
                  value: settings.biometricLock,
                  onChanged: (value) async {
                    final service = ref.read(biometricLockServiceProvider);
                    if (value) {
                      final available = await service.isAvailable();
                      if (!available) {
                        if (context.mounted) {
                          context.showToast(
                            'This device does not support app lock.',
                          );
                        }
                        return;
                      }
                      final ok = await service.authenticate(
                        reason: 'Confirm to turn on DocuScan lock.',
                      );
                      if (!ok) return;
                    }
                    await ref
                        .read(settingsControllerProvider.notifier)
                        .setBiometricLock(value);
                  },
                ),
              ),
            ],
          ),
          SettingsGroup(
            title: 'About',
            children: [
              SettingsTile(
                icon: PhosphorIconsRegular.info,
                title: 'DocuScan',
                subtitle: packageInfo.when(
                  data: (info) =>
                      'Version ${info.version} (${info.buildNumber})',
                  loading: () => 'Version ${AppInfo.name}',
                  error: (_, _) => 'Version 1.0.0',
                ),
                onTap: () => context.push('/settings/about'),
              ),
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
            ],
          ),
          const SizedBox(height: 18),
          AppCard(
            color: context.colors.primaryContainer.withValues(alpha: 0.55),
            child: Row(
              children: [
                Icon(
                  PhosphorIconsRegular.sparkle,
                  color: context.colors.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'You are on the ${subscription.tierId} plan. Core scanning, OCR, and local storage stay available. Plus features will plug into this same subscription layer later.',
                    style: context.texts.bodySmall?.copyWith(
                      color: context.colors.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Center(child: Text(AppInfo.tagline, style: context.texts.bodySmall)),
        ],
      ),
    );
  }
}
