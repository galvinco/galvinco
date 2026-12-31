import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UsageTracker {
  UsageTracker._();
  static final UsageTracker instance = UsageTracker._();

  static const String _deviceIdKey = 'crane_vault_device_id';
  static const Duration _heartbeatInterval = Duration(seconds: 60);

  String? _deviceId;
  int? _sessionId;
  DateTime? _sessionStart;
  Timer? _heartbeatTimer;
  bool _startingSession = false;

  String get _deviceType {
    if (kIsWeb) return 'Web';
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'Android';
      case TargetPlatform.iOS:
        return 'iOS';
      default:
        return defaultTargetPlatform.name;
    }
  }

  Future<String> _getOrCreateDeviceId() async {
    if (_deviceId != null) return _deviceId!;
    final prefs = await SharedPreferences.getInstance();
    var id = prefs.getString(_deviceIdKey);
    if (id == null || id.isEmpty) {
      final rand = Random.secure();
      id = List.generate(16, (_) => rand.nextInt(16).toRadixString(16)).join();
      await prefs.setString(_deviceIdKey, id);
    }
    _deviceId = id;
    return id;
  }

  Future<void> startSession({String appVersion = '1.0.0+1'}) async {
    if (_startingSession || _sessionId != null) return;
    _startingSession = true;

    try {
      final client = Supabase.instance.client;
      final deviceId = await _getOrCreateDeviceId();
      final now = DateTime.now().toUtc();
      _sessionStart = now;

      final inserted = await client
          .from('app_pings')
          .insert({
            'device_id': deviceId,
            'device_type': _deviceType,
            'app_ping': 'open',
            'day_of_use': now.toIso8601String().split('T').first,
            'time_of_use': now.toIso8601String(),
            'duration_seconds': 0,
            'is_online': true,
            'last_seen': now.toIso8601String(),
            'app_version': appVersion,
          })
          .select('id')
          .single();

      _sessionId = (inserted['id'] as num?)?.toInt();

      _heartbeatTimer?.cancel();
      _heartbeatTimer = Timer.periodic(
        _heartbeatInterval,
        (_) => unawaited(_sendUpdate(pingType: 'heartbeat', isOnline: true)),
      );
    } catch (_) {
      _sessionStart = null;
      _sessionId = null;
    } finally {
      _startingSession = false;
    }
  }

  Future<void> onAppResumed({String appVersion = '1.0.0+1'}) async {
    if (_sessionId != null) {
      await _sendUpdate(pingType: 'heartbeat', isOnline: true);
      _heartbeatTimer?.cancel();
      _heartbeatTimer = Timer.periodic(
        _heartbeatInterval,
        (_) => unawaited(_sendUpdate(pingType: 'heartbeat', isOnline: true)),
      );
      return;
    }
    await startSession(appVersion: appVersion);
  }

  Future<void> onAppPaused() async {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
    await _sendUpdate(pingType: 'close', isOnline: false);
    _sessionId = null;
    _sessionStart = null;
  }

  Future<void> _sendUpdate({
    required String pingType,
    required bool isOnline,
  }) async {
    final sessionId = _sessionId;
    final start = _sessionStart;
    if (sessionId == null || start == null) return;

    try {
      final now = DateTime.now().toUtc();
      final elapsed = now.difference(start).inSeconds.clamp(0, 86400);

      await Supabase.instance.client
          .from('app_pings')
          .update({
            'app_ping': pingType,
            'duration_seconds': elapsed,
            'is_online': isOnline,
            'last_seen': now.toIso8601String(),
          })
          .eq('id', sessionId);
    } catch (_) {
      // Offline or transient failure: never block or crash the app.
    }
  }
}
