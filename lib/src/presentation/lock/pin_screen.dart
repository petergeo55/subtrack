import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n_ext.dart';
import '../../providers.dart';
import '../../services/pin_service.dart';

mixin _PinWait<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  Timer? _timer;
  int _seconds = 0;
  bool _error = false;

  String? get _waitMessage {
    if (_seconds == 0) return null;
    final seconds = (_seconds % 60).toString().padLeft(2, '0');
    return context.l10n.pinTooManyAttempts('${_seconds ~/ 60}:$seconds');
  }

  void _checkWait() {
    final left = ref.read(pinServiceProvider).lockoutRemaining();
    _seconds = (left.inMilliseconds / 1000).ceil();
    if (_seconds == 0) {
      _timer?.cancel();
      _timer = null;
    } else {
      _timer ??= Timer.periodic(const Duration(seconds: 1), (_) {
        setState(() {
          _checkWait();
          if (_seconds == 0) _error = false;
        });
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

/// ------------------------------------------------------------------- gate --
///
/// The in-app PIN keypad shown by [LockGate] when the app is locked. Fully
/// custom (no system dialog) so it matches the app's look. An optional
/// biometric shortcut is offered when the user turned it on and the device
/// supports it; the PIN is always the fallback.
class PinScreen extends ConsumerStatefulWidget {
  const PinScreen({super.key, required this.onUnlocked, this.onBiometric});

  final VoidCallback onUnlocked;

  /// Null when biometric unlock is off or unavailable.
  final VoidCallback? onBiometric;

  @override
  ConsumerState<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends ConsumerState<PinScreen> with _PinWait {
  String _entered = '';

  @override
  void initState() {
    super.initState();
    _checkWait();
  }

  void _onDigit(int d) {
    if (_seconds > 0 || _entered.length >= PinService.pinLength) return;
    setState(() {
      _error = false;
      _entered += '$d';
    });
    if (_entered.length == PinService.pinLength) _submit();
  }

  void _onBackspace() {
    if (_entered.isEmpty) return;
    setState(() => _entered = _entered.substring(0, _entered.length - 1));
  }

  void _submit() {
    final ok = ref.read(pinServiceProvider).verify(_entered);
    if (ok) {
      HapticFeedback.lightImpact();
      widget.onUnlocked();
    } else {
      setState(() {
        _error = true;
        _entered = '';
        _checkWait();
      });
      HapticFeedback.heavyImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    return _PinPad(
      title: context.l10n.appTitle,
      subtitle:
          _waitMessage ??
          (_error ? context.l10n.pinWrong : context.l10n.pinEnterSubtitle),
      entered: _entered.length,
      error: _error,
      onDigit: _onDigit,
      onBackspace: _onBackspace,
      onBiometric: widget.onBiometric,
    );
  }
}

/// ---------------------------------------------------------------- setup --
///
/// Create / verify flow pushed as a route from Settings. Returns the PIN
/// string on success (create → the new PIN; verify → the confirmed PIN) or
/// null if the user backs out.
enum PinFlowMode { create, verify }

class PinFlowScreen extends ConsumerStatefulWidget {
  const PinFlowScreen({super.key, required this.mode});

  final PinFlowMode mode;

  static Future<String?> create(BuildContext context) {
    return Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => const PinFlowScreen(mode: PinFlowMode.create),
        fullscreenDialog: true,
      ),
    );
  }

  static Future<String?> verify(BuildContext context) {
    return Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => const PinFlowScreen(mode: PinFlowMode.verify),
        fullscreenDialog: true,
      ),
    );
  }

  @override
  ConsumerState<PinFlowScreen> createState() => _PinFlowScreenState();
}

class _PinFlowScreenState extends ConsumerState<PinFlowScreen> with _PinWait {
  String _entered = '';
  String? _firstPass; // set during the confirm step of a create flow
  bool _mismatch = false;

  @override
  void initState() {
    super.initState();
    if (widget.mode == PinFlowMode.verify) _checkWait();
  }

  bool get _confirming => _firstPass != null;

  void _onDigit(int d) {
    if (_seconds > 0 || _entered.length >= PinService.pinLength) return;
    setState(() {
      _error = false;
      _mismatch = false;
      _entered += '$d';
    });
    if (_entered.length == PinService.pinLength) _submit();
  }

  void _onBackspace() {
    if (_entered.isEmpty) return;
    setState(() => _entered = _entered.substring(0, _entered.length - 1));
  }

  void _submit() {
    final value = _entered;
    switch (widget.mode) {
      case PinFlowMode.create:
        if (!_confirming) {
          // First entry accepted → ask to confirm.
          setState(() {
            _firstPass = value;
            _entered = '';
          });
        } else if (value == _firstPass) {
          HapticFeedback.lightImpact();
          Navigator.of(context).pop(value);
        } else {
          // Mismatch → start over.
          setState(() {
            _mismatch = true;
            _firstPass = null;
            _entered = '';
          });
          HapticFeedback.heavyImpact();
        }
      case PinFlowMode.verify:
        if (ref.read(pinServiceProvider).verify(value)) {
          HapticFeedback.lightImpact();
          Navigator.of(context).pop(value);
        } else {
          setState(() {
            _error = true;
            _entered = '';
            _checkWait();
          });
          HapticFeedback.heavyImpact();
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final String title;
    final String subtitle;
    switch (widget.mode) {
      case PinFlowMode.create:
        title = _confirming ? l10n.pinConfirmTitle : l10n.pinCreateTitle;
        subtitle = _mismatch
            ? l10n.pinMismatch
            : (_confirming ? l10n.pinConfirmSubtitle : l10n.pinCreateSubtitle);
      case PinFlowMode.verify:
        title = l10n.pinEnterTitle;
        subtitle =
            _waitMessage ?? (_error ? l10n.pinWrong : l10n.pinEnterSubtitle);
    }

    return Scaffold(
      appBar: AppBar(),
      body: _PinPad(
        title: title,
        subtitle: subtitle,
        entered: _entered.length,
        error: _error || _mismatch,
        onDigit: _onDigit,
        onBackspace: _onBackspace,
      ),
    );
  }
}

/// ------------------------------------------------------------------ view --
///
/// Shared presentation: lock badge, title/subtitle, PIN dots (with a shake on
/// error) and the numeric keypad. Stateless about *what* the PIN means — the
/// hosting screen owns the logic.
class _PinPad extends StatefulWidget {
  const _PinPad({
    required this.title,
    required this.subtitle,
    required this.entered,
    required this.error,
    required this.onDigit,
    required this.onBackspace,
    this.onBiometric,
  });

  final String title;
  final String subtitle;
  final int entered;
  final bool error;
  final void Function(int digit) onDigit;
  final VoidCallback onBackspace;
  final VoidCallback? onBiometric;

  @override
  State<_PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<_PinPad> with SingleTickerProviderStateMixin {
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 480),
  );

  @override
  void didUpdateWidget(_PinPad old) {
    super.didUpdateWidget(old);
    if (widget.error && !old.error) _shake.forward(from: 0);
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(child: _content(context)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        const Spacer(flex: 3),
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(26),
          ),
          child: const Icon(Icons.lock_outline, size: 40, color: Colors.white),
        ),
        const SizedBox(height: 22),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            widget.title,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            widget.subtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: widget.error ? scheme.error : scheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(height: 32),
        AnimatedBuilder(
          animation: _shake,
          builder: (context, child) {
            final v = _shake.value;
            final dx = v == 0 ? 0.0 : math.sin(v * math.pi * 5) * (1 - v) * 12;
            return Transform.translate(offset: Offset(dx, 0), child: child);
          },
          child: Semantics(
            label: context.l10n.pinDigitsEntered(
              widget.entered,
              PinService.pinLength,
            ),
            child: _Dots(
              length: PinService.pinLength,
              filled: widget.entered,
              error: widget.error,
            ),
          ),
        ),
        const Spacer(flex: 3),
        // Digits keep the universal 1-2-3 order even in RTL locales —
        // matching the system dialer and lock screen (Arabic phones do
        // not mirror numeric keypads).
        Directionality(
          textDirection: TextDirection.ltr,
          child: _Keypad(
            onDigit: widget.onDigit,
            onBackspace: widget.onBackspace,
            onBiometric: widget.onBiometric,
            canBackspace: widget.entered > 0,
          ),
        ),
        const Spacer(flex: 2),
      ],
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({
    required this.length,
    required this.filled,
    required this.error,
  });

  final int length;
  final int filled;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < length; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            margin: const EdgeInsets.symmetric(horizontal: 11),
            width: 15,
            height: 15,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < filled
                  ? (error ? scheme.error : scheme.primary)
                  : Colors.transparent,
              border: Border.all(
                color: error
                    ? scheme.error
                    : (i < filled ? scheme.primary : scheme.outlineVariant),
                width: 2,
              ),
            ),
          ),
      ],
    );
  }
}

class _Keypad extends StatelessWidget {
  const _Keypad({
    required this.onDigit,
    required this.onBackspace,
    required this.onBiometric,
    required this.canBackspace,
  });

  final void Function(int digit) onDigit;
  final VoidCallback onBackspace;
  final VoidCallback? onBiometric;
  final bool canBackspace;

  @override
  Widget build(BuildContext context) {
    Widget row(List<Widget> children) =>
        Row(mainAxisAlignment: MainAxisAlignment.center, children: children);

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final r in const [
            [1, 2, 3],
            [4, 5, 6],
            [7, 8, 9],
          ])
            row([for (final d in r) _DigitKey(d, onDigit)]),
          row([
            // Bottom-left: biometric shortcut, or an empty slot to keep the
            // grid aligned.
            onBiometric == null
                ? const _KeySlot()
                : _KeySlot(
                    child: _KeyButton(
                      onTap: onBiometric!,
                      child: Semantics(
                        label: context.l10n.pinUseBiometric,
                        button: true,
                        child: const Icon(Icons.fingerprint, size: 30),
                      ),
                    ),
                  ),
            _DigitKey(0, onDigit),
            _KeySlot(
              child: _KeyButton(
                onTap: canBackspace ? onBackspace : null,
                child: Semantics(
                  label: context.l10n.pinDeleteDigit,
                  button: true,
                  child: const Icon(Icons.backspace_outlined, size: 26),
                ),
              ),
            ),
          ]),
        ],
      ),
    );
  }
}

/// Fixed cell so every key (including empty ones) occupies the same footprint.
class _KeySlot extends StatelessWidget {
  const _KeySlot({this.child});
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: 92, height: 84, child: Center(child: child));
  }
}

class _DigitKey extends StatelessWidget {
  const _DigitKey(this.digit, this.onDigit);

  final int digit;
  final void Function(int) onDigit;

  @override
  Widget build(BuildContext context) {
    return _KeySlot(
      child: _KeyButton(
        onTap: () {
          HapticFeedback.selectionClick();
          onDigit(digit);
        },
        child: Text(
          '$digit',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _KeyButton extends StatelessWidget {
  const _KeyButton({required this.onTap, required this.child});

  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: onTap == null ? Colors.transparent : scheme.surfaceContainerHigh,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 68,
          height: 68,
          child: Center(
            child: DefaultTextStyle.merge(
              style: TextStyle(color: scheme.onSurface),
              child: IconTheme.merge(
                data: IconThemeData(
                  color: onTap == null
                      ? scheme.onSurfaceVariant.withValues(alpha: 0.4)
                      : scheme.onSurface,
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
