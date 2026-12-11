import 'package:docuscan/app/router/app_router.dart';
import 'package:docuscan/app/theme/app_theme.dart';
import 'package:docuscan/core/constants/app_info.dart';
import 'package:docuscan/core/widgets/app_lock_gate.dart';
import 'package:docuscan/features/settings/presentation/settings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class DocuScanApp extends ConsumerWidget {
  const DocuScanApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final settings = ref.watch(settingsControllerProvider);

    return MaterialApp.router(
      title: AppInfo.name,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeModeFrom(settings.themeMode),
      routerConfig: router,
      builder: (context, child) {
        return AppLockGate(child: child ?? const SizedBox.shrink());
      },
    );
  }
}
