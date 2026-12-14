# Product

<!-- impeccable:product-schema 1 -->

## Platform

android

## Users

College students first, and anyone else who loses sleep to late-night scrolling. The key moment is in bed, lights off or dim, phone in hand, deep into Instagram, TikTok or YouTube well past the time they meant to sleep. A second, calmer moment is during the day, opening DoomTrack on purpose to see how much they scrolled.

## Product Purpose

DoomTrack tracks time spent in social apps on the phone, shows daily and 7-day reports, and interrupts late-night sessions with a gentle sequence: a notification nudge, then a 60-second breathing pause, then a short list of offline things to do instead. Success means a person notices the late-night scroll, takes the pause, and puts the phone down more often than before.

It is also a capstone project: a live demo of the full flow (tracked app during bedtime → nudge → breathing → activities) is due around 2026-11-26.

## Positioning

DoomTrack never blocks apps and never shames. It watches only the late-night window the person chose, steps in only after a session runs past their own limit, and offers a pause and an alternative rather than a lock screen. All data stays on the phone.

## Operating Context

- Nudges arrive as Android notifications while another app is in the foreground, usually in a dark room.
- Breathing and Activities open from that notification, often at night, so they are seen with eyes adjusted to the dark.
- Home (reports) and Settings are opened deliberately, at any time of day.
- First run walks through three Android permissions in system Settings: usage access (required), notifications, and the battery exemption.
- Demo mode (30-second limit, always counts as bedtime) exists so the flow can be shown live.

## Capabilities and Constraints

- Flutter, Android only (API 24+). No iOS.
- No network calls. Stores only app package/name, session timestamps and durations, plus settings.
- No app blocking, no overlays (`SYSTEM_ALERT_WINDOW`), no AccessibilityService.
- Tracked apps: Instagram, TikTok, Facebook, X, YouTube, Snapchat, Reddit; only installed ones appear in Settings.
- Breathing: 60 s, cycles of 4 s in / 4 s hold / 6 s out, skippable.
- Activities (fixed): Stretch, Journal, Read, Drink water, Set an alarm and sleep.
- Nudge reliability varies on phones that kill background services; this is documented, not hidden.

## Brand Commitments

- Name: DoomTrack.
- Voice: a gentle friend. Warm, calm, no guilt or scolding ("Time to wind down?"). Numbers are stated plainly, never as an accusation.
- No medical claims anywhere: "may help you wind down", never "improves sleep".
- Cappy, a cute front-view capybara (`lib/cappy.dart`, drawings in `docs/cappy/`), is the one committed illustration. No logo is committed yet.

## Evidence on Hand

- The Cappy illustrations exist (`docs/cappy/`). No logo exists.
- No user testimonials or study results exist; none may be invented.
- Real usage data appears only on a device with usage access granted.

## Product Principles

1. Interrupt kindly. The nudge is an invitation, never a punishment.
2. The person sets the rules: their bedtime, their limit, their apps.
3. Night screens must be easy on dark-adapted eyes.
4. Honest numbers: reports match what the phone recorded, with known gaps stated.
5. Private by construction: nothing leaves the phone.

## Accessibility & Inclusion

Late-night use means dim rooms and tired eyes: text and controls must stay readable at low brightness and at larger system font sizes. Breathing guidance must not rely on animation alone (the phase is also shown as text).
