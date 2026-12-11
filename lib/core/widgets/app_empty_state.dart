import 'package:docuscan/core/extensions/context_ext.dart';
import 'package:docuscan/core/widgets/illustrations.dart';
import 'package:material_ui/material_ui.dart';

class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.illustration = EmptyIllustrationKind.library,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final EmptyIllustrationKind illustration;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
      child: Column(
        children: [
          EmptyIllustration(kind: illustration),
          const SizedBox(height: 20),
          Text(
            title,
            style: context.texts.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: context.texts.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 20),
            FilledButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}
