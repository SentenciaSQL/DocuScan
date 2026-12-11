import 'package:docuscan/app/theme/app_radii.dart';
import 'package:docuscan/core/extensions/context_ext.dart';
import 'package:docuscan/core/widgets/app_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
          child: Text(
            title.toUpperCase(),
            style: context.texts.labelMedium?.copyWith(letterSpacing: 0.8),
          ),
        ),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                children[i],
                if (i != children.length - 1)
                  Divider(
                    height: 1,
                    indent: 56,
                    color: context.colors.outline.withValues(alpha: 0.7),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class SettingsTile extends StatelessWidget {
  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: context.colors.primaryContainer,
          borderRadius: AppRadii.tile,
        ),
        child: Icon(icon, size: 18, color: context.colors.primary),
      ),
      title: Text(title, style: context.texts.titleSmall),
      subtitle: subtitle == null
          ? null
          : Text(subtitle!, style: context.texts.bodySmall),
      trailing:
          trailing ??
          (onTap == null
              ? null
              : Icon(
                  PhosphorIconsRegular.caretRight,
                  size: 16,
                  color: context.colors.onSurfaceVariant,
                )),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
    );
  }
}
