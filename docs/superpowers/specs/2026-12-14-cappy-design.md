# Cappy: Design Spec

Date: 2026-12-14
Status: Draft, awaiting approval
Visual reference: the "Cappy, DoomTrack's capybara" design canvas (claude.ai artifact 7v1QVLUJ34RHRzokUycQfS),
and the pose drawings in `docs/cappy/*.svg`

## 1. Why

DoomTrack's voice is already "a gentle friend" (PRODUCT.md): "Time for a breather?", never scolding.
Cappy, a cute capybara, gives that friend a face, so a bedtime nudge feels like someone checking in rather
than an alarm. Capybaras are known for being calm, which is what the app asks of the person.

## 2. Goals, non-goals, anti-goals

**Goals**
- Cappy is a cute, flat 2D capybara, shown from the front only.
- The app draws Cappy in code, so it stays sharp at any size and needs no image files.
- Cappy appears at five moments: nudge, Breathing, Activities, Home and Onboarding.
- On Breathing, Cappy breathes in time with the blinds (4 s in, 4 s hold, 6 s out).
- No new package, no new permission, no network.

**Non-goals**
- No 3D, and no side or three-quarter views.
- No blinking or idle animation. Only Breathing moves.
- Cappy doesn't talk. No speech bubbles, and the app's wording doesn't change.
- No outfits, customisation, sounds or unlockables.
- No Lottie, Rive, flutter_svg or any other package.

**Anti-goals** (a failure even if it works)
- Cappy looks sad, disappointed or worried, or reacts to usage numbers in any way.
- Cappy is the brightest thing on a night screen, or wears amber.
- Cappy delays or blocks the breathing flow.

## 3. Approaches

The look went through three rounds, all on the design canvas. First, live 3D drawn in the app. Then a
realistic 3D capybara shipped as pre-rendered pictures. Then the user settled it: "2d is fine, make the
capybara cute and front view only".

| Approach for the 2D Cappy | Trade-off | Decision |
|---|---|---|
| **Draw it in code with a `CustomPainter`** | About twenty plain shapes (ovals, rounded rectangles, a few curves) copied from the reference SVGs. No assets, no package, sharp at any size. Breathing is one scale on the body. Day and night are one value. | **Chosen** (my call, after the user said 2D is fine) |
| SVG files drawn with flutter_svg | The SVGs ship as they are, but it adds a package, against "no new package" | Ruled out |
| SVGs exported to PNG or WebP pictures | No package, but it needs an export tool and about ten picture files (two themes and breath frames), and pictures blur at sizes they weren't exported for | Not needed |
| Earlier: live 3D, or 3D pictures (Thermion, WebView viewers, flutter_scene were also weighed) | Replaced by the move to 2D. The WebView viewers needed the INTERNET permission, and flutter_scene is experimental | Dropped |

## 4. The character

Cappy is a cute, round capybara facing you. It has a pear-shaped body with a lighter belly and a tall,
softly boxy head. A big rounded snout covers the lower half of the face, with a wide, flat dark nose across
its top and a small "w" mouth below. Small dark eyes with a glint are set high on the head. There are two
little rounded ears on top, a two-hair tuft, rosy cheeks on the snout, small paws and stubby feet. Calm, a
little sleepy, never in a hurry.

**Palette.**

| Part | Colour |
|---|---|
| Fur | `#A0734C` |
| Belly | `#B88E66` |
| Snout and paws | `#8F6443` |
| Ears, feet, tuft | `#7B5638` |
| Inner ears | `#5E4130` |
| Nose and mouth | `#3B2A1F` |
| Eyes | `#1A130D`, with glints in `#F3E7D7` |
| Cheeks | `#C48A72` at 60–65 % |
| Ground shadow | black at 32 % at night, 14 % by day |

Props: cushion `#4A3626`. Mug `#B9AB99`, with cocoa `#4A2E0A` and steam in `#B9AB99` at 55 %. Book cover
`#5E4A3A`, pages `#D9CFC2`, lines `#B9AB99`.

Cappy never wears amber (The Three Meanings Rule in DESIGN.md). The fur sits well below the ink text in
brightness, so Cappy is never the brightest thing on a night screen.

**Poses**, all front view, each drawn in `docs/cappy/<pose>.svg`:

| Pose | Used on | What Cappy does |
|---|---|---|
| `idle` | design canvas only | Standing, paws at the sides, eyes open |
| `peek` | Nudge | Holds a steaming mug in both paws, head tilted a little |
| `breathe` | Breathing | Sits on a cushion, eyes closed in happy curves. The body swells with the breath value |
| `read` | Activities | Holds an open book, eyes half closed, looking down |
| `sleep` | Home | Lying low and wide, head tilted, eyes closed, paws under the chin |
| `wave` | Onboarding | One paw raised beside the head, eyes open |

## 5. Where Cappy appears

| Screen | Pose | Size | Scheme | Motion |
|---|---|---|---|---|
| Onboarding | `wave` | 168 dp, replacing the 64 dp launcher mark above "Welcome to DoomTrack" | follows the phone | none |
| Home | `sleep` | 116 dp, right of the "14m today" headline | follows the phone | none |
| Nudge | `peek` | 256 × 256 px PNG, the notification's large icon | night | none |
| Breathing | `breathe` | 230 dp, sitting in front of the lower part of the blinds panel | always night | breath |
| Activities | `read` | 160 dp, between the app bar and the list | always night | none |

On Home, Cappy is the same every day, whatever the numbers. The blinds stay the signature: on Breathing they
become the window behind Cappy, in the bedroom-at-night setting DESIGN.md already describes.

**This amends the written design system.** DESIGN.md says Onboarding shows the launcher mark: Cappy replaces
it. DESIGN.md makes the Blinds painter the place where moments of calm are drawn: on Breathing, Cappy now
shares that moment with the blinds. PRODUCT.md says no illustrations or brand assets exist. Stage 5 (§9)
updates all three.

## 6. How it's built

**The reference** is `docs/cappy/<pose>.svg`. Each is a 200 × 200 drawing standing on y = 189, generated
by `node docs/cappy/make-svgs.js` from `cappy.svg.tmpl` and `cappy-vals.js`. Those are the same template
and pose values the design canvas's Cappy component uses, so the canvas and the SVGs can't differ. The painter copies
their shapes coordinate for coordinate.

**`lib/cappy.dart`** (new, about 150 lines):
- `enum CappyPose { idle, peek, breathe, read, sleep, wave }`
- `CappyPainter(pose, {breath = 0, night = true})` extends `CustomPainter`. It scales the canvas by
  `size / 200` and draws in the SVGs' order:
  1. shadow
  2. cushion
  3. ears
  4. feet
  5. body and belly
  6. head: a rounded rectangle with radius 38
  7. tuft, snout, cheeks, nose, mouth
  8. eyes: open, half or closed
  9. mug or book
  10. paws

  SVG `rotate(a cx cy)` becomes `canvas.translate(cx, cy)`, `rotate`, `translate(-cx, -cy)` inside a
  `save` / `restore`. Curves use `Path.quadraticBezierTo`, and strokes use round caps. Each pose's
  differences (eye style, body shape, paw positions, head offset and tilt, which prop shows) come from one
  small table, matching `cappyVals` in the design canvas. `shouldRepaint` compares pose, breath and night.
- `Cappy(pose, size, {breath})` widget: `ExcludeSemantics(child: SizedBox.square(dimension: size, child:
  CustomPaint(painter: CappyPainter(pose, breath: breath, night: Theme.of(context).brightness ==
  Brightness.dark))))`.

**Breathing** passes its existing `open` value (0–1, from `breathPhase()`) as `breath`. The body and belly
scale by (1 + 0.035·b, 1 + 0.06·b) about (100, 186), and the head rises 4·b. With Remove animations on,
`open` already cuts between three states, so Cappy follows with no new timing code. It repaints inside the
screen's existing `AnimatedBuilder`.

**Nudge.** A `flutter test` in `test/tool/` paints `CappyPainter(CappyPose.peek)` into a 256 px
`PictureRecorder`, then writes the PNG to `android/app/src/main/res/drawable-nodpi/cappy_peek.png` (a plain
`dart run` script can't use `dart:ui`). Check the PNG in. Set
`largeIcon: DrawableResourceAndroidBitmap('cappy_peek')` in `showNudge` (`lib/nudge/notifications.dart`).
That works from the watcher isolate. Add `@drawable/cappy_peek` to `tools:keep` in
`android/app/src/main/res/raw/keep.xml`, next to `ic_stat_nudge`, or release resource shrinking removes it.
The small status-bar icon stays the slatted disc, which Android requires to be a one-colour silhouette.

Nothing animates except Breathing, so there is no ticker and no battery cost. There is no `pubspec.yaml`
change and no asset folder.

## 7. Accessibility

Cappy is decorative: `ExcludeSemantics`. Breathing's phase text stays the guidance, and under Remove
animations Cappy follows the blinds' three cut states. Cappy has fixed dp sizes and doesn't grow with the
font size, so it never pushes text off a screen at large font scales.

## 8. Testing

**Unit and widget tests:**
- every pose paints without error at 64, 116 and 230 dp (a `PictureRecorder` smoke test)
- `shouldRepaint` is false for equal pose, breath and night, and true when any of them changes
- with breath 1, the body is scaled (1.035, 1.06), and with breath 0 it isn't scaled. Test this through the
  pose table, not pixels
- `Cappy` paints with `night: false` under the light theme and `night: true` under the dark one
- the palette has no amber: no colour equals `0xFFFFA62B` or `0xFF9A4B00`
- the PNG generator test runs, and the file exists afterwards

**By eye and on a device** (added to `docs/device-checklist.md`):
- a temporary debug gallery of all six poses matches `docs/cappy/*.svg` side by side
- Breathing opens from a nudge with Cappy showing at once, and Cappy breathes in step with the blinds
- the nudge shows Cappy's picture in a release build, on both phone brands

## 9. Build order

| Stage | Build | Done when |
|---|---|---|
| 1. Painter | `lib/cappy.dart` plus a temporary debug gallery | Unit tests pass. The gallery matches the SVGs |
| 2. Stills | Cappy on Onboarding, Home and Activities | Each screen matches its artboard, in both themes where it applies |
| 3. Breathing | Cappy driven by `open` | The device check in §8 passes |
| 4. Nudge | The PNG generator, `largeIcon`, `keep.xml` | The nudge shows Cappy on both phones in a release build |
| 5. Docs | DESIGN.md: a Cappy section plus amended Mark and Blinds entries. Also `.impeccable/design.json` and PRODUCT.md (brand assets now exist). Remove the debug gallery | The docs describe what ships |

## 10. Risks

| Risk | Mitigation |
|---|---|
| The painter drifts from the SVGs | Coordinates are copied one for one, the gallery is checked side by side, and the smoke test runs every pose |
| Small details vanish at Home's 116 dp (glints, mouth) | Stroke widths scale with size, and 116 dp is about 1.7 px per unit on a 3× phone. Check by eye in Stage 2, and thicken strokes only for small sizes if needed |
| Cappy feels too bright on night screens | Night shadow and fur values come from the night palette. Dim the fur slightly at night if the device check says so |

## 11. Left to the builder

The exact shape of the pose table, the debug gallery's layout, and small coordinate nudges after seeing
Cappy on the real phones. Any change to the look goes into `cappy.svg.tmpl` / `cappy-vals.js` first. Then
run `make-svgs.js` and paste both into the canvas component, so the reference stays true.
