import 'package:docuscan/features/settings/domain/app_settings.dart';
import 'package:equatable/equatable.dart';

class PageEdits extends Equatable {
  const PageEdits({
    this.rotationTurns = 0,
    this.filter = DefaultImageFilter.original,
    this.brightness = 1,
    this.contrast = 1,
  });

  final int rotationTurns;
  final DefaultImageFilter filter;
  final double brightness;
  final double contrast;

  bool get isIdentity =>
      rotationTurns % 4 == 0 &&
      filter == DefaultImageFilter.original &&
      brightness == 1 &&
      contrast == 1;

  PageEdits copyWith({
    int? rotationTurns,
    DefaultImageFilter? filter,
    double? brightness,
    double? contrast,
  }) {
    return PageEdits(
      rotationTurns: rotationTurns ?? this.rotationTurns,
      filter: filter ?? this.filter,
      brightness: brightness ?? this.brightness,
      contrast: contrast ?? this.contrast,
    );
  }

  @override
  List<Object?> get props => [rotationTurns, filter, brightness, contrast];
}

class ScanPage extends Equatable {
  const ScanPage({
    required this.id,
    required this.sourcePath,
    required this.displayPath,
    this.edits = const PageEdits(),
    this.ocrText = '',
  });

  final String id;
  final String sourcePath;
  final String displayPath;
  final PageEdits edits;
  final String ocrText;

  ScanPage copyWith({String? displayPath, PageEdits? edits, String? ocrText}) {
    return ScanPage(
      id: id,
      sourcePath: sourcePath,
      displayPath: displayPath ?? this.displayPath,
      edits: edits ?? this.edits,
      ocrText: ocrText ?? this.ocrText,
    );
  }

  @override
  List<Object?> get props => [id, sourcePath, displayPath, edits, ocrText];
}
