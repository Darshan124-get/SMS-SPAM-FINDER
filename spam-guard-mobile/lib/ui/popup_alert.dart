import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();

/// Initialize local notifications
Future<void> initializeNotifications() async {
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
  );

  await _notifications.initialize(
    initializationSettings,
  );
}

/// Request notification permissions
Future<bool> requestNotificationPermissions() async {
  final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
      _notifications.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  if (androidImplementation != null) {
    final bool? granted = await androidImplementation.requestNotificationsPermission();
    return granted ?? false;
  }
  return false;
}

/// Show spam alert popup
Future<void> showSpamAlert({
  required String sender,
  required String message,
  required double confidence,
}) async {
  // Show system notification
  const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
    'spam_alerts',
    'Spam Alerts',
    channelDescription: 'Notifications for detected spam messages',
    importance: Importance.high,
    priority: Priority.high,
    showWhen: true,
  );

  const NotificationDetails notificationDetails = NotificationDetails(
    android: androidDetails,
  );

  await _notifications.show(
    0,
    '⚠️ Spam Detected!',
    'From: $sender\nConfidence: ${(confidence * 100).toStringAsFixed(1)}%',
    notificationDetails,
    payload: message,
  );
}

/// Show spam alert dialog (for in-app popup)
Future<void> showSpamDialog({
  required BuildContext context,
  required String sender,
  required String message,
  required double confidence,
}) async {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.red),
            SizedBox(width: 8),
            Text('Spam Detected!'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('From: $sender'),
            const SizedBox(height: 8),
            Text('Confidence: ${(confidence * 100).toStringAsFixed(1)}%'),
            const SizedBox(height: 12),
            const Text('Message:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                message.length > 100 ? '${message.substring(0, 100)}...' : message,
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Dismiss'),
          ),
          TextButton(
            onPressed: () {
              // TODO: Implement block functionality
              Navigator.of(context).pop();
            },
            child: const Text('Block'),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
          ),
        ],
      );
    },
  );
}

