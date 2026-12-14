# Intention Check: Design Spec

Date: 2026-12-14
Status: Approved in conversation ("start writing the design")
Origin: Stage 7 (stretch) of `docs/superpowers/specs/2026-11-06-doomtrack-design.md`

## 1. Why

The nudge holds people to a limit they set once in Settings. The intention check asks them, as they open
a social app at bedtime, how long they plan to stay. The nudge then holds them to their own promise from a
minute ago. That fits "interrupt kindly" and "the person sets the rules" (PRODUCT.md) better than a
standing limit.

## 2. Goals, non-goals, anti-goals

**Goals**
- When a tracked app opens during bedtime, one quiet notification asks "How long do you plan to stay?",
  with the buttons 5 min, 15 min and 30 min.
- The chosen minutes replace the limit for that session only. The nudge then says what they chose.
- Ignoring the question changes nothing: the normal limit applies.
- A Settings switch, "Ask how long first", is on by default.

**Non-goals**
- No custom minutes and no more than three buttons (Android's limit).
- No history of choices and no reporting on kept or broken promises.
- No change to the breathing and activities flow.

**Anti-goals**
- The question sounds like a scold, makes a sound, or nags. It's asked once per session and never repeated.
- A tap on a button opens DoomTrack and pulls the person out of their app.

## 3. Approaches

| Approach | Trade-off | Decision |
|---|---|---|
| **Store the choice in SharedPreferences; the watcher reads it each tick** | The button tap runs in its own background isolate, and so does the watcher. A shared, persisted value is the only link that needs no new plumbing. `SettingsStore.load()` already calls `reload()` every tick for exactly this reason | **Chosen** |
| Send the choice to the watcher with `FlutterForegroundTask.sendDataToTask` | Direct, but the action handler's isolate isn't the UI isolate, so it may not reach the task. It's also lost if the service restarts | Not chosen |
| Ask in an in-app screen | Pulls the person out of their app, against the anti-goal | Ruled out |

## 4. How it behaves

**When it asks.** On a watcher tick (every 15 s) during bedtime, if "Ask how long first" is on and the
current tracked session hasn't been asked yet, show the question. A session is identified by
`package@startMs`, the same key the nudge decider already uses. Each session is asked at most once. Demo
mode counts as bedtime, as it does for nudges.

**The question.**
- Title: "How long do you plan to stay?"
- Body: "On Instagram. I'll check in when the time's up." (the app's name)
- Actions: "5 min", "15 min", "30 min". Each has `showsUserInterface: false`, so it doesn't open the app,
  and `cancelNotification: true`.
- It goes on its own channel, "Bedtime check-ins", with high importance (heads-up), no sound and no
  vibration. `timeoutAfter` is 60 s, so an ignored question clears itself.
- It uses its own notification id, separate from the nudge's, and the `cappy_peek` large icon.
- Tapping the body opens DoomTrack as any notification does (an Android constraint). The payload is the
  session key, which the action handler needs. The app navigates only on payloads that start with `/`, so
  this tap just opens the app. Swiping it away is how you ignore it.

**The choice.**
- A top-level `@pragma('vm:entry-point')` background response handler, set through `initNotifications`'
  `onDidReceiveBackgroundNotificationResponse`, saves `intention = "<sessionKey>|<minutes>"` in
  SharedPreferences.
- Only the latest choice is kept. A new session's key never matches an old choice, so old choices expire
  on their own.

**The limit.**
- Each tick, the watcher computes the limit as the stored minutes × 60 if the stored key equals the
  current session's key, otherwise `effectiveLimitSec`.
- `NudgeDecider.shouldNudge` is unchanged; it just receives that limit.
- When the chosen limit was used, the nudge body reads "You said 15 min on Instagram. Take a 1-minute
  breather?". Otherwise it keeps today's wording. The title and the breathing flow are unchanged.

**Setting.** Under Settings → Bedtime, after the limit: a `SwitchListTile` titled "Ask how long first",
subtitled "When a tracked app opens at bedtime". It's stored as `askIntention` in `Settings`, default
`true`.

## 5. Code shape

Logic goes into pure, testable units:
- `Intention.parse(String?)` and `toString()`
- `limitFor(sessionKey, intention, fallbackSec)`
- `NudgeDecider.shouldAsk(current, inBedtime)`, once per key, kept separate from the nudged key

Plugin calls stay thin, in `notifications.dart` (`showIntentionQuestion`, the background handler) and
`bedtime_watcher.dart` (wiring). The notification channel and the action ids are constants.

## 6. Testing

**Unit tests:**
- `shouldAsk` is true once per new session in bedtime, false outside bedtime, false for the same session
  again, and independent of `shouldNudge`
- `limitFor` uses the intention only when the key matches, and falls back otherwise
- `Intention` round-trips through a string, and bad strings give null
- `Settings` round-trips `askIntention`, and it defaults to true
- the nudge body wording with and without an intention

**Emulator, demo mode on:**
- open a tracked app: the question appears within about 15 s
- pick 5 min: no nudge at 30 s, and the nudge "You said 5 min on …" about 5 minutes later
- ignore it: the normal 30 s demo nudge

**Device checklist:** add a row 7.1 for the same check on phones.

## 7. Left to the builder

The exact handler and constant names, and how `showNudge` takes the intended minutes. The emulator needs a
tracked app installed; YouTube is preinstalled on Google APIs images.
