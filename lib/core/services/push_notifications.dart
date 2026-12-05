import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:nutrivision/firebase_options.dart';

const _notificationIcon = 'ic_stat_nutrivision';
const _channel = AndroidNotificationChannel(
  'nutrivision_push',
  'NutriVision notifications',
  importance: Importance.high,
);

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Android already displays messages that include a notification payload.
  if (message.notification != null) return;
  final notification = PushNotification._fromMessage(message);
  if (notification == null) return;

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    final plugin = FlutterLocalNotificationsPlugin();
    await _initializeLocalNotifications(plugin);
    await _showNotification(plugin, message, notification);
  } catch (error) {
    debugPrint('Background notification failed (${error.runtimeType})');
  }
}

class PushNotification {
  const PushNotification._(this.title, this.body, this._userId);

  final String? title;
  final String? body;
  final String? _userId;

  bool belongsTo(String uid) => _userId == uid;

  static PushNotification? _fromMessage(RemoteMessage message) {
    final title =
        _text(message.notification?.title) ?? _text(message.data['title']);
    final body =
        _text(message.notification?.body) ?? _text(message.data['body']);
    final uid = _text(message.data['userId']);
    if (message.notification == null && uid == null) return null;
    if (title == null && body == null) return null;
    return PushNotification._(title, body, uid);
  }

  static String? _text(Object? value) {
    return value is String && value.trim().isNotEmpty ? value.trim() : null;
  }

  bool _matchesUser(String? uid) =>
      uid != null && (_userId == null || _userId == uid);
}

class PushNotifications {
  PushNotifications._();

  static final instance = PushNotifications._();
  final _local = FlutterLocalNotificationsPlugin();
  Future<void>? _initialization;
  void Function(PushNotification)? _openHandler;
  PushNotification? _pendingOpen;

  Future<void> initialize() => _initialization ??= _initialize();

  Future<void> _initialize() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;

    FirebaseMessaging.onMessageOpenedApp.listen(_onRemoteOpen);
    try {
      await _initializeLocalNotifications(
        _local,
        onResponse: (response) => _onLocalOpen(response.payload),
      );
      FirebaseMessaging.onMessage.listen(_onForegroundMessage);
      final launch = await _local.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp == true) {
        _onLocalOpen(launch?.notificationResponse?.payload, fromLaunch: true);
      }
    } catch (error) {
      debugPrint('Local notifications setup failed (${error.runtimeType})');
    }

    try {
      final initialMessage = await FirebaseMessaging.instance
          .getInitialMessage();
      if (initialMessage != null) {
        _onRemoteOpen(initialMessage, fromLaunch: true);
      }
    } catch (error) {
      debugPrint(
        'Initial push notification unavailable (${error.runtimeType})',
      );
    }
  }

  void attachOpenHandler(void Function(PushNotification) handler) {
    _openHandler = handler;
    final pending = _pendingOpen;
    _pendingOpen = null;
    if (pending != null) _openNotification(pending);
  }

  void detachOpenHandler(void Function(PushNotification) handler) {
    if (_openHandler == handler) _openHandler = null;
  }

  Future<void> clearAccountNotifications() async {
    _pendingOpen = null;
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;

    try {
      await _local.cancelAll();
    } catch (error) {
      debugPrint(
        'Could not clear account notifications (${error.runtimeType})',
      );
    }
  }

  Future<void> _onForegroundMessage(RemoteMessage message) async {
    final notification = PushNotification._fromMessage(message);
    if (notification == null) return;
    try {
      await _showNotification(_local, message, notification);
    } catch (error) {
      debugPrint('Foreground notification failed (${error.runtimeType})');
    }
  }

  void _onRemoteOpen(RemoteMessage message, {bool fromLaunch = false}) {
    final notification = PushNotification._fromMessage(message);
    if (notification != null) {
      _openNotification(notification, fromLaunch: fromLaunch);
    }
  }

  void _onLocalOpen(String? payload, {bool fromLaunch = false}) {
    if (payload == null) return;
    try {
      final data = jsonDecode(payload);
      if (data is! Map<String, dynamic>) return;
      final title = PushNotification._text(data['title']);
      final body = PushNotification._text(data['body']);
      final uid = PushNotification._text(data['userId']);
      if (uid == null || (title == null && body == null)) return;
      _openNotification(
        PushNotification._(title, body, uid),
        fromLaunch: fromLaunch,
      );
    } on FormatException {
      return;
    }
  }

  void _openNotification(
    PushNotification notification, {
    bool fromLaunch = false,
  }) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final handler = _openHandler;
    if (uid == null && handler == null && fromLaunch) {
      _pendingOpen = notification;
      return;
    }
    if (!notification._matchesUser(uid)) return;
    final opened = PushNotification._(
      notification.title,
      notification.body,
      uid,
    );
    if (handler != null) {
      handler(opened);
    } else {
      _pendingOpen = opened;
    }
  }
}

Future<void> _initializeLocalNotifications(
  FlutterLocalNotificationsPlugin plugin, {
  DidReceiveNotificationResponseCallback? onResponse,
}) async {
  await plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings(_notificationIcon),
    ),
    onDidReceiveNotificationResponse: onResponse,
  );
  await plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()
      ?.createNotificationChannel(_channel);
}

Future<void> _showNotification(
  FlutterLocalNotificationsPlugin plugin,
  RemoteMessage message,
  PushNotification notification,
) async {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (!notification._matchesUser(uid)) return;

  final id =
      message.messageId?.hashCode ?? DateTime.now().microsecondsSinceEpoch;
  await plugin.show(
    id: id & 0x7fffffff,
    title: notification.title,
    body: notification.body,
    notificationDetails: NotificationDetails(
      android: AndroidNotificationDetails(
        _channel.id,
        _channel.name,
        importance: _channel.importance,
        priority: Priority.high,
        styleInformation: BigTextStyleInformation(notification.body ?? ''),
      ),
    ),
    payload: jsonEncode({
      'title': notification.title,
      'body': notification.body,
      'userId': uid,
    }),
  );
}
