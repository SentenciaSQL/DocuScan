import 'package:docuscan/app/theme/app_radii.dart';
import 'package:docuscan/core/extensions/context_ext.dart';
import 'package:docuscan/core/widgets/app_card.dart';
import 'package:material_ui/material_ui.dart';

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: context.colors.primaryContainer,
                borderRadius: AppRadii.tile,
              ),
              child: Icon(icon, size: 16, color: context.colors.primary),
            ),
            const SizedBox(height: 14),
            Text(value, style: context.texts.headlineSmall),
            const SizedBox(height: 2),
            Text(label, style: context.texts.bodySmall),
          ],
        ),
      ),
    );
  }
}
