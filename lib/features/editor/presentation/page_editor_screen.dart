import 'dart:io';

import 'package:docuscan/core/extensions/context_ext.dart';
import 'package:docuscan/features/scanner/domain/scan_page.dart';
import 'package:docuscan/features/scanner/presentation/scan_session_controller.dart';
import 'package:docuscan/features/settings/domain/app_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class PageEditorScreen extends ConsumerStatefulWidget {
  const PageEditorScreen({super.key, required this.pageId});

  final String pageId;

  @override
  ConsumerState<PageEditorScreen> createState() => _PageEditorScreenState();
}

class _PageEditorScreenState extends ConsumerState<PageEditorScreen> {
  final _history = <PageEdits>[];
  final _redo = <PageEdits>[];
  PageEdits _edits = const PageEdits();
  late String _path;

  @override
  void initState() {
    super.initState();
    final page = ref.read(scanSessionProvider.notifier).pageById(widget.pageId);
    _edits = page?.edits ?? const PageEdits();
    _path = page?.displayPath ?? '';
    _history.add(_edits);
  }

  void _commit(PageEdits next) {
    setState(() {
      _edits = next;
      _history.add(next);
      _redo.clear();
    });
  }

  void _undo() {
    if (_history.length < 2) return;
    setState(() {
      _redo.add(_history.removeLast());
      _edits = _history.last;
    });
  }

  void _redoAction() {
    if (_redo.isEmpty) return;
    setState(() {
      final next = _redo.removeLast();
      _history.add(next);
      _edits = next;
    });
  }

  ColorFilter? _previewFilter() {
    final brightness = _edits.brightness;
    final contrast = _edits.contrast;
    List<double>? matrix;
    switch (_edits.filter) {
      case DefaultImageFilter.original:
        if (brightness == 1 && contrast == 1) return null;
      case DefaultImageFilter.enhance:
        matrix = _contrastBrightness(1.2 * contrast, 1.04 * brightness);
      case DefaultImageFilter.grayscale:
        matrix = const [
          0.2126,
          0.7152,
          0.0722,
          0,
          0,
          0.2126,
          0.7152,
          0.0722,
          0,
          0,
          0.2126,
          0.7152,
          0.0722,
          0,
          0,
          0,
          0,
          0,
          1,
          0,
        ];
      case DefaultImageFilter.blackAndWhite:
        matrix = const [
          1.6,
          1.6,
          1.6,
          0,
          -180,
          1.6,
          1.6,
          1.6,
          0,
          -180,
          1.6,
          1.6,
          1.6,
          0,
          -180,
          0,
          0,
          0,
          1,
          0,
        ];
    }
    matrix ??= _contrastBrightness(contrast, brightness);
    return ColorFilter.matrix(matrix);
  }

  List<double> _contrastBrightness(double contrast, double brightness) {
    final c = contrast;
    final t = (1 - c) / 2 * 255;
    final b = (brightness - 1) * 80;
    return [
      c,
      0,
      0,
      0,
      t + b,
      0,
      c,
      0,
      0,
      t + b,
      0,
      0,
      c,
      0,
      t + b,
      0,
      0,
      0,
      1,
      0,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final page = ref
        .watch(scanSessionProvider.notifier)
        .pageById(widget.pageId);
    if (page == null) {
      return const Scaffold(body: Center(child: Text('Page not found')));
    }
    final filter = _previewFilter();
    Widget preview = Image.file(
      File(_path),
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) =>
          const Center(child: Icon(Icons.broken_image_outlined)),
    );
    if (filter != null) {
      preview = ColorFiltered(colorFilter: filter, child: preview);
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit page'),
        actions: [
          IconButton(
            tooltip: 'Undo',
            onPressed: _history.length > 1 ? _undo : null,
            icon: Icon(PhosphorIconsRegular.arrowCounterClockwise),
          ),
          IconButton(
            tooltip: 'Redo',
            onPressed: _redo.isEmpty ? null : _redoAction,
            icon: Icon(PhosphorIconsRegular.arrowClockwise),
          ),
          TextButton(
            onPressed: () {
              ref
                  .read(scanSessionProvider.notifier)
                  .updatePage(page.copyWith(edits: _edits, displayPath: _path));
              context.pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: RotatedBox(
                quarterTurns: _edits.rotationTurns % 4,
                child: preview,
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                for (final item in DefaultImageFilter.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(item.label),
                      selected: _edits.filter == item,
                      onSelected: (_) => _commit(_edits.copyWith(filter: item)),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => _commit(
                    _edits.copyWith(rotationTurns: _edits.rotationTurns - 1),
                  ),
                  icon: Icon(PhosphorIconsRegular.arrowUUpLeft),
                ),
                IconButton(
                  onPressed: () => _commit(
                    _edits.copyWith(rotationTurns: _edits.rotationTurns + 1),
                  ),
                  icon: Icon(PhosphorIconsRegular.arrowUUpRight),
                ),
                FilledButton.tonal(
                  onPressed: () async {
                    final result = await context.push<String>(
                      '/scan/crop/${widget.pageId}',
                    );
                    if (result != null) {
                      setState(() => _path = result);
                    }
                  },
                  child: const Text('Crop'),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => _commit(const PageEdits()),
                  child: const Text('Reset'),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Column(
              children: [
                _SliderRow(
                  label: 'Brightness',
                  value: _edits.brightness,
                  onChanged: (value) => setState(() {
                    _edits = _edits.copyWith(brightness: value);
                  }),
                  onCommit: (value) =>
                      _commit(_edits.copyWith(brightness: value)),
                ),
                _SliderRow(
                  label: 'Contrast',
                  value: _edits.contrast,
                  onChanged: (value) => setState(() {
                    _edits = _edits.copyWith(contrast: value);
                  }),
                  onCommit: (value) =>
                      _commit(_edits.copyWith(contrast: value)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.onCommit,
  });

  final String label;
  final double value;
  final ValueChanged<double> onChanged;
  final ValueChanged<double> onCommit;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 88,
          child: Text(label, style: context.texts.labelMedium),
        ),
        Expanded(
          child: Slider(
            min: 0.55,
            max: 1.55,
            value: value.clamp(0.55, 1.55),
            onChanged: onChanged,
            onChangeEnd: onCommit,
          ),
        ),
      ],
    );
  }
}
