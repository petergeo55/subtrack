import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Toggles Android's FLAG_SECURE so the app's financial data never lands in
/// the Recents thumbnail, a screenshot, or a screen recording.
///
/// Tied to the "App lock" setting: a user who bothered to put a fingerprint on
/// their subscriptions doesn't expect the app switcher to show every price.
class SecureWindow {
  const SecureWindow._();

  static const _channel = MethodChannel('subtrack/secure_window');

  static Future<void> setEnabled(bool enabled) async {
    if (!defaultTargetPlatform.isAndroid) return;
    try {
      await _channel.invokeMethod<void>('setSecure', {'enable': enabled});
    } on PlatformException {
      // Non-fatal: worst case the thumbnail isn't obscured.
    } on MissingPluginException {
      // Widget tests / other embeddings.
    }
  }
}

extension on TargetPlatform {
  bool get isAndroid => this == TargetPlatform.android;
}
