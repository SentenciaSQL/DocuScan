import 'dart:io';
import 'dart:typed_data';

import 'package:crop_your_image/crop_your_image.dart';
import 'package:docuscan/core/services/app_paths.dart';
import 'package:docuscan/features/scanner/presentation/scan_session_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

class CropScreen extends ConsumerStatefulWidget {
  const CropScreen({super.key, required this.pageId});

  final String pageId;

  @override
  ConsumerState<CropScreen> createState() => _CropScreenState();
}

class _CropScreenState extends ConsumerState<CropScreen> {
  final _controller = CropController();
  Uint8List? _bytes;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final page = ref.read(scanSessionProvider.notifier).pageById(widget.pageId);
    if (page != null) {
      File(page.displayPath).readAsBytes().then((value) {
        if (mounted) setState(() => _bytes = value);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crop'),
        actions: [
          TextButton(
            onPressed: _bytes == null || _busy
                ? null
                : () {
                    setState(() => _busy = true);
                    _controller.crop();
                  },
            child: const Text('Apply'),
          ),
        ],
      ),
      body: _bytes == null
          ? const Center(child: CircularProgressIndicator())
          : Crop(
              image: _bytes!,
              controller: _controller,
              onCropped: (result) async {
                switch (result) {
                  case CropSuccess(:final croppedImage):
                    final path = p.join(
                      ref.read(appPathsProvider).temporary.path,
                      'crop-${const Uuid().v4()}.jpg',
                    );
                    await File(path).writeAsBytes(croppedImage, flush: true);
                    final page = ref
                        .read(scanSessionProvider.notifier)
                        .pageById(widget.pageId);
                    if (page != null) {
                      ref
                          .read(scanSessionProvider.notifier)
                          .updatePage(page.copyWith(displayPath: path));
                    }
                    if (context.mounted) context.pop(path);
                  case CropFailure():
                    setState(() => _busy = false);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Cropping failed')),
                      );
                    }
                }
              },
            ),
    );
  }
}
