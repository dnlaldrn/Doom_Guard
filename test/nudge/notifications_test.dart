import 'package:doomtrack/nudge/intention.dart';
import 'package:doomtrack/nudge/notifications.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test("nudge body keeps today's wording without a choice", () =>
      expect(nudgeBody('Instagram', 12), "You've been on Instagram for 12 min. Take a 1-minute breather?"));

  test('nudge body names the choice', () =>
      expect(nudgeBody('Instagram', 16, intendedMin: 15), 'You said 15 min on Instagram. Take a 1-minute breather?'));

  test('only route payloads navigate', () {
    expect(isRoutePayload('/breathing'), isTrue);
    expect(isRoutePayload('com.instagram.android@123'), isFalse); // the question's payload
    expect(isRoutePayload(null), isFalse);
  });

  test('a tapped action saves the intention for that session', () async {
    SharedPreferences.setMockInitialValues({});
    onIntentionResponse(const NotificationResponse(
        notificationResponseType: NotificationResponseType.selectedNotificationAction,
        actionId: 'intent_15',
        payload: 'com.instagram.android@123'));
    await pumpEventQueue();
    expect(await loadIntention(), const Intention('com.instagram.android@123', 15));
  });
}
