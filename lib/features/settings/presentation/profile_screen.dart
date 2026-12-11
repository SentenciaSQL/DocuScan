import 'package:docuscan/core/constants/app_info.dart';
import 'package:docuscan/core/extensions/context_ext.dart';
import 'package:docuscan/core/widgets/app_avatar.dart';
import 'package:docuscan/core/widgets/app_page.dart';
import 'package:docuscan/features/settings/presentation/settings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: ref.read(settingsControllerProvider).displayName,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsControllerProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: AppPage(
        child: Column(
          children: [
            const SizedBox(height: 12),
            AppAvatar(
              name: settings.greetingName.isEmpty
                  ? AppInfo.name
                  : settings.greetingName,
              size: 84,
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _controller,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Display name',
                hintText: 'How should DocuScan greet you?',
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () async {
                await ref
                    .read(settingsControllerProvider.notifier)
                    .setDisplayName(_controller.text);
                if (context.mounted) {
                  context.showToast('Name saved on this device');
                  Navigator.of(context).pop();
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
