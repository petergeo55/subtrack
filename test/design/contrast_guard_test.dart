import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:subtrack/src/core/theme/app_theme.dart';

/// WCAG 2.x relative luminance.
double _luminance(Color c) {
  double channel(double v) =>
      v <= 0.04045 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
}

/// WCAG contrast ratio (1..21).
double contrast(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  final lighter = math.max(la, lb);
  final darker = math.min(la, lb);
  return (lighter + 0.05) / (darker + 0.05);
}

/// Guards the readability lesson from live testing (2026-07-07): the user
/// reported dim secondary text as "invisible" in dark mode. Any future
/// palette tweak that pushes a text/background pair below WCAG AA fails here
/// instead of in a user's hands.
///
/// Thresholds: 4.5:1 for normal text, 3.0:1 for large text (≥24px bold).
void main() {
  const light = AppTheme.lightScheme;
  const dark = AppTheme.darkScheme;
  const appLight = AppColors.light;
  const appDark = AppColors.dark;

  // Dashboard totals-card gradients (dashboard_screen.dart).
  const gradientDark1 = Color(0xFF1E2A4A);
  const gradientDark2 = Color(0xFF15203C);
  const gradientLight1 = Color(0xFFDDD9FF);
  const gradientLight2 = Color(0xFFC9CFF8);

  void expectAA(String label, Color fg, Color bg, {double min = 4.5}) {
    final ratio = contrast(fg, bg);
    expect(
      ratio,
      greaterThanOrEqualTo(min),
      reason:
          '$label: ${ratio.toStringAsFixed(2)}:1 < $min:1 — this text will be '
          'hard to read. Pick a brighter/darker color.',
    );
  }

  group('dark scheme readability', () {
    test('primary text on all dark surfaces', () {
      for (final (name, bg) in [
        ('surface', dark.surface),
        ('surfaceContainerLow', dark.surfaceContainerLow),
        ('surfaceContainer', dark.surfaceContainer),
        ('surfaceContainerHigh', dark.surfaceContainerHigh),
        ('surfaceContainerHighest', dark.surfaceContainerHighest),
        ('gradient1', gradientDark1),
        ('gradient2', gradientDark2),
      ]) {
        expectAA('dark onSurface on $name', dark.onSurface, bg);
      }
    });

    test('secondary text on all dark surfaces (the reported bug)', () {
      // Stricter than WCAG AA on purpose: the user perceived 6.3:1 gray as
      // "invisible" on navy in real use, so dark-mode secondary text must
      // clear AAA (7:1). The pre-fix #94A3B8 fails this; #B6C2D6 passes.
      for (final (name, bg) in [
        ('surface', dark.surface),
        ('surfaceContainerLow', dark.surfaceContainerLow),
        ('surfaceContainer', dark.surfaceContainer),
        ('surfaceContainerHigh', dark.surfaceContainerHigh),
        ('gradient1', gradientDark1),
        ('gradient2', gradientDark2),
      ]) {
        expectAA(
          'dark onSurfaceVariant on $name',
          dark.onSurfaceVariant,
          bg,
          min: 7.0,
        );
      }
    });

    test('accents and status colors on dark surfaces', () {
      // App title / links (24px+ → large-text threshold).
      expectAA('dark primary on surface', dark.primary, dark.surface, min: 3.0);
      expectAA(
        'dark onPrimary on primary',
        dark.onPrimary,
        dark.primary,
        min: 3.0,
      );
      expectAA(
        'urgent on dark card',
        appDark.urgent,
        dark.surfaceContainer,
        min: 3.0,
      );
      expectAA(
        'warning on dark card',
        appDark.warning,
        dark.surfaceContainer,
        min: 3.0,
      );
      expectAA(
        'success on dark card',
        appDark.success,
        dark.surfaceContainer,
        min: 3.0,
      );
      expectAA(
        'dark onErrorContainer on errorContainer',
        dark.onErrorContainer,
        dark.errorContainer,
      );
    });
  });

  group('light scheme readability', () {
    test('primary text on all light surfaces', () {
      for (final (name, bg) in [
        ('surface', light.surface),
        ('surfaceContainerLowest', light.surfaceContainerLowest),
        ('surfaceContainerLow', light.surfaceContainerLow),
        ('surfaceContainer', light.surfaceContainer),
        ('gradient1', gradientLight1),
        ('gradient2', gradientLight2),
      ]) {
        expectAA('light onSurface on $name', light.onSurface, bg);
      }
    });

    test('secondary text on all light surfaces', () {
      for (final (name, bg) in [
        ('surface', light.surface),
        ('surfaceContainerLowest', light.surfaceContainerLowest),
        ('surfaceContainerLow', light.surfaceContainerLow),
        ('gradient1', gradientLight1),
        ('gradient2', gradientLight2),
      ]) {
        expectAA('light onSurfaceVariant on $name', light.onSurfaceVariant, bg);
      }
    });

    test('accents and status colors on light surfaces', () {
      expectAA(
        'light primary on surface',
        light.primary,
        light.surface,
        min: 3.0,
      );
      expectAA(
        'light onPrimary on primary',
        light.onPrimary,
        light.primary,
        min: 3.0,
      );
      expectAA(
        'urgent on light card',
        appLight.urgent,
        light.surfaceContainerLowest,
        min: 3.0,
      );
      expectAA(
        'onWarningContainer on warningContainer',
        appLight.onWarningContainer,
        appLight.warningContainer,
      );
      expectAA(
        'onSuccessContainer on successContainer',
        appLight.onSuccessContainer,
        appLight.successContainer,
      );
      expectAA(
        'light onErrorContainer on errorContainer',
        light.onErrorContainer,
        light.errorContainer,
      );
    });
  });
}
