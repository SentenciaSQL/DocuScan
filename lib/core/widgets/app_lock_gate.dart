import 'package:docuscan/core/services/biometric_lock.dart';
import 'package:docuscan/core/widgets/illustrations.dart';
import 'package:docuscan/features/settings/presentation/settings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class AppLockGate extends ConsumerStatefulWidget {
  const AppLockGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends ConsumerState<AppLockGate>
    with WidgetsBindingObserver {
  var _locked = false;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _lockIfNeeded());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final enabled = ref.read(settingsControllerProvider).biometricLock;
    if (!enabled) return;
    if (state == AppLifecycleState.hidden) {
      setState(() => _locked = true);
    } else if (state == AppLifecycleState.resumed && _locked) {
      _unlock();
    }
  }

  void _lockIfNeeded() {
    if (ref.read(settingsControllerProvider).biometricLock) {
      setState(() => _locked = true);
      _unlock();
    }
  }

  Future<void> _unlock() async {
    if (_busy) return;
    setState(() => _busy = true);
    final ok = await ref
        .read(biometricLockServiceProvider)
        .authenticate(reason: 'Unlock DocuScan to open your documents.');
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (ok) _locked = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(settingsControllerProvider, (previous, next) {
      if (next.biometricLock && previous?.biometricLock == false) {
        setState(() => _locked = false);
      }
      if (!next.biometricLock) {
        setState(() => _locked = false);
      }
    });

    if (!_locked) return widget.child;

    return Stack(
      children: [
        widget.child,
        ModalBarrier(
          color: Colors.black.withValues(alpha: 0.72),
          dismissible: false,
        ),
        Material(
          color: Colors.transparent,
          child: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const BrandMark(size: 64),
                    const SizedBox(height: 20),
                    const Text(
                      'DocuScan is locked',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Use Face ID, Touch ID, or your device passcode.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: _busy ? null : _unlock,
                      icon: Icon(PhosphorIconsRegular.lockOpen, size: 18),
                      label: Text(_busy ? 'Waiting…' : 'Unlock'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
