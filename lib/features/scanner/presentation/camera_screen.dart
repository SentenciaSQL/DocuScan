import 'dart:io';

import 'package:camera/camera.dart';
import 'package:docuscan/core/extensions/context_ext.dart';
import 'package:docuscan/core/services/app_paths.dart';
import 'package:docuscan/features/scanner/data/capture_service.dart';
import 'package:docuscan/features/scanner/presentation/scan_session_controller.dart';
import 'package:docuscan/features/settings/presentation/settings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:uuid/uuid.dart';

class CameraScreen extends ConsumerStatefulWidget {
  const CameraScreen({super.key});

  @override
  ConsumerState<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends ConsumerState<CameraScreen>
    with WidgetsBindingObserver {
  CameraController? _controller;
  List<CameraDescription> _cameras = const [];
  int _index = 0;
  bool _busy = false;
  FlashMode _flash = FlashMode.off;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _open();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    if (state == AppLifecycleState.inactive) {
      controller.dispose();
      _controller = null;
    } else if (state == AppLifecycleState.resumed) {
      _open();
    }
  }

  Future<void> _open() async {
    final allowed = await ref
        .read(captureServiceProvider)
        .ensureCameraPermission();
    if (!allowed) {
      setState(
        () => _error = 'Camera permission is required to capture pages.',
      );
      return;
    }
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        setState(() => _error = 'No camera is available on this device.');
        return;
      }
      await _bind(_cameras[_index.clamp(0, _cameras.length - 1)]);
    } catch (_) {
      setState(() => _error = 'The camera could not be started.');
    }
  }

  Future<void> _bind(CameraDescription camera) async {
    await _controller?.dispose();
    final controller = CameraController(
      camera,
      ResolutionPreset.veryHigh,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );
    _controller = controller;
    await controller.initialize();
    await controller.setFlashMode(_flash);
    if (mounted) setState(() => _error = null);
  }

  Future<void> _toggleFlash() async {
    final next = _flash == FlashMode.off ? FlashMode.torch : FlashMode.off;
    await _controller?.setFlashMode(next);
    setState(() => _flash = next);
  }

  Future<void> _switchCamera() async {
    if (_cameras.length < 2) return;
    _index = (_index + 1) % _cameras.length;
    await _bind(_cameras[_index]);
  }

  Future<void> _capture() async {
    final controller = _controller;
    if (controller == null || _busy || !controller.value.isInitialized) return;
    setState(() => _busy = true);
    try {
      final shot = await controller.takePicture();
      final paths = ref.read(appPathsProvider);
      final stored = File(
        p.join(paths.temporary.path, 'capture', '${const Uuid().v4()}.jpg'),
      );
      await stored.parent.create(recursive: true);
      await File(shot.path).copy(stored.path);
      if (ref.read(scanSessionProvider).isEmpty) {
        ref.read(scanSessionProvider.notifier).startNew();
      }
      ref.read(scanSessionProvider.notifier).addImagePaths([
        stored.path,
      ], defaultFilter: ref.read(settingsControllerProvider).imageFilter);
      if (!mounted) return;
      context.showToast('Page added');
    } catch (_) {
      if (mounted) context.showToast('The photo could not be saved.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final session = ref.watch(scanSessionProvider);
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            if (controller != null && controller.value.isInitialized)
              Center(
                child: AspectRatio(
                  aspectRatio: 1 / controller.value.aspectRatio,
                  child: CameraPreview(controller),
                ),
              )
            else
              Center(
                child: _error == null
                    ? const CircularProgressIndicator()
                    : Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          _error!,
                          style: const TextStyle(color: Colors.white),
                          textAlign: TextAlign.center,
                        ),
                      ),
              ),
            IgnorePointer(
              child: Center(
                child: Container(
                  width: 280,
                  height: 380,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white70, width: 2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 8,
              left: 8,
              child: IconButton(
                color: Colors.white,
                onPressed: () => context.pop(),
                icon: Icon(PhosphorIconsRegular.x),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: Row(
                children: [
                  IconButton(
                    color: Colors.white,
                    onPressed: _toggleFlash,
                    icon: Icon(
                      _flash == FlashMode.off
                          ? PhosphorIconsRegular.lightning
                          : PhosphorIconsFill.lightning,
                    ),
                  ),
                  if (_cameras.length > 1)
                    IconButton(
                      color: Colors.white,
                      onPressed: _switchCamera,
                      icon: Icon(PhosphorIconsRegular.cameraRotate),
                    ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 28,
              child: Column(
                children: [
                  const Text(
                    'Align the document inside the frame',
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _RoundButton(
                        icon: PhosphorIconsRegular.images,
                        onTap: () async {
                          final paths = await ref
                              .read(captureServiceProvider)
                              .pickGalleryImages();
                          if (paths.isEmpty) return;
                          ref
                              .read(scanSessionProvider.notifier)
                              .addImagePaths(
                                paths,
                                defaultFilter: ref
                                    .read(settingsControllerProvider)
                                    .imageFilter,
                              );
                        },
                      ),
                      Semantics(
                        button: true,
                        label: 'Capture page',
                        child: GestureDetector(
                          onTap: _capture,
                          child: Container(
                            width: 74,
                            height: 74,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 4),
                            ),
                            child: Center(
                              child: Container(
                                width: 58,
                                height: 58,
                                decoration: BoxDecoration(
                                  color: _busy ? Colors.white54 : Colors.white,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      _RoundButton(
                        icon: PhosphorIconsRegular.check,
                        badge: session.pages.length,
                        onTap: session.pages.isEmpty
                            ? null
                            : () => context.push('/scan/review'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.onTap, this.badge});

  final IconData icon;
  final VoidCallback? onTap;
  final int? badge;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton.filledTonal(onPressed: onTap, icon: Icon(icon)),
        if (badge != null && badge! > 0)
          Positioned(
            right: 0,
            top: 0,
            child: CircleAvatar(
              radius: 10,
              backgroundColor: context.colors.primary,
              child: Text(
                '$badge',
                style: const TextStyle(color: Colors.white, fontSize: 11),
              ),
            ),
          ),
      ],
    );
  }
}
