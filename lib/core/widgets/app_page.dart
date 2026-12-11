import 'package:docuscan/app/theme/app_spacing.dart';
import 'package:docuscan/core/extensions/context_ext.dart';
import 'package:material_ui/material_ui.dart';

class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.child,
    this.padding,
    this.scrollable = true,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final content = Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
        child: Padding(padding: padding ?? context.pagePadding, child: child),
      ),
    );
    if (!scrollable) return content;
    return SingleChildScrollView(child: content);
  }
}
