import 'package:flutter/services.dart';

/// Haptic feedback on key actions (save, delete, purchase, toggle).
class Haptics {
  const Haptics._();

  static void tap() => HapticFeedback.selectionClick();
  static void success() => HapticFeedback.lightImpact();
  static void warning() => HapticFeedback.mediumImpact();
  static void destructive() => HapticFeedback.heavyImpact();
}
