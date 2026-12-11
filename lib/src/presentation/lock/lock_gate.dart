import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

import '../../core/l10n_ext.dart';
import '../../providers.dart';
import 'pin_screen.dart';

/// PIN gate wrapping the app content when the user enabled "App lock". Locks on
/// cold start and whenever the app returns from the background. Unlocking uses
/// the app's own [PinScreen]; if the user also turned on biometric unlock, a
/// fingerprint/face shortcut is offered on top of the PIN. Fully offline.
class LockGate extends ConsumerStatefulWidget {
  const LockGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<LockGate> createState() => _LockGateState();
}

class _LockGateState extends ConsumerState<LockGate>
    with WidgetsBindingObserver {
  final _auth = LocalAuthentication();
  bool _unlocked = false;
  bool _authInFlight = false;
  bool _canBiometric = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _resolveBiometricSupport();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _resolveBiometricSupport() async {
    try {
      final supported =
          await _auth.isDeviceSupported() &&
          (await _auth.getAvailableBiometrics()).isNotEmpty;
      if (mounted) setState(() => _canBiometric = supported);
    } catch (_) {
      // Leave biometrics off; the PIN keypad still works.
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!ref.read(settingsProvider).appLockEnabled) return;
    // Re-lock when the app goes to the background — but not on the transient
    // `inactive` that the biometric prompt itself can cause.
    if (state == AppLifecycleState.paused && !_authInFlight) {
      setState(() => _unlocked = false);
    }
  }

  /// Runs the device biometric prompt. Owned by the gate (not [PinScreen]) so
  /// the `paused` re-lock can be suppressed while the system dialog is up.
  Future<bool> _runBiometric() async {
    if (_authInFlight) return false;
    _authInFlight = true;
    final reason = context.l10n.unlockReason;
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(stickyAuth: true),
      );
    } catch (_) {
      return false;
    } finally {
      _authInFlight = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = ref.watch(settingsProvider.select((s) => s.appLockEnabled));

    // Turning the lock ON counts as unlocked: the user just proved presence
    // by creating the PIN. The gate takes over on the next background/return.
    ref.listen(settingsProvider.select((s) => s.appLockEnabled), (was, is_) {
      if (was == false && is_ == true) setState(() => _unlocked = true);
    });

    if (!enabled || _unlocked) return widget.child;

    // Fail open if the lock is on but no PIN exists (e.g. state carried over
    // from an older build): blocking would trap the user out of their own
    // offline data with no way in.
    if (!ref.read(pinServiceProvider).hasPin) return widget.child;

    final biometricOn = ref.watch(
      settingsProvider.select((s) => s.biometricUnlockEnabled),
    );
    return PinScreen(
      onUnlocked: () => setState(() => _unlocked = true),
      onBiometric: (biometricOn && _canBiometric) ? _runBiometric : null,
    );
  }
}
