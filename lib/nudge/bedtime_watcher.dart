import 'dart:ui' show Color;

import 'package:flutter_foreground_task/flutter_foreground_task.dart';

import '../settings/settings.dart';
import '../tracking/session_builder.dart';
import '../tracking/tracked_apps.dart';
import '../tracking/usage_source.dart';
import 'intention.dart';
import 'notifications.dart';
import 'nudge_decider.dart';

const kLookbackMs = 2 * 3600 * 1000;

@pragma('vm:entry-point')
void _startCallback() => FlutterForegroundTask.setTaskHandler(_BedtimeTaskHandler());

class _BedtimeTaskHandler extends TaskHandler {
  final _decider = NudgeDecider();
  var _busy = false;

  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) => initNotifications((_) {});

  @override
  void onRepeatEvent(DateTime timestamp) async {
    if (_busy) return; // a slow query must not overlap the next tick
    _busy = true;
    try {
      final s = await SettingsStore.load(); // reloaded every tick so setting changes apply
      final now = DateTime.now();
      if (!s.inBedtime(now)) return;
      final nowMs = now.millisecondsSinceEpoch;
      // The session's start event must be inside the window, or it isn't seen at all.
      // shortcut: a session open for over 2h is missed; raise kLookbackMs if testers hit that.
      final sessions = buildSessions(await queryEvents(nowMs - kLookbackMs, nowMs),
          windowEndMs: nowMs, appNames: kDefaultTrackedApps, onlyPackages: s.tracked);
      final current = sessions.isNotEmpty && sessions.last.endMs == nowMs ? sessions.last : null;
      if (current == null) return;
      final key = NudgeDecider.keyOf(current);
      if (s.askIntention && _decider.shouldAsk(current: current, inBedtime: true, nowMs: nowMs, limitSec: s.effectiveLimitSec)) {
        await showIntentionQuestion(current.appName, key);
      }
      // A "5/15/30 min" answer replaces the limit for this session only.
      final intention = await loadIntention();
      final chosen = intention != null && intention.sessionKey == key;
      final limitSec = limitFor(key, intention, s.effectiveLimitSec);
      if (_decider.shouldNudge(current: current, nowMs: nowMs, limitSec: limitSec, inBedtime: true)) {
        await showNudge(current.appName, ((nowMs - current.startMs) / 60000).ceil(),
            intendedMin: chosen ? intention.minutes : null);
      }
    } finally {
      _busy = false;
    }
  }

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {}
}

/// Starts the always-on watcher if it isn't running. Safe to call repeatedly.
// shortcut: always-on service avoids an alarm scheduler; add android_alarm_manager_plus to start/stop at bedtime edges if the persistent notification bothers testers.
Future<void> startWatcher() async {
  FlutterForegroundTask.init(
    androidNotificationOptions: AndroidNotificationOptions(
      channelId: 'watcher',
      channelName: 'Bedtime watcher',
      channelDescription: 'Keeps DoomTrack able to nudge you at bedtime',
      channelImportance: NotificationChannelImportance.MIN,
      priority: NotificationPriority.MIN,
    ),
    iosNotificationOptions: const IOSNotificationOptions(showNotification: false),
    foregroundTaskOptions: ForegroundTaskOptions(
      eventAction: ForegroundTaskEventAction.repeat(15000),
      autoRunOnBoot: true,
      allowWakeLock: false, // scrolling keeps the screen (and CPU) on; a 24/7 lock only drains battery
    ),
  );
  if (await FlutterForegroundTask.isRunningService) {
    // A running (or boot-restarted) service keeps the icon it started with; refresh it so updates reach existing installs.
    await FlutterForegroundTask.updateService(notificationIcon: _watcherIcon);
    return;
  }
  await FlutterForegroundTask.startService(
    serviceTypes: [ForegroundServiceTypes.specialUse],
    notificationTitle: 'DoomTrack bedtime watcher',
    notificationText: 'Watching for late-night scrolling',
    notificationIcon: _watcherIcon,
    callback: _startCallback,
  );
}

// Warm ash, not amber: the watcher is ambient, the nudge is the one lit moment.
const _watcherIcon = NotificationIcon(metaDataName: 'com.doomtrack.doomtrack.WATCHER_ICON', backgroundColor: Color(0xFF77706A));
