import 'package:docuscan/app/theme/app_radii.dart';
import 'package:docuscan/app/theme/app_spacing.dart';
import 'package:docuscan/core/extensions/context_ext.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: DocuScanNavBar(
        index: navigationShell.currentIndex,
        onSelect: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
      ),
    );
  }
}

class DocuScanNavBar extends StatelessWidget {
  const DocuScanNavBar({
    super.key,
    required this.index,
    required this.onSelect,
  });

  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Material(
      color: context.colors.surface,
      elevation: context.isDark ? 0 : 8,
      shadowColor: context.colors.onSurface.withValues(alpha: 0.08),
      child: Container(
        padding: EdgeInsets.fromLTRB(
          8,
          8,
          8,
          8 + (bottom > 0 ? bottom - 4 : 8),
        ),
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: context.colors.outline.withValues(alpha: 0.7),
            ),
          ),
        ),
        child: Row(
          children: [
            _NavItem(
              selected: index == 0,
              icon: PhosphorIconsRegular.house,
              selectedIcon: PhosphorIconsFill.house,
              label: 'Home',
              onTap: () => onSelect(0),
            ),
            _NavItem(
              selected: index == 1,
              icon: PhosphorIconsRegular.files,
              selectedIcon: PhosphorIconsFill.files,
              label: 'Documents',
              onTap: () => onSelect(1),
            ),
            _ScanNavButton(selected: index == 2, onTap: () => onSelect(2)),
            _NavItem(
              selected: index == 3,
              icon: PhosphorIconsRegular.gearSix,
              selectedIcon: PhosphorIconsFill.gearSix,
              label: 'Settings',
              onTap: () => onSelect(3),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScanNavButton extends StatelessWidget {
  const _ScanNavButton({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: selected
                    ? context.colors.primary
                    : context.colors.primary,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: context.colors.primary.withValues(alpha: 0.28),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Icon(
                PhosphorIconsFill.scan,
                color: context.colors.onPrimary,
                size: 26,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Scan',
              style: context.texts.labelMedium?.copyWith(
                color: selected
                    ? context.colors.primary
                    : context.colors.onSurfaceVariant,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.selected,
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? context.colors.primary
        : context.colors.onSurfaceVariant;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.tile,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(selected ? selectedIcon : icon, color: color, size: 22),
              const SizedBox(height: 4),
              Text(
                label,
                style: context.texts.labelMedium?.copyWith(
                  color: color,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
