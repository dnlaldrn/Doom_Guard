import 'dart:ui' show Color;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

final _plugin = FlutterLocalNotificationsPlugin();
const _nudgeId = 1;

NotificationDetails _details(String body) => NotificationDetails(
      android: AndroidNotificationDetails('nudges', 'Bedtime nudges',
          channelDescription: 'Reminders to take a breather during bedtime',
          importance: Importance.high,
          priority: Priority.high,
          color: const Color(0xFFFFA62B), // sodium amber
          largeIcon: const DrawableResourceAndroidBitmap('cappy_peek'), // Cappy with a mug, painted by test/tool
          // Own group, so Android never bundles the nudge with the watcher notification; a tap on that
          // bundle opens Home instead of Breathing.
          groupKey: 'com.doomtrack.doomtrack.NUDGE',
          styleInformation: BigTextStyleInformation(body)), // expands to the full invitation
    );

/// Safe to call from both the UI isolate and the watcher isolate.
Future<void> initNotifications(void Function(String? payload) onTap) async {
  await _plugin.initialize(
    settings: const InitializationSettings(android: AndroidInitializationSettings('@drawable/ic_stat_nudge')),
    onDidReceiveNotificationResponse: (r) => onTap(r.payload),
  );
}

Future<void> showNudge(String appName, int minutes) {
  final body = "You've been on $appName for $minutes min. Take a 1-minute breather?";
  return _plugin.show(
    id: _nudgeId,
    title: 'Time for a breather?',
    body: body,
    notificationDetails: _details(body),
    payload: '/breathing',
  );
}

/// Payload of the notification that cold-started the app, if any.
Future<String?> launchPayload() async {
  final d = await _plugin.getNotificationAppLaunchDetails();
  return d?.didNotificationLaunchApp == true ? d!.notificationResponse?.payload : null;
}

AndroidFlutterLocalNotificationsPlugin? get androidNotifications =>
    _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
