import 'package:docuscan/core/services/preferences_service.dart';
import 'package:docuscan/features/settings/domain/app_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.read(preferencesServiceProvider).load();

  Future<void> update(AppSettings Function(AppSettings current) change) async {
    final next = change(state);
    state = next;
    await ref.read(preferencesServiceProvider).save(next);
  }

  Future<void> setDisplayName(String value) =>
      update((current) => current.copyWith(displayName: value.trim()));

  Future<void> setThemeMode(AppThemeMode value) =>
      update((current) => current.copyWith(themeMode: value));

  Future<void> setPdfQuality(PdfQuality value) =>
      update((current) => current.copyWith(pdfQuality: value));

  Future<void> setPageSize(PageSizePreset value) =>
      update((current) => current.copyWith(pageSize: value));

  Future<void> setImageFilter(DefaultImageFilter value) =>
      update((current) => current.copyWith(imageFilter: value));

  Future<void> setAutoNameDocuments(bool value) =>
      update((current) => current.copyWith(autoNameDocuments: value));

  Future<void> setOcrLanguage(OcrLanguage value) =>
      update((current) => current.copyWith(ocrLanguage: value));

  Future<void> setAutoOcr(bool value) =>
      update((current) => current.copyWith(autoOcr: value));

  Future<void> setViewMode(DocumentViewMode value) =>
      update((current) => current.copyWith(viewMode: value));

  Future<void> setSort(DocumentSort value) =>
      update((current) => current.copyWith(sort: value));

  Future<void> setBiometricLock(bool value) =>
      update((current) => current.copyWith(biometricLock: value));
}

final settingsControllerProvider =
    NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

ThemeMode themeModeFrom(AppThemeMode mode) => switch (mode) {
  AppThemeMode.system => ThemeMode.system,
  AppThemeMode.light => ThemeMode.light,
  AppThemeMode.dark => ThemeMode.dark,
};
