// ─── Device Service ───────────────────────────────────────────────
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'package:artistry360_stream/domain/models/network_kind.dart';

/// What the player needs from the phone, through one small native channel
/// (MainActivity.kt, AppDelegate.swift) plus wakelock_plus. Every call fails
/// soft: where the platform can't answer (tests, desktop), playback goes on.
class DeviceService {
  const DeviceService();
  static const _channel = MethodChannel('artistry360/device');

  /// Android: blocks screenshots and recordings (FLAG_SECURE) while on.
  /// iOS can't block them; the player checks [isCaptured] instead.
  Future<void> setSecure(bool on) => _call<void>('setSecure', on);

  /// iOS: the screen is being recorded or mirrored right now.
  Future<bool> isCaptured() async => await _call<bool>('isCaptured') ?? false;

  Future<NetworkKind> networkType() async => switch (await _call<String>('networkType')) {
        'wifi' => NetworkKind.wifi,
        'cellular' => NetworkKind.cellular,
        'none' => NetworkKind.none,
        _ => NetworkKind.other,
      };

  /// Keeps the screen on while a video plays.
  Future<void> keepAwake(bool on) async {
    try {
      await WakelockPlus.toggle(enable: on);
    } on Object {
      // No wakelock here (tests): nothing to keep awake.
    }
  }

  /// "1.0.0 (7)": the version people see, and the build number.
  Future<String> appVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      return '${info.version} (${info.buildNumber})';
    } on Object {
      return '';
    }
  }

  Future<T?> _call<T>(String method, [Object? args]) async {
    try {
      return await _channel.invokeMethod<T>(method, args);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}
