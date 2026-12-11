import 'package:docuscan/app/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

extension DocuScanContext on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => theme.colorScheme;
  TextTheme get texts => theme.textTheme;
  bool get isDark => theme.brightness == Brightness.dark;

  EdgeInsets get pagePadding => EdgeInsets.fromLTRB(
    AppSpacing.page,
    AppSpacing.sm,
    AppSpacing.page,
    AppSpacing.lg + MediaQuery.paddingOf(this).bottom,
  );

  void showToast(String message) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
