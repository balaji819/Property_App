// lib/services/firebase_notification_service.dart
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// Global navigator key to handle navigation from background
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

/// Background message handler (must be top-level function)
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print("Background message received!");
  print("Title: ${message.notification?.title}");
  print("Body: ${message.notification?.body}");
  print("Data: ${message.data}");
}

class NotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
  FlutterLocalNotificationsPlugin();

  // Store the property provider callback
  Function(String)? _onPropertyIdReceived;

  /// Initialize FCM and Local Notifications
  Future<void> initialize() async {
    print("nitializing Notification Service...");

    // Request permission for iOS
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    print("Notification Permission: ${settings.authorizationStatus}");

    // Get FCM token
    String? token = await _messaging.getToken();
    print("📱 FCM Token: $token");

    // Listen for token refresh
    _messaging.onTokenRefresh.listen((newToken) {
      print(" FCM Token Refreshed: $newToken");
      // TODO: Send new token to your server if needed
    });

    // Initialize local notifications
    await _initializeLocalNotifications();

    // Set background message handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Listen to foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Listen when app is opened from notification
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

    // Check if app was opened from terminated state
    RemoteMessage? initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      print(" App opened from terminated state");
      _handleNotificationTap(initialMessage);
    }

    print(" Notification Service Initialized");
  }

  /// Initialize local notifications for Android
  Future<void> _initializeLocalNotifications() async {
    const AndroidInitializationSettings androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosSettings =
    DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      settings,
      onDidReceiveNotificationResponse: _onLocalNotificationTap,
    );

    // Create notification channel for Android
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'property_channel',
      'Property Notifications',
      description: 'Notifications for property updates',
      importance: Importance.high,
      enableVibration: true,
      playSound: true,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    print("Local Notifications Initialized");
  }

  /// Handle foreground messages
  void _handleForegroundMessage(RemoteMessage message) {
    print(" Foreground message received!");

    if (message.notification != null) {
      print("Title: ${message.notification!.title}");
      print("Body: ${message.notification!.body}");
    }

    if (message.data.isNotEmpty) {
      print("Data: ${message.data}");
    }

    // Show local notification when in foreground
    _showLocalNotification(message);
  }

  /// Show local notification
  Future<void> _showLocalNotification(RemoteMessage message) async {
    const AndroidNotificationDetails androidDetails =
    AndroidNotificationDetails(
      'property_channel',
      'Property Notifications',
      channelDescription: 'Notifications for property updates',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      enableVibration: true,
      playSound: true,
      styleInformation: BigTextStyleInformation(''),
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      message.hashCode,
      message.notification?.title ?? 'Property Update',
      message.notification?.body ?? '',
      details,
      payload: message.data['propertyId'] ?? '',
    );

    print(" Local notification displayed");
  }

  /// Handle notification tap from background/terminated state
  void _handleNotificationTap(RemoteMessage message) {
    print(" Notification tapped!");
    print("Data: ${message.data}");

    final propertyId = message.data['propertyId'];
    if (propertyId != null && propertyId.isNotEmpty) {
      print(" Opening property details for: $propertyId");

      // Delay navigation slightly to ensure app is ready
      Future.delayed(const Duration(milliseconds: 500), () {
        _navigateToPropertyDetails(propertyId);
      });
    } else {
      print(" No propertyId found in notification data");
    }
  }

  /// Handle local notification tap
  void _onLocalNotificationTap(NotificationResponse response) {
    print(" Local notification tapped!");
    print("Payload: ${response.payload}");

    final propertyId = response.payload;

    if (propertyId != null && propertyId.isNotEmpty) {
      print("Opening property details for: $propertyId");
      _navigateToPropertyDetails(propertyId);
    } else {
      print("No propertyId found in notification payload");
    }
  }

  /// Navigate to property details
  void _navigateToPropertyDetails(String propertyId) {
    print("Attempting to navigate to property: $propertyId");

    if (_onPropertyIdReceived != null) {
      print("Using callback navigation");
      _onPropertyIdReceived!(propertyId);
    } else if (navigatorKey.currentState != null) {
      print("Using fallback navigation");
      // Fallback: use global navigator key
      // Note: You'll need to implement property fetching here
      print("Property ID to open: $propertyId");
    } else {
      print("Navigation failed: No context available");
    }
  }

  /// Set callback for property navigation
  void setPropertyNavigationCallback(Function(String) callback) {
    _onPropertyIdReceived = callback;
    print(" Navigation callback registered");
  }

  /// Send notification for image upload (Local notification)
  Future<void> sendImageUploadNotification({
    required String propertyId,
    required String propertyTitle,
  }) async {
    print(" Sending image upload notification for property: $propertyId");

    try {
      // Show local notification
      const AndroidNotificationDetails androidDetails =
      AndroidNotificationDetails(
        'property_channel',
        'Property Notifications',
        channelDescription: 'Notifications for property updates',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
        enableVibration: true,
        playSound: true,
        styleInformation: BigTextStyleInformation(''),
      );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const NotificationDetails details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      // Generate unique notification ID
      final notificationId = DateTime.now().millisecondsSinceEpoch ~/ 1000;

      await _localNotifications.show(
        notificationId,
        ' Image Uploaded',
        'Image uploaded successfully for $propertyTitle',
        details,
        payload: propertyId,
      );

      print("  Notification sent successfully!");
      print("   Property ID: $propertyId");
      print("   Property Title: $propertyTitle");
      print("   Notification ID: $notificationId");
    } catch (e) {
      print(" Error sending notification: $e");
      rethrow;
    }
  }

  /// Send notification for image upload (Using FCM - requires backend)
  Future<void> sendImageUploadNotificationViaFCM({
    required String propertyId,
    required String propertyTitle,
    String? fcmToken,
  }) async {
    print(" Sending FCM notification for property: $propertyId");
  }

  /// Get FCM token
  Future<String?> getFCMToken() async {
    try {
      String? token = await _messaging.getToken();
      print("Current FCM Token: $token");
      return token;
    } catch (e) {
      print("Error getting FCM token: $e");
      return null;
    }
  }

  /// Delete FCM token (for logout)
  Future<void> deleteFCMToken() async {
    try {
      await _messaging.deleteToken();
      print("FCM Token deleted");
    } catch (e) {
      print(" Error deleting FCM token: $e");
    }
  }

  /// Subscribe to topic
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _messaging.subscribeToTopic(topic);
      print("Subscribed to topic: $topic");
    } catch (e) {
      print("Error subscribing to topic: $e");
    }
  }

  /// Unsubscribe from topic
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _messaging.unsubscribeFromTopic(topic);
      print("Unsubscribed from topic: $topic");
    } catch (e) {
      print("Error unsubscribing from topic: $e");
    }
  }

  /// Check if notifications are enabled
  Future<bool> areNotificationsEnabled() async {
    try {
      final settings = await _messaging.getNotificationSettings();
      return settings.authorizationStatus == AuthorizationStatus.authorized;
    } catch (e) {
      print(" Error checking notification status: $e");
      return false;
    }
  }

  /// Request notification permissions (iOS)
  Future<bool> requestPermissions() async {
    try {
      NotificationSettings settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        print("Notification permissions granted");
        return true;
      } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
        print("Provisional notification permissions granted");
        return true;
      } else {
        print("Notification permissions denied");
        return false;
      }
    } catch (e) {
      print(" Error requesting permissions: $e");
      return false;
    }
  }

  /// Cancel a specific notification
  Future<void> cancelNotification(int notificationId) async {
    try {
      await _localNotifications.cancel(notificationId);
      print("Notification $notificationId cancelled");
    } catch (e) {
      print("Error cancelling notification: $e");
    }
  }

  /// Cancel all notifications
  Future<void> cancelAllNotifications() async {
    try {
      await _localNotifications.cancelAll();
      print("All notifications cancelled");
    } catch (e) {
      print(" Error cancelling all notifications: $e");
    }
  }

  /// Get pending notifications
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    try {
      final pending = await _localNotifications.pendingNotificationRequests();
      print("Pending notifications: ${pending.length}");
      return pending;
    } catch (e) {
      print("Error getting pending notifications: $e");
      return [];
    }
  }

  /// Get active notifications (Android only)
  Future<List<ActiveNotification>> getActiveNotifications() async {
    try {
      final active = await _localNotifications
          .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
          ?.getActiveNotifications();

      print("Active notifications: ${active?.length ?? 0}");
      return active ?? [];
    } catch (e) {
      print("Error getting active notifications: $e");
      return [];
    }
  }

  /// Schedule a notification
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    String? payload,
  }) async {
    try {
      const AndroidNotificationDetails androidDetails =
      AndroidNotificationDetails(
        'property_channel',
        'Property Notifications',
        channelDescription: 'Notifications for property updates',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      );

      const NotificationDetails details = NotificationDetails(
        android: androidDetails,
      );
    } catch (e) {
      print("Error scheduling notification: $e");
    }
  }

  /// Show notification with custom style
  Future<void> showCustomNotification({
    required int id,
    required String title,
    required String body,
    String? bigText,
    String? payload,
  }) async {
    try {
      final AndroidNotificationDetails androidDetails =
      AndroidNotificationDetails(
        'property_channel',
        'Property Notifications',
        channelDescription: 'Notifications for property updates',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
        enableVibration: true,
        playSound: true,
        styleInformation: bigText != null
            ? BigTextStyleInformation(bigText)
            : const DefaultStyleInformation(true, true),
      );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      final NotificationDetails details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _localNotifications.show(
        id,
        title,
        body,
        details,
        payload: payload,
      );

      print(" Custom notification shown: $title");
    } catch (e) {
      print(" Error showing custom notification: $e");
    }
  }

  /// Dispose (cleanup)
  void dispose() {
    print(" Notification Service disposed");
  }
}