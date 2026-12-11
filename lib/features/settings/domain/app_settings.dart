import 'package:equatable/equatable.dart';

enum AppThemeMode { system, light, dark }

enum PdfQuality { low, medium, high }

enum PageSizePreset { a4, letter, legal, original }

enum DefaultImageFilter { original, enhance, grayscale, blackAndWhite }

enum OcrLanguage { english, spanish, french, portuguese }

enum DocumentViewMode { grid, list }

enum DocumentSort { name, createdAt, modifiedAt }

class AppSettings extends Equatable {
  const AppSettings({
    required this.displayName,
    required this.themeMode,
    required this.pdfQuality,
    required this.pageSize,
    required this.imageFilter,
    required this.autoNameDocuments,
    required this.ocrLanguage,
    required this.autoOcr,
    required this.viewMode,
    required this.sort,
    required this.biometricLock,
  });

  static const defaults = AppSettings(
    displayName: '',
    themeMode: AppThemeMode.system,
    pdfQuality: PdfQuality.medium,
    pageSize: PageSizePreset.a4,
    imageFilter: DefaultImageFilter.enhance,
    autoNameDocuments: true,
    ocrLanguage: OcrLanguage.english,
    autoOcr: true,
    viewMode: DocumentViewMode.grid,
    sort: DocumentSort.createdAt,
    biometricLock: false,
  );

  final String displayName;
  final AppThemeMode themeMode;
  final PdfQuality pdfQuality;
  final PageSizePreset pageSize;
  final DefaultImageFilter imageFilter;
  final bool autoNameDocuments;
  final OcrLanguage ocrLanguage;
  final bool autoOcr;
  final DocumentViewMode viewMode;
  final DocumentSort sort;
  final bool biometricLock;

  String get greetingName => displayName.trim();

  AppSettings copyWith({
    String? displayName,
    AppThemeMode? themeMode,
    PdfQuality? pdfQuality,
    PageSizePreset? pageSize,
    DefaultImageFilter? imageFilter,
    bool? autoNameDocuments,
    OcrLanguage? ocrLanguage,
    bool? autoOcr,
    DocumentViewMode? viewMode,
    DocumentSort? sort,
    bool? biometricLock,
  }) {
    return AppSettings(
      displayName: displayName ?? this.displayName,
      themeMode: themeMode ?? this.themeMode,
      pdfQuality: pdfQuality ?? this.pdfQuality,
      pageSize: pageSize ?? this.pageSize,
      imageFilter: imageFilter ?? this.imageFilter,
      autoNameDocuments: autoNameDocuments ?? this.autoNameDocuments,
      ocrLanguage: ocrLanguage ?? this.ocrLanguage,
      autoOcr: autoOcr ?? this.autoOcr,
      viewMode: viewMode ?? this.viewMode,
      sort: sort ?? this.sort,
      biometricLock: biometricLock ?? this.biometricLock,
    );
  }

  Map<String, dynamic> toJson() => {
    'displayName': displayName,
    'themeMode': themeMode.name,
    'pdfQuality': pdfQuality.name,
    'pageSize': pageSize.name,
    'imageFilter': imageFilter.name,
    'autoNameDocuments': autoNameDocuments,
    'ocrLanguage': ocrLanguage.name,
    'autoOcr': autoOcr,
    'viewMode': viewMode.name,
    'sort': sort.name,
    'biometricLock': biometricLock,
  };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      displayName: json['displayName'] as String? ?? defaults.displayName,
      themeMode: _enum(
        AppThemeMode.values,
        json['themeMode'],
        defaults.themeMode,
      ),
      pdfQuality: _enum(
        PdfQuality.values,
        json['pdfQuality'],
        defaults.pdfQuality,
      ),
      pageSize: _enum(
        PageSizePreset.values,
        json['pageSize'],
        defaults.pageSize,
      ),
      imageFilter: _enum(
        DefaultImageFilter.values,
        json['imageFilter'],
        defaults.imageFilter,
      ),
      autoNameDocuments:
          json['autoNameDocuments'] as bool? ?? defaults.autoNameDocuments,
      ocrLanguage: _enum(
        OcrLanguage.values,
        json['ocrLanguage'],
        defaults.ocrLanguage,
      ),
      autoOcr: json['autoOcr'] as bool? ?? defaults.autoOcr,
      viewMode: _enum(
        DocumentViewMode.values,
        json['viewMode'],
        defaults.viewMode,
      ),
      sort: _enum(DocumentSort.values, json['sort'], defaults.sort),
      biometricLock: json['biometricLock'] as bool? ?? defaults.biometricLock,
    );
  }

  static T _enum<T extends Enum>(List<T> values, Object? raw, T fallback) {
    if (raw is! String) return fallback;
    for (final value in values) {
      if (value.name == raw) return value;
    }
    return fallback;
  }

  @override
  List<Object?> get props => [
    displayName,
    themeMode,
    pdfQuality,
    pageSize,
    imageFilter,
    autoNameDocuments,
    ocrLanguage,
    autoOcr,
    viewMode,
    sort,
    biometricLock,
  ];
}

extension AppThemeModeX on AppThemeMode {
  String get label => switch (this) {
    AppThemeMode.system => 'System default',
    AppThemeMode.light => 'Light',
    AppThemeMode.dark => 'Dark',
  };
}

extension PdfQualityX on PdfQuality {
  String get label => switch (this) {
    PdfQuality.low => 'Low',
    PdfQuality.medium => 'Medium',
    PdfQuality.high => 'High',
  };

  String get hint => switch (this) {
    PdfQuality.low => 'Smaller files, faster sharing',
    PdfQuality.medium => 'Balanced quality and size',
    PdfQuality.high => 'Best print quality',
  };
}

extension PageSizePresetX on PageSizePreset {
  String get label => switch (this) {
    PageSizePreset.a4 => 'A4',
    PageSizePreset.letter => 'Letter',
    PageSizePreset.legal => 'Legal',
    PageSizePreset.original => 'Original image size',
  };
}

extension DefaultImageFilterX on DefaultImageFilter {
  String get label => switch (this) {
    DefaultImageFilter.original => 'Original',
    DefaultImageFilter.enhance => 'Document enhance',
    DefaultImageFilter.grayscale => 'Grayscale',
    DefaultImageFilter.blackAndWhite => 'Black and white',
  };
}

extension OcrLanguageX on OcrLanguage {
  String get label => switch (this) {
    OcrLanguage.english => 'English',
    OcrLanguage.spanish => 'Spanish',
    OcrLanguage.french => 'French',
    OcrLanguage.portuguese => 'Portuguese',
  };

  String get mlKitScript => 'latin';
}

extension DocumentSortX on DocumentSort {
  String get label => switch (this) {
    DocumentSort.name => 'Name',
    DocumentSort.createdAt => 'Date created',
    DocumentSort.modifiedAt => 'Date modified',
  };
}
