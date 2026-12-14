import 'dart:ui' show Color, DartPluginRegistrant;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'intention.dart';

final _plugin = FlutterLocalNotificationsPlugin();
const _nudgeId = 1;
const _questionId = 2;
const _intentPrefix = 'intent_';
const _choices = [5, 15, 30];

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
    onDidReceiveNotificationResponse: (r) {
      if (r.actionId?.startsWith(_intentPrefix) ?? false) return onIntentionResponse(r);
      onTap(r.payload);
    },
    onDidReceiveBackgroundNotificationResponse: onIntentionResponse,
  );
}

String nudgeBody(String appName, int minutes, {int? intendedMin}) => intendedMin == null
    ? "You've been on $appName for $minutes min. Take a 1-minute breather?"
    : 'You said $intendedMin min on $appName. Take a 1-minute breather?';

/// Only payloads that name a route navigate; the question's payload is a session key.
bool isRoutePayload(String? p) => p != null && p.startsWith('/');

Future<void> showNudge(String appName, int minutes, {int? intendedMin}) {
  final body = nudgeBody(appName, minutes, intendedMin: intendedMin);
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

/// "How long do you plan to stay?" when a tracked app opens at bedtime. Quiet, asked once per session, and
/// gone after a minute if ignored. The buttons answer without opening DoomTrack.
Future<void> showIntentionQuestion(String appName, String sessionKey) => _plugin.show(
  id: _questionId,
  title: 'How long do you plan to stay?',
  body: "On $appName. I'll check in when the time's up.",
  notificationDetails: intentionDetails(),
  payload: sessionKey,
);

NotificationDetails intentionDetails() => NotificationDetails(
  android: AndroidNotificationDetails(
    'checkins',
    'Bedtime check-ins',
    channelDescription: 'Asks how long you plan to stay when a social app opens at bedtime',
    importance: Importance.high,
    priority: Priority.high,
    playSound: false,
    enableVibration: false,
    timeoutAfter: 60000,
    color: const Color(0xFFFFA62B), // sodium amber, like the nudge
    largeIcon: const DrawableResourceAndroidBitmap('cappy_peek'),
    // Own group, so Android never bundles it with the watcher notification and hides its buttons.
    groupKey: 'com.doomtrack.doomtrack.CHECKIN',
    actions: [
      for (final m in _choices)
        AndroidNotificationAction('$_intentPrefix$m', '$m min', showsUserInterface: false, cancelNotification: true),
    ],
  ),
);

/// A tapped "5/15/30 min" button. Runs in a background isolate, so the choice reaches the watcher
/// through SharedPreferences.
@pragma('vm:entry-point')
void onIntentionResponse(NotificationResponse r) async {
  final minutes = int.tryParse(r.actionId?.replaceFirst(_intentPrefix, '') ?? '');
  if (!(r.actionId?.startsWith(_intentPrefix) ?? false) || minutes == null || r.payload == null) return;
  DartPluginRegistrant.ensureInitialized();
  await saveIntention(Intention(r.payload!, minutes));
}
