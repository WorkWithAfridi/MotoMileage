import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

enum HomeWidgetKind { service, mileage }

/// Talks to the Android home screen widgets and launcher shortcut.
///
/// The widgets draw from the last snapshot passed to [sync], so they work
/// without the app running. Other platforms ignore every call.
class HomeWidgetService {
  static const _channel = MethodChannel('com.workwithafridi.motomileage/home');

  bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<void> sync(Map<String, Object?> snapshot) =>
      _invoke<void>('sync', jsonEncode(snapshot));

  /// Asks the launcher to add a widget. False when it cannot.
  Future<bool> pin(HomeWidgetKind kind) async =>
      await _invoke<bool>('pin', kind.name) ?? false;

  /// Calls [onLogFuel] when a widget or the shortcut asked for it: once for
  /// the launch itself, then for every later request.
  Future<void> listen(VoidCallback onLogFuel) async {
    if (!isSupported) return;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'logFuel') onLogFuel();
    });
    if (await _invoke<bool>('takeLaunchAction') ?? false) onLogFuel();
  }

  Future<T?> _invoke<T>(String method, [Object? arguments]) async {
    if (!isSupported) return null;
    try {
      return await _channel.invokeMethod<T>(method, arguments);
    } on MissingPluginException {
      return null;
    } on PlatformException catch (error) {
      debugPrint('Home widget call failed: $error');
      return null;
    }
  }
}
