import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../network/dio_provider.dart';
import '../../features/auth/providers/auth_provider.dart';

class FcmService {
  FcmService(this._ref);

  final Ref _ref;

  Future<void> initialize() async {
    try {
      await Firebase.initializeApp();
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();
      messaging.onTokenRefresh.listen(_registerToken);
      await registerIfAuthenticated();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('FCM init skipped: $e');
      }
    }
  }

  Future<void> registerIfAuthenticated() async {
    if (!_ref.read(authProvider).isAuthenticated) return;
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        await _registerToken(token);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('FCM token registration skipped: $e');
      }
    }
  }

  Future<void> _registerToken(String token) async {
    final auth = _ref.read(authProvider);
    if (!auth.isAuthenticated) return;
    try {
      await _ref.read(dioProvider).post('/devices/fcm-token', data: {
        'fcmToken': token,
        'platform': defaultTargetPlatform.name,
      });
    } catch (_) {}
  }
}

final fcmServiceProvider = Provider<FcmService>((ref) => FcmService(ref));
