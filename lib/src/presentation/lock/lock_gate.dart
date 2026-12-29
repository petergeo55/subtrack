import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

import '../../core/l10n_ext.dart';
import '../../providers.dart';
import 'pin_screen.dart';

class Unlocked extends Notifier<bool> {
  @override
  bool build() => false;

  void lock() => state = false;
  void unlock() => state = true;
}

final unlockedProvider = NotifierProvider<Unlocked, bool>(Unlocked.new);

// A missing PIN must not trap someone out of their own offline data.
final lockedProvider = Provider<bool>((ref) {
  final enabled = ref.watch(settingsProvider.select((s) => s.appLockEnabled));
  final unlocked = ref.watch(unlockedProvider);
  return enabled && ref.watch(pinServiceProvider).hasPin && !unlocked;
});

Future<void> waitUntilUnlocked(WidgetRef ref) async {
  while (ref.context.mounted && ref.read(lockedProvider)) {
    final ready = Completer<void>();
    final subscription = ref.listenManual(lockedProvider, (_, locked) {
      if (!locked && !ready.isCompleted) ready.complete();
    });
    await ready.future;
    subscription.close();
  }
}

/// Register before WidgetsApp so system back cannot pop a hidden route.
class LockBackHandler extends ConsumerStatefulWidget {
  const LockBackHandler({super.key, required this.builder});

  final Widget Function(NavigatorObserver) builder;

  @override
  ConsumerState<LockBackHandler> createState() => _LockBackHandlerState();
}

class _LockBackHandlerState extends ConsumerState<LockBackHandler>
    with WidgetsBindingObserver {
  final _routes = _LockRoutes();
  bool _tookGesture = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ref.listenManual(lockedProvider, (_, locked) {
      _routes.entry.canPopNotifier.value = !locked;
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _routes.entry.canPopNotifier.dispose();
    super.dispose();
  }

  @override
  Future<bool> didPopRoute() async {
    if (!ref.read(lockedProvider)) return false;
    await SystemNavigator.pop();
    return true;
  }

  @override
  bool handleStartBackGesture(PredictiveBackEvent backEvent) {
    _tookGesture = ref.read(lockedProvider);
    return _tookGesture;
  }

  @override
  void handleCommitBackGesture() {
    final tookGesture = _tookGesture;
    _tookGesture = false;
    if (tookGesture && ref.read(lockedProvider)) SystemNavigator.pop();
  }

  @override
  void handleCancelBackGesture() => _tookGesture = false;

  @override
  Widget build(BuildContext context) => widget.builder(_routes);
}

// Flutter sends predictive gestures to every accepting observer. Disable the
// current route's own gesture detector while the gate is handling back.
class _LockRoutes extends NavigatorObserver {
  final entry = _LockPopEntry();

  @override
  void didChangeTop(Route<dynamic> topRoute, Route<dynamic>? previousTopRoute) {
    if (previousTopRoute is ModalRoute) {
      previousTopRoute.unregisterPopEntry(entry);
    }
    if (topRoute is ModalRoute) topRoute.registerPopEntry(entry);
  }
}

class _LockPopEntry extends PopEntry<Object?> {
  @override
  final ValueNotifier<bool> canPopNotifier = ValueNotifier(true);
}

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
  bool _prompted = false;
  bool _authInFlight = false;
  bool _canBiometric = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ref.listenManual(
      settingsProvider.select((s) => s.biometricUnlockEnabled),
      (_, enabled) {
        if (enabled) _resolveBiometricSupport();
      },
      fireImmediately: true,
    );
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
      if (!mounted) return;
      setState(() => _canBiometric = supported);
      _offerBiometric();
    } catch (_) {
      // Leave biometrics off; the PIN keypad still works.
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused &&
        !_authInFlight &&
        ref.read(settingsProvider).appLockEnabled) {
      if (!ref.read(lockedProvider)) _prompted = false;
      ref.read(unlockedProvider.notifier).lock();
      if (ref.read(lockedProvider)) {
        FocusManager.instance.primaryFocus?.unfocus();
      }
    } else if (state == AppLifecycleState.resumed) {
      _offerBiometric();
    }
  }

  void _offerBiometric() {
    if (_prompted ||
        !_canBiometric ||
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed ||
        !ref.read(lockedProvider) ||
        !ref.read(settingsProvider).biometricUnlockEnabled) {
      return;
    }
    _prompted = true;
    _runBiometric();
  }

  Future<void> _runBiometric() async {
    if (_authInFlight) return;
    _authInFlight = true;
    try {
      final ok = await _auth.authenticate(
        localizedReason: context.l10n.unlockReason,
        options: const AuthenticationOptions(stickyAuth: true),
      );
      if (ok && mounted && ref.read(lockedProvider)) {
        await ref.read(pinServiceProvider).resetAttempts();
        if (mounted) _unlock();
      }
    } catch (_) {
      // The PIN remains available if the system prompt fails.
    } finally {
      _authInFlight = false;
    }
  }

  void _unlock() => ref.read(unlockedProvider.notifier).unlock();

  @override
  Widget build(BuildContext context) {
    // Creating the PIN already proved presence.
    ref.listen(settingsProvider.select((s) => s.appLockEnabled), (was, is_) {
      if (was == false && is_) _unlock();
    });

    final locked = ref.watch(lockedProvider);
    final biometricOn = ref.watch(
      settingsProvider.select((s) => s.biometricUnlockEnabled),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeFocus(
          excluding: locked,
          child: TickerMode(
            enabled: !locked,
            child: Offstage(offstage: locked, child: widget.child),
          ),
        ),
        if (locked)
          PinScreen(
            onUnlocked: _unlock,
            onBiometric: biometricOn && _canBiometric ? _runBiometric : null,
          ),
      ],
    );
  }
}
