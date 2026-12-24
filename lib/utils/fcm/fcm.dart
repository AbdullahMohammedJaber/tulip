// ignore_for_file: unused_local_variable, empty_catches, avoid_print

import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:ui' show Color;

import 'package:tulip/core/local_storage/app_storage.dart';
import 'package:tulip/core/server/http_helper.dart';
import 'package:tulip/core/server/servise.dart';
import 'package:tulip/core/widgets/notification_permission_sheet.dart';
import 'package:tulip/firebase_options.dart';
import 'package:tulip/route/app_routes.dart';
import 'package:tulip/route/navigation_server.dart';
import 'package:tulip/utils/enum/enum_servicev.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

dynamic token;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() => _instance;

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  final HttpClient _httpClient = HttpClient();

  final String _channelId = "afkarNew_channel";
  bool _tokenRefreshListenerStarted = false;
  bool _messageListenersStarted = false;

  Future<void> init() async {
    log("NotificationService.init() called");
    try {
      await _initLocalNotifications();

      final FirebaseMessaging messaging = FirebaseMessaging.instance;
      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
      await messaging.setAutoInitEnabled(true);

      // Only attempt the permission flow once a BuildContext exists (init()
      // is also called once before runApp(), when navigatorKey has no
      // context yet) so the rationale sheet gets a real chance to show
      // instead of being silently marked as "asked" too early.
      if (NavigationService.navigatorKey.currentContext != null) {
        await _requestPermissionWithRationale(messaging);
      }

      await syncTokenWithServer();
      _listenTokenRefresh();
      _listenFCM();
    } catch (e) {
      log("Notification init failed: $e");
    }
  }

  /// Runs the rationale sheet + native permission prompt and waits for the
  /// user to accept or reject it. Used by the startup screen to block
  /// navigation until the user has answered.
  Future<void> requestNotificationPermissionIfNeeded() async {
    await _requestPermissionWithRationale(FirebaseMessaging.instance);
  }

  Future<bool> _isPermissionGranted(FirebaseMessaging messaging) async {
    final settings = await messaging.getNotificationSettings();
    return settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
  }

  /// Shows an in-app rationale sheet the first time we ask for notification
  /// permission, then triggers the native OS prompt only if the user agrees.
  /// Skips the native prompt (and the sheet) once already granted, and
  /// avoids re-nagging on every launch once the user has been asked before.
  ///
  /// The actual OS prompt differs per platform: `FirebaseMessaging.requestPermission`
  /// only surfaces a real dialog on iOS, while Android 13+'s POST_NOTIFICATIONS
  /// runtime permission has to be requested through flutter_local_notifications.
  Future<void> _requestPermissionWithRationale(
    FirebaseMessaging messaging,
  ) async {
    if (await _isPermissionGranted(messaging)) return;
    if (AppStorage.hasAskedNotificationPermission) return;

    bool shouldRequest = true;
    final context = NavigationService.navigatorKey.currentContext;
    if (context != null) {
      shouldRequest = await showNotificationPermissionSheet(context);
    }

    await AppStorage.markNotificationPermissionAsked();
    if (!shouldRequest) return;

    if (Platform.isAndroid) {
      await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
    } else {
      await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );
    }
  }

  Future<String?> getFcmToken() async {
    try {
      if (Platform.isIOS) {
        final apnsToken = await _waitForApnsToken();
        if (apnsToken == null || apnsToken.isEmpty) return null;
      }

      final fcmToken = await _waitForFcmToken();
      if (fcmToken == null || fcmToken.isEmpty) return null;

      token = fcmToken;

      if (Platform.isAndroid) {
        await FirebaseMessaging.instance.subscribeToTopic("afkarNew_channel");
      }
      print("=========== FCM Token: $fcmToken");
      return fcmToken;
    } catch (e) {
      log("Failed to get FCM token: $e");
      return null;
    }
  }

  Future<String?> _waitForApnsToken() async {
    for (var attempt = 0; attempt < 10; attempt++) {
      final apnsToken = await FirebaseMessaging.instance.getAPNSToken();
      if (apnsToken != null && apnsToken.isNotEmpty) return apnsToken;
      await Future.delayed(const Duration(milliseconds: 500));
    }

    return null;
  }

  Future<String?> _waitForFcmToken() async {
    for (var attempt = 0; attempt < 8; attempt++) {
      final fcmToken = await FirebaseMessaging.instance.getToken();
      if (fcmToken != null && fcmToken.isNotEmpty) return fcmToken;
      await Future.delayed(const Duration(milliseconds: 700));
    }

    return null;
  }

  /// Fetches the FCM device token (and subscribes guests to the broadcast
  /// topic inside [getFcmToken]) regardless of login state, then additionally
  /// sends it to `Notification/SaveToken?token=...` for logged-in users so
  /// they can receive per-user targeted pushes.
  Future<void> syncTokenWithServer() async {
    final fcmToken = await getFcmToken();
    if (fcmToken == null || fcmToken.isEmpty) return;

    if (!AppStorage.isLogin) return;

    final result = await _httpClient.request<dynamic>(
      path: ApiService.saveNotificationToken,
      method: RequestMethode.POST.name,
      queryParameters: {'token': fcmToken},
    );

    if (!result.isSuccess) {
      log("Failed to save notification token: ${result.message}");
    }
  }

  void _listenTokenRefresh() {
    if (_tokenRefreshListenerStarted) return;
    _tokenRefreshListenerStarted = true;

    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
      token = newToken;
      await syncTokenWithServer();
    });
  }

  Future<void> _initLocalNotifications() async {
    var androidSettings = const AndroidInitializationSettings(
      '@drawable/logo_noti',
    );
    var iosSettings = const DarwinInitializationSettings();
    var initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await flutterLocalNotificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationSelected,
    );
  }

  int parseMessageId(String? id) {
    if (id == null || id.isEmpty) {
      return DateTime.now().millisecondsSinceEpoch ~/ 1000;
    }

    final numeric = id.replaceAll(RegExp(r'[^0-9]'), '');
    if (numeric.isEmpty) {
      return DateTime.now().millisecondsSinceEpoch ~/ 1000;
    }

    String lastDigits =
        numeric.length > 6 ? numeric.substring(numeric.length - 6) : numeric;

    return int.parse(lastDigits);
  }

  void _listenFCM() {
    if (_messageListenersStarted) return;
    _messageListenersStarted = true;

    // Foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      log("FCM Message Received: ${jsonEncode(message.data)}");

      // iOS already presents the banner itself (see
      // setForegroundNotificationPresentationOptions), so only Android needs
      // a local notification here — otherwise iOS shows it twice.
      if (Platform.isAndroid && message.notification != null) {
        _showNotification(
          messageId: parseMessageId(message.messageId),
          title: message.notification!.title,
          body: message.notification!.body,
          payload: jsonEncode(message.data),
        );
      }
      if (message.data.isNotEmpty) {
        _handleSilent(message.data);
      }
    });

    // Background / app opened via notification
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      log("FCM Opened Message: ${jsonEncode(message.data)}");

      _onNotificationSelected(
        NotificationResponse(
          notificationResponseType:
              NotificationResponseType.selectedNotification,
          payload: jsonEncode(message.data),
        ),
      );
    });

    // App launched from a terminated state by tapping a notification.
    FirebaseMessaging.instance.getInitialMessage().then((
      RemoteMessage? message,
    ) {
      if (message == null) return;

      log("FCM Initial Message: ${jsonEncode(message.data)}");
      _onNotificationSelected(
        NotificationResponse(
          notificationResponseType:
              NotificationResponseType.selectedNotification,
          payload: jsonEncode(message.data),
        ),
      );
    });
  }

  Future<void> _showNotification({
    required int messageId,
    String? title,
    String? body,
    required String payload,
  }) async {
    var androidDetails = AndroidNotificationDetails(
      _channelId,
      "AfkarNew Channel",
      channelDescription: "Default channel for notifications",
      playSound: true,
      enableVibration: true,
      importance: Importance.max,
      priority: Priority.high,
      icon: '@drawable/logo_noti',
      // Tints the white small icon with the logo's orange.
      color: const Color(0xFFF56A0A),
      colorized: false,
    );

    var iosDetails = const DarwinNotificationDetails(presentSound: true);

    var details = NotificationDetails(android: androidDetails, iOS: iosDetails);

    await flutterLocalNotificationsPlugin.show(
      messageId,
      title,
      body,
      details,
      payload: payload,
    );
  }

  /// Local alert raised by the price watch when a watched product gets
  /// cheaper. Tapping it opens the price watch screen.
  Future<void> showPriceDropNotification({
    required String productId,
    required String title,
    required String body,
  }) async {
    try {
      await _showNotification(
        messageId: productId.hashCode & 0x7fffffff,
        title: title,
        body: body,
        payload: jsonEncode({
          'notification_type_id': priceDropType,
          'product_id': productId,
        }),
      );
    } catch (e) {
      log('Price drop notification failed: $e');
    }
  }

  static const String priceDropType = 'price_drop';

  void _onNotificationSelected(NotificationResponse response) {
    if (response.payload == null) return;

    Map<String, dynamic> data = jsonDecode(response.payload!);

    // Example: handle routing by notification type
    String type = data['notification_type_id'].toString();
    log("Notification Type: $type");

    switch (type) {
      case priceDropType:
        NavigationService.navigatorKey.currentState?.pushNamed(
          AppRoutes.priceWatch,
        );
        break;
      case "1":
        // TODO: route based on notification_type_id
        break;
      case "30":
        // Silent / custom handling
        break;
      default:
        // Default action
        break;
    }
  }

  void _handleSilent(Map<String, dynamic> data) {
    String productId = data['product_id'].toString();
    String userId = data['user_id'].toString();
    switch (data['notification_type_id'].toString()) {
      case "30":
        break;
    }
    log("Silent Notification: ${jsonEncode(data)}");
  }

  // Optional: background handler
  static Future<void> firebaseMessagingBackgroundHandler(
    RemoteMessage message,
  ) async {
    // iOS has no GoogleService-Info.plist, so options must be passed explicitly.
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    log("Background message received: ${message.messageId}");
  }
}
