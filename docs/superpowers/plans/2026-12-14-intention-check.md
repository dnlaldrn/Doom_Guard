# Intention Check Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** When a tracked app opens at bedtime, ask "How long do you plan to stay?" (5 / 15 / 30 min) and
nudge at the chosen time for that session.

**Architecture:** Pure logic (`Intention`, `limitFor`, `NudgeDecider.shouldAsk`, `nudgeBody`) carries the
tests. The answer travels from the notification's background action handler to the watcher isolate
through SharedPreferences, which the watcher already reloads every tick.

**Tech Stack:** Flutter (Android), `flutter_local_notifications` ^22.3.3 (notification actions, background
response handler), `shared_preferences` ^2.5.6, `flutter_foreground_task`, `flutter_test`.

**Spec:** `docs/superpowers/specs/2026-12-14-intention-check-design.md`

## Global Constraints

- No new package and no new permission.
- Copy is exact:
  - question title: "How long do you plan to stay?"
  - question body: "On <App>. I'll check in when the time's up."
  - actions: "5 min", "15 min", "30 min"
  - nudge body with a choice: "You said <N> min on <App>. Take a 1-minute breather?"
  - nudge body without one: unchanged
  - setting: "Ask how long first", subtitle "When a tracked app opens at bedtime"
- Ask at most once per session (key `package@startMs`), only during bedtime (demo mode counts), and only
  when `askIntention` is on (default `true`).
- The question has no sound and no vibration, high importance, `timeoutAfter: 60000`, its own channel
  ("Bedtime check-ins") and its own id. Its actions use `showsUserInterface: false` and
  `cancelNotification: true`.
- A chosen limit applies only to the session it was chosen for. With no choice, `effectiveLimitSec` applies.
- Run `flutter test` and `flutter analyze` from `C:\Appdev\doomtrack`. The baseline is 2 old analyzer
  infos in `test/tracking/session_builder_test.dart`.

## Review Focus

- **A tap on the question's body** must open DoomTrack normally and must not crash on an unknown route.
  The payload carries a session key, not a route. Test in Task 3.
- **A stale choice from an earlier session** must never apply to a new one: keys differ. Test in Task 1.
- **A corrupt or old-format `intention` value** gives null and the normal limit. Test in Task 1.
- **A choice that's shorter than the time already spent** (they answer 5 min, 8 minutes in) brings the
  nudge on the next tick, once. Test in Task 1.
- **Turning the setting off mid-night** stops new questions from the next tick, because settings reload
  every tick. Check on the emulator in Task 4.

---

### Task 1: Intention logic and storage

**Files:**
- Create: `lib/nudge/intention.dart`
- Modify: `lib/nudge/nudge_decider.dart`
- Test: `test/nudge/intention_test.dart`, `test/nudge/nudge_decider_test.dart`

**Interfaces:**
- Produces:
  - `class Intention { final String sessionKey; final int minutes; const Intention(this.sessionKey, this.minutes); static Intention? parse(String? s); String toString(); }`,
    with equality, in the format `"<key>|<minutes>"`
  - `int limitFor(String sessionKey, Intention? intention, int fallbackSec)`
  - `Future<void> saveIntention(Intention i)` and `Future<Intention?> loadIntention()` (it reloads first),
    with the SharedPreferences key `'intention'`
  - `static String NudgeDecider.keyOf(Session s)` returns `'${s.package}@${s.startMs}'`
  - `bool NudgeDecider.shouldAsk({required Session? current, required bool inBedtime})`

- [ ] **Step 1: Write the failing tests**

In `test/nudge/intention_test.dart`:

```dart
test('round-trips', () => expect(Intention.parse(const Intention('a@1', 15).toString()), const Intention('a@1', 15)));
test('bad strings give null', () {
  for (final s in [null, '', 'a@1', 'a@1|', 'a@1|x', '|5', 'a@1|0', 'a@1|-5']) {
    expect(Intention.parse(s), isNull, reason: '$s');
  }
});
test('limit uses the intention only for its session', () {
  expect(limitFor('a@1', const Intention('a@1', 5), 600), 300);
  expect(limitFor('a@2', const Intention('a@1', 5), 600), 600); // stale choice from an earlier session
  expect(limitFor('a@1', null, 600), 600);
});
test('saved intention loads back', () async {
  SharedPreferences.setMockInitialValues({});
  await saveIntention(const Intention('a@1', 30));
  expect(await loadIntention(), const Intention('a@1', 30));
});
test('corrupt stored value loads as null', () async {
  SharedPreferences.setMockInitialValues({'intention': 'garbage'});
  expect(await loadIntention(), isNull);
});
```

Append to `test/nudge/nudge_decider_test.dart`:

```dart
test('asks once per session in bedtime', () {
  final d = NudgeDecider();
  expect(d.shouldAsk(current: s0, inBedtime: true), isTrue);
  expect(d.shouldAsk(current: s0, inBedtime: true), isFalse);
  expect(d.shouldAsk(current: const Session('com.instagram.android', 'Instagram', 100000, 0), inBedtime: true), isTrue);
});
test('never asks outside bedtime or with no session', () {
  expect(NudgeDecider().shouldAsk(current: s0, inBedtime: false), isFalse);
  expect(NudgeDecider().shouldAsk(current: null, inBedtime: true), isFalse);
});
test('asking does not use up the nudge', () {
  final d = NudgeDecider()..shouldAsk(current: s0, inBedtime: true);
  expect(ask(d, s0, 31), isTrue);
});
test('a choice shorter than time already spent nudges once on the next tick', () {
  final d = NudgeDecider();
  final limit = limitFor(NudgeDecider.keyOf(s0), Intention(NudgeDecider.keyOf(s0), 5), 600);
  expect(d.shouldNudge(current: s0, nowMs: 480 * 1000, limitSec: limit, inBedtime: true), isTrue);
  expect(d.shouldNudge(current: s0, nowMs: 495 * 1000, limitSec: limit, inBedtime: true), isFalse);
});
expect(NudgeDecider.keyOf(s0), 'com.instagram.android@0'); // inside a test('keyOf', ...)
```

- [ ] **Step 2: Run them and see them fail**

Run: `flutter test test/nudge`
Expected: compile errors (`Intention`, `limitFor`, `shouldAsk`, `keyOf` not defined).

- [ ] **Step 3: Implement**

- Write `intention.dart` with the Interfaces above. `parse` accepts only a non-empty key and a positive
  integer.
- In `NudgeDecider`, add `keyOf` and use it in `shouldNudge`. Add a separate `_askedKey` for `shouldAsk`.
  `shouldNudge` itself is otherwise unchanged.

- [ ] **Step 4: Run the tests and see them pass**

Run: `flutter test`, then `flutter analyze`
Expected: all pass, and no new analyzer issues.

- [ ] **Step 5: Commit**: `feat: intention logic and storage`

### Task 2: The "Ask how long first" setting

**Files:**
- Modify: `lib/settings/settings.dart`, `lib/screens/settings_screen.dart`
- Test: `test/settings/settings_test.dart`

**Interfaces:**
- Produces: `bool Settings.askIntention` (constructor parameter `this.askIntention = true`), stored under
  `'askIntention'`.

- [ ] **Step 1: Write the failing tests**

```dart
test('askIntention defaults to on', () async {
  SharedPreferences.setMockInitialValues({});
  expect((await SettingsStore.load()).askIntention, isTrue);
});
test('askIntention round-trips', () async {
  SharedPreferences.setMockInitialValues({});
  await SettingsStore.save(Settings(askIntention: false));
  expect((await SettingsStore.load()).askIntention, isFalse);
});
```

- [ ] **Step 2: Run them and see them fail** with `flutter test test/settings`. Expected: compile error
  (no `askIntention`).
- [ ] **Step 3: Implement**
  - Add the field, load it (`?? true`) and save it.
  - In Settings → Bedtime, after the limit tile, add
    `SwitchListTile(secondary: const Icon(Icons.help_outline_rounded), title: const Text('Ask how long first'), subtitle: const Text('When a tracked app opens at bedtime'), value: s.askIntention, onChanged: (on) => _update((s) => s.askIntention = on))`.
- [ ] **Step 4: Run** `flutter test`, then `flutter analyze`. Expected: all pass.
- [ ] **Step 5: Commit**: `feat: ask-how-long setting`

### Task 3: The question notification, the answer, and the wiring

**Files:**
- Modify: `lib/nudge/notifications.dart`, `lib/nudge/bedtime_watcher.dart`, `lib/main.dart`,
  `docs/device-checklist.md`
- Test: `test/nudge/notifications_test.dart`

**Interfaces:**
- Consumes: Task 1's `Intention`, `saveIntention`, `loadIntention`, `limitFor`, `NudgeDecider.keyOf` and
  `shouldAsk`. Task 2's `Settings.askIntention`.
- Produces:
  - `String nudgeBody(String appName, int minutes, {int? intendedMin})`
  - `Future<void> showNudge(String appName, int minutes, {int? intendedMin})`
  - `Future<void> showIntentionQuestion(String appName, String sessionKey)`
  - `@pragma('vm:entry-point') void onIntentionResponse(NotificationResponse r)`
  - `bool isRoutePayload(String? p)` returns `p != null && p.startsWith('/')`

- [ ] **Step 1: Write the failing tests** in `test/nudge/notifications_test.dart`:

```dart
test('nudge body keeps today\'s wording without a choice', () =>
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
      actionId: 'intent_15', payload: 'com.instagram.android@123'));
  await pumpEventQueue();
  expect(await loadIntention(), const Intention('com.instagram.android@123', 15));
});
```

- [ ] **Step 2: Run them and see them fail** with `flutter test test/nudge/notifications_test.dart`.
  Expected: compile errors.

- [ ] **Step 3: Implement**
  - **`notifications.dart`**
    - Add the constants `_questionId = 2`, the channel `'checkins'` / `'Bedtime check-ins'`, and the
      action ids `intent_5`, `intent_15` and `intent_30`.
    - `showNudge` uses `nudgeBody`.
    - `showIntentionQuestion` shows the Global Constraints copy:
      - `AndroidNotificationDetails` with `importance: Importance.high`, `priority: Priority.high`,
        `playSound: false`, `enableVibration: false`, `timeoutAfter: 60000`, the `cappy_peek` large icon
        and the amber `color`
      - three `AndroidNotificationAction`s with `showsUserInterface: false` and `cancelNotification: true`
      - `payload: sessionKey`
    - `onIntentionResponse`:
      - call `DartPluginRegistrant.ensureInitialized()` first (`dart:ui`)
      - if `actionId` starts with `intent_` and the payload is non-null, call
        `saveIntention(Intention(payload, minutes))`
    - Pass it to `initialize` as `onDidReceiveBackgroundNotificationResponse`.
    - Foreground responses whose `actionId` is an intent id also go to `onIntentionResponse`, and don't
      reach `onTap`.
  - **`bedtime_watcher.dart`**, each tick after `current` is found:
    - if `s.askIntention && _decider.shouldAsk(current: current, inBedtime: true)`, call
      `showIntentionQuestion(current!.appName, NudgeDecider.keyOf(current))`
    - `final intention = await loadIntention()`
    - `final key = current == null ? null : NudgeDecider.keyOf(current)`
    - `final limit = key == null ? s.effectiveLimitSec : limitFor(key, intention, s.effectiveLimitSec)`
    - Pass `limit` to `shouldNudge`. Call `showNudge(..., intendedMin: limit != s.effectiveLimitSec ? intention!.minutes : null)`.
  - **`main.dart`**: both the tap handler and the cold-start route push only when
    `isRoutePayload(payload)`.
  - **`device-checklist.md`**: add a row after 6.4:
    `| 7.1 | Intention check | Demo mode on, open Instagram: within ~15 s "How long do you plan to stay?" shows 5/15/30 min; tap 5 min: no nudge at 30 s, then "You said 5 min on Instagram…" about 5 minutes in; next session, swipe the question away: the normal 30 s nudge | | |`

- [ ] **Step 4: Run** `flutter test`, then `flutter analyze`. Expected: all pass, and no new issues.
- [ ] **Step 5: Commit**: `feat: intention check question and wiring`

### Task 4: Check on the emulator

- [ ] **Step 1: Install a debug build** with `flutter run -d emulator-5554 --no-resident`. Grant usage
  access and notifications if asked. Turn Demo mode on, and make sure YouTube is tracked.
- [ ] **Step 2: Ask and choose.** Open YouTube and wait up to 20 s. Expected: the question, with three
  buttons and no sound. Tap "5 min". Expected: no nudge at 30 to 60 s.
- [ ] **Step 3: Nudge at the chosen time.** Keep YouTube open. Expected: at about 5 minutes, the nudge
  "You said 5 min on YouTube…" with Cappy.
- [ ] **Step 4: Ignore and turn off.** Start a new YouTube session and swipe the question away. Expected:
  the normal nudge at about 30 s. Turn "Ask how long first" off and start a new session. Expected: no
  question.
- [ ] **Step 5: Record** what was seen in the ledger. There's no commit unless a fix was needed.
