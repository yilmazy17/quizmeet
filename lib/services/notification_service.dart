import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/error/error_reporter.dart';
import '../routes.dart';
import 'firestore_paths.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Notification payloads are rendered by Android/iOS while the app is in
  // the background. This handler is intentionally side-effect free; data
  // processing can be added here later without displaying a duplicate.
}

class NotificationService {
  NotificationService({required SharedPreferences preferences})
    : _preferences = preferences;

  static const _installationIdKey = 'notification_installation_id';
  static const _legacyAnnouncementTopic = 'all_users';
  static const _supportedLanguageCodes = {'tr', 'en'};
  static const _channel = AndroidNotificationChannel(
    'triviameet_notifications',
    'TriviaMeet notifications',
    description: 'Messages, matches, report updates and announcements.',
    importance: Importance.high,
  );

  final SharedPreferences _preferences;
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  GoRouter? _router;
  bool _appIsReady = false;
  String? _registeredUid;
  String? _registeredLanguageCode;
  String? _pendingPayload;
  StreamSubscription<String>? _tokenSubscription;
  StreamSubscription<RemoteMessage>? _foregroundSubscription;
  StreamSubscription<RemoteMessage>? _openedSubscription;

  Future<void> initialize() async {
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );
    await _local.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (response) {
        _handlePayload(response.payload);
      },
    );
    await _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);

    await _messaging.setForegroundNotificationPresentationOptions(
      alert: false,
      badge: false,
      sound: false,
    );
    _foregroundSubscription = FirebaseMessaging.onMessage.listen(
      _showForegroundNotification,
    );
    _openedSubscription = FirebaseMessaging.onMessageOpenedApp.listen(
      (message) => _handleData(message.data),
    );

    final initialRemote = await _messaging.getInitialMessage();
    if (initialRemote != null) _pendingPayload = jsonEncode(initialRemote.data);
    final initialLocal = await _local.getNotificationAppLaunchDetails();
    if (initialLocal?.didNotificationLaunchApp ?? false) {
      _pendingPayload = initialLocal?.notificationResponse?.payload;
    }
  }

  void attachRouter(GoRouter router) {
    _router = router;
    _openPendingNotificationIfPossible();
  }

  /// Notification taps received during a cold start must wait until auth,
  /// onboarding and quiz gates finish. Navigating while the gate is still
  /// bootstrapping makes GoRouter redirect to Splash and later to Discover,
  /// discarding the intended notification destination.
  void setAppReady(bool ready) {
    _appIsReady = ready;
    _openPendingNotificationIfPossible();
  }

  void _openPendingNotificationIfPossible() {
    if (!_appIsReady || _router == null) return;
    final payload = _pendingPayload;
    if (payload == null) return;
    _pendingPayload = null;
    _handlePayload(payload);
  }

  Future<void> syncUser(String? uid, {required String languageCode}) async {
    final normalizedLanguageCode = _normalizeLanguageCode(languageCode);
    if (_registeredUid == uid) {
      if (uid == null || _registeredLanguageCode == normalizedLanguageCode) {
        return;
      }
      _registeredLanguageCode = normalizedLanguageCode;
      try {
        await _syncLanguageTopic(normalizedLanguageCode);
        final token = await _messaging.getToken();
        if (token != null) await _saveToken(uid, token);
      } catch (error, stack) {
        ErrorReporter.capture(error, stack, context: 'update-fcm-language');
      }
      return;
    }
    final previousUid = _registeredUid;
    _registeredUid = uid;
    _registeredLanguageCode = uid == null ? null : normalizedLanguageCode;
    await _tokenSubscription?.cancel();
    _tokenSubscription = null;

    if (previousUid != null) {
      try {
        await _deviceDocument(previousUid).delete();
        await _unsubscribeFromAnnouncementTopics();
      } catch (error, stack) {
        // This cleanup reacts to the auth state stream, so on sign-out it
        // always runs after Firebase Auth has already cleared — Firestore
        // rejects the delete with permission-denied every time. Expected
        // and silent, same convention as the repositories' watch* streams.
        final signedOutPermissionError =
            FirebaseAuth.instance.currentUser == null &&
            error is FirebaseException &&
            error.code == 'permission-denied';
        if (!signedOutPermissionError) {
          ErrorReporter.capture(error, stack, context: 'delete-fcm-token');
        }
      }
    }
    if (uid == null) return;

    try {
      await _messaging.requestPermission(alert: true, badge: true, sound: true);
      if (Platform.isAndroid) {
        await _local
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.requestNotificationsPermission();
      }
      final token = await _messaging.getToken();
      if (token != null) await _saveToken(uid, token);
      await _syncLanguageTopic(normalizedLanguageCode);
      _tokenSubscription = _messaging.onTokenRefresh.listen(
        (token) => _saveToken(uid, token),
      );
    } catch (error, stack) {
      ErrorReporter.capture(error, stack, context: 'register-fcm-token');
    }
  }

  String _normalizeLanguageCode(String languageCode) =>
      _supportedLanguageCodes.contains(languageCode) ? languageCode : 'en';

  Future<void> _syncLanguageTopic(String languageCode) async {
    // Remove the pre-language-split topic to prevent duplicate legacy
    // announcements after an app update.
    await _messaging.unsubscribeFromTopic(_legacyAnnouncementTopic);
    for (final code in _supportedLanguageCodes) {
      final topic = 'all_users_$code';
      if (code == languageCode) {
        await _messaging.subscribeToTopic(topic);
      } else {
        await _messaging.unsubscribeFromTopic(topic);
      }
    }
  }

  Future<void> _unsubscribeFromAnnouncementTopics() async {
    await _messaging.unsubscribeFromTopic(_legacyAnnouncementTopic);
    for (final code in _supportedLanguageCodes) {
      await _messaging.unsubscribeFromTopic('all_users_$code');
    }
  }

  Future<void> _saveToken(String uid, String token) async {
    if (_registeredUid != uid) return;
    final packageInfo = await PackageInfo.fromPlatform();
    await _deviceDocument(uid).set({
      'token': token,
      'platform': Platform.isIOS ? 'ios' : 'android',
      'appVersion': packageInfo.version,
      'buildNumber': packageInfo.buildNumber,
      'languageCode': _registeredLanguageCode ?? 'tr',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  DocumentReference<Map<String, dynamic>> _deviceDocument(String uid) {
    return FirestorePaths.userDoc(
      FirestorePaths.instance,
      uid,
    ).collection('devices').doc(_installationId);
  }

  String get _installationId {
    final existing = _preferences.getString(_installationIdKey);
    if (existing != null) return existing;
    final random = Random.secure();
    final id =
        '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}'
        '${random.nextInt(1 << 32).toRadixString(36)}';
    _preferences.setString(_installationIdKey, id);
    return id;
  }

  Future<void> _showForegroundNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;
    await _local.show(
      id: message.messageId?.hashCode ?? DateTime.now().millisecondsSinceEpoch,
      title: notification.title,
      body: notification.body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'triviameet_notifications',
          'TriviaMeet notifications',
          channelDescription:
              'Messages, matches, report updates and announcements.',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: jsonEncode(message.data),
    );
  }

  void _handlePayload(String? payload) {
    if (payload == null || payload.isEmpty) return;
    try {
      final decoded = jsonDecode(payload);
      if (decoded is Map) {
        _handleData(decoded.map((key, value) => MapEntry('$key', '$value')));
      }
    } catch (error, stack) {
      ErrorReporter.capture(error, stack, context: 'notification-payload');
    }
  }

  void _handleData(Map<String, dynamic> data) {
    final router = _router;
    if (router == null || !_appIsReady) {
      _pendingPayload = jsonEncode(data);
      return;
    }
    final type = data['type']?.toString();
    final attemptId = data['attemptId']?.toString();
    if (type == 'message' && attemptId != null && attemptId.isNotEmpty) {
      router.go('${AppRoutePaths.homeChat}/$attemptId');
    } else if (type == 'match') {
      router.go(AppRoutePaths.homeChat);
    } else {
      router.go(AppRoutePaths.home);
    }
  }

  Future<void> dispose() async {
    await _tokenSubscription?.cancel();
    await _foregroundSubscription?.cancel();
    await _openedSubscription?.cancel();
  }
}
