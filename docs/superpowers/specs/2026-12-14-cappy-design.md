# Cappy: Design Spec

Date: 2026-12-14
Status: Draft, awaiting approval
Visual reference: the "Cappy, DoomTrack's capybara" design canvas (claude.ai artifact 7v1QVLUJ34RHRzokUycQfS)

## 1. Why

DoomTrack's voice is already "a gentle friend" (PRODUCT.md): "Time for a breather?", never scolding.
Cappy, a cute 3D capybara, gives that friend a face, so a bedtime nudge feels like someone checking in
rather than an alarm. Capybaras are known for being calm, which is what the app asks of the person.

## 2. Goals, non-goals, anti-goals

**Goals**
- Cappy is real, live 3D in the app: it turns, breathes and blinks on the phone.
- Cappy appears at five moments: nudge, Breathing, Activities, Home and Onboarding.
- On Breathing, Cappy breathes in time with the blinds (4 s in, 4 s hold, 6 s out).
- No new package, no new permission, no network.

**Non-goals**
- Cappy doesn't talk. No speech bubbles, and the app's wording doesn't change.
- No outfits, customisation, sounds or unlockables.
- No live 3D inside the notification. Android shows it as a bitmap.
- No Lottie, Rive or any other animation package.

**Anti-goals** (a failure even if it works)
- Cappy looks sad, disappointed or worried, or reacts to usage numbers in any way.
- Cappy is the brightest thing on a night screen, or glows amber.
- Cappy delays or blocks the breathing flow. If Cappy can't load, every screen works without it.

## 3. Approaches

| Approach | Trade-off | Decision |
|---|---|---|
| **A. Built-in renderer on `Canvas.drawVertices`** | No package, no permission, tiny. Breath syncs exactly with the existing timer. Costs about 250 lines of renderer we own, and simpler lighting (no PBR or cast shadows). | **Chosen** by the user |
| B. Thermion (Filament) with a GLB model | Best lighting and real shadows, no internet permission. Costs: pre-1.0, several MB of native libraries, build risk on the team's Flutter SDK, and breath driven across a plugin boundary. | Not picked |
| WebView viewers (flutter_3d_controller, o3d, model_viewer_plus) | Easiest GLB playback, but they serve the model over `http://localhost` and need the INTERNET permission. That breaks "no network calls" and "nothing leaves the phone", and the WebView starts slowly when Breathing opens from a nudge. | Ruled out |
| flutter_scene (Flutter GPU) | Needs Flutter GPU from the master channel. Its docs say "Experimental: Do not use in production". | Ruled out |

## 4. The character

Cappy is built like a real capybara, lit softly like a clay model. It has a long barrel body, a high round
rump with no tail, a deep chest and a thick short neck. The head is blunt, deep and nearly rectangular, and
the snout carries on the line of the forehead. The flat dark nose has nostrils on top. Small eyes and small
rounded ears are set high on the head. The legs are short and sturdy, with dark feet, and the hind feet are
long. Calm, a little sleepy, never in a hurry. (This replaced a first, chibi-style draft at the user's
request: "make it more realistic".)

**Palette** (in `assets/cappy/cappy.json`). Fur `#94673F`, darkening along the back to `#7A5232` and
lightening on the belly to `#B48D61`. Face `#8C603C`, nose `#5C4130`, feet and ears `#4E3726`, eyes and
nostrils `#120C08`, glint `#F3E7D7`. Props: cushion `#4A3626`, mug `#B9AB99` with cocoa `#4A2E0A`, book
`#5E4A3A` with `#B9AB99` pages. Cappy is never amber (The Three Meanings Rule in DESIGN.md).

**Lighting.** A warm key light from the upper left, a dim ash fill and a soft ink rim, all fixed to the
camera. Two settings: night (dimmer, so Cappy stays darker than the ink text) and day. There is no amber
rim light.

**Poses** (keyframes in the same file):

| Pose | Used on | What Cappy does |
|---|---|---|
| `idle` | design canvas only | Standing, head a little low, blinking |
| `peek` | Nudge (still) | Standing beside a warm mug, head raised and turned to you |
| `breathe` | Breathing | Lying on a cushion, eyes closed. The body swells with the breath value |
| `read` | Activities | Lying down, head lowered over an open book on the ground, eyes half closed |
| `sleep` | Home | Lying down, chin low, eyes closed |
| `wave` | Onboarding | Standing, head turned to you, one front paw lifted and swaying |

Lying poses tuck the legs into the body (leg groups scaled to 0.3 on y) and lower the root.

## 5. Where Cappy appears

| Screen | Pose | Size | Scheme | Motion | Drag to turn |
|---|---|---|---|---|---|
| Onboarding | wave | 184 dp, replacing the 64 dp launcher mark above "Welcome to DoomTrack" | follows the phone | wave and blink | yes |
| Home | sleep | 132 dp, right of the "14m today" headline | follows the phone | none at rest (see §6) | yes |
| Nudge | peek | still PNG, the notification's large icon | night | none | n/a |
| Breathing | breathe | 260 dp, sitting in front of the lower part of the blinds panel | always night | breath from the screen's own timer | no |
| Activities | read | 184 dp, between the app bar and the list | always night | blink | yes |

On Home, Cappy is the same every day, whatever the numbers. The blinds stay the signature: on Breathing they
become the window behind Cappy, in the bedroom-at-night setting DESIGN.md already describes. (The Home
artboard on the design canvas breathes so the pose can be seen. In the app, Home draws once.)

**This amends the written design system.** DESIGN.md says Onboarding shows the launcher mark: Cappy replaces
it. DESIGN.md makes the Blinds painter the place where moments of calm are drawn: on Breathing, Cappy now
shares that moment with the blinds. PRODUCT.md says no illustrations or brand assets exist. Stage 5 (§9)
updates all three.

## 6. How it's built

**The data contract is `assets/cappy/cappy.json`.** It holds parts (ellipsoid, superellipsoid via `round`,
cylinder and box, each with a centre, radii, rotation, colour, mesh segments, and an optional `bias`),
groups with pivots (props marked `prop` / `ground`), the palette, the lights, the camera, the breath
deltas and the poses. A part may name `over` and `under` colours. Each vertex blends towards them by its
model-space normal (`over` for normal y from 0.35 to 0.95, `under` for 0 to −0.75), which gives the darker
back and lighter belly. The design canvas and the app both draw from this file. A change to Cappy is a
change to this file.

**The algorithm** is `docs/cappy/cappy-render.js`, the reference the design canvas runs. The Dart port is a
straight translation:
1. On load, build each part's mesh in model space, with per-vertex base colours from `over` and `under`.
   Drop a triangle when all three of its corners are inside another part of the same group (chest in
   torso, snout in head). Seams keep both skins and never open a gap. Eyes and glints are excluded because
   they squash per frame.
2. Each frame: blend the current pose towards the target pose (exponential, k = 9/s). Apply breath, blink
   (eyes scale on y) and swing. Transform by group, then root, then camera yaw and pitch. Light every
   vertex on the CPU (ambient, key, fill, rim, height-based occlusion, exposure).
3. Cull triangles whose oriented face normal points away from the camera. Sort the rest back to front by
   average depth minus the part's `bias`.
4. Draw a soft contact shadow (a fan from translucent black to clear), then the triangles, with
   `canvas.drawVertices(Vertices.raw(VertexMode.triangles, positions, colors: colors), BlendMode.dst, Paint())`.
   There is no depth buffer and no GPU lighting.

**Files** (suggested): `lib/cappy/cappy_model.dart` (parse the JSON, build and cull meshes, pure Dart),
`lib/cappy/cappy_frame.dart` (one frame in, positions and colours out, pure Dart),
`lib/cappy/cappy_view.dart` (a `CustomPainter` plus a widget with `pose`, `size`, `night`, `breath`,
`turnable`). Add `assets/cappy/cappy.json` to `pubspec.yaml`.

**Motion and battery**
- Breathing passes its existing `open` value (0–1, from `breathPhase()`) as `breath`. With Remove
  animations on, `open` already cuts between three states, so Cappy follows with no new timing code.
- Onboarding and Activities run a `Ticker` for blink and wave. The ticker is paused by `TickerMode` when the
  route is covered.
- Home draws once and repaints only while being dragged and springing back. There is no idle ticker on the
  screen people linger on.
- With Remove animations on (`MediaQuery.disableAnimationsOf`), Cappy holds the pose: no blink, swing or
  pose blend.
- Drag to turn: horizontal drag changes yaw and vertical drag changes pitch (clamped from −20° to 25°).
  On release, both spring back.

**Notification still.** Render the `peek` pose once, at 256 × 256 px on a transparent background with night
lighting. Do it in a `flutter test` that draws with the real painter through `PictureRecorder` → `toImage` →
PNG and writes the file. A plain `dart run` script can't use `dart:ui`. Check the PNG in as
`android/app/src/main/res/drawable-nodpi/cappy_peek.png`, and set
`largeIcon: DrawableResourceAndroidBitmap('cappy_peek')` in `showNudge` (`lib/nudge/notifications.dart`).
That works from the watcher isolate, because nothing is drawn at runtime. The drawable is named only from
Dart, so add `@drawable/cappy_peek` to `tools:keep` in `android/app/src/main/res/raw/keep.xml`, next to
`ic_stat_nudge`. Without it, release resource shrinking removes the picture. The small status-bar icon stays
the slatted disc, which Android requires to be a one-colour silhouette.

**Failure.** If the JSON fails to load or parse, the Cappy widget renders nothing (`SizedBox` of the same
size) and logs once. Screens never wait on Cappy.

## 7. Accessibility

Cappy is decorative: wrap it in `ExcludeSemantics`. Breathing's phase text stays the guidance. Cappy has a
static pose under Remove animations. Text and controls are unchanged, so system font scaling is unaffected.

## 8. Testing

**Unit tests** (pure Dart):
- every part names a known group and palette entry, and every pose names known groups and props
- the whole model, props included, stays under 4,000 triangles, and buried-triangle culling removes
  triangles from the overlapping body parts
- a frame's triangles come out sorted far to near, and back-facing triangles are dropped
- `breath` of 0 and 1 change the body's size by the breath deltas, and Remove-animations mode yields
  identical frames at different times
- no palette colour equals the theme's amber (`0xFFFFA62B`) or the day amber (`0xFF9A4B00`)

**On a device** (added to `docs/device-checklist.md`):
- Stage 0 render check (§9) passes on both phone brands
- Breathing opens from a nudge without a visible delay, and Cappy breathes in step with the blinds
- Home with Cappy shows no continuous repaint (the Flutter performance overlay is idle)

## 9. Build order

| Stage | Build | Done when |
|---|---|---|
| **0. Render check** | A temporary debug screen that draws about 3,000 vertex-coloured triangles with `drawVertices` | On both phones under Impeller: vertex colours show (`BlendMode.dst`), alpha in the shadow blends, there are no hairline cracks between triangles, and it holds 60 fps. If `BlendMode.dst` fails, try `BlendMode.modulate` with a white paint before going on |
| 1. Port | `cappy_model.dart` and `cappy_frame.dart` plus the unit tests in §8 | Tests pass. A debug screen shows all six poses and they match the design canvas |
| 2. Breathing | Cappy on Breathing, driven by `open` | Device checks in §8 pass |
| 3. Other screens | Onboarding, Activities, Home | Each matches its artboard. Home doesn't repaint at rest |
| 4. Nudge still | Generate `cappy_peek.png`, wire `largeIcon`, extend `keep.xml` | The nudge shows Cappy on both phones in a release build |
| 5. Docs | DESIGN.md: a Cappy section plus amended Mark and Blinds entries. Also `.impeccable/design.json` and PRODUCT.md (brand assets now exist) | The docs describe what ships |

## 10. Risks

| Risk | Mitigation |
|---|---|
| `drawVertices` behaves differently under Impeller (blend mode, alpha, cracks) | Stage 0 runs first. Flat-colour fallback per triangle if vertex colours fail |
| CPU cost of transforming and sorting about 3,000 triangles per frame on a low-end phone | Reuse typed lists across frames. Only Breathing animates continuously, for 60 s. Lower the mesh segments in the JSON if needed |
| Sort artefacts where parts of different groups meet (head and body) | Part `bias` in the JSON. Keep parts nested or touching |
| Jagged silhouettes (no anti-aliasing on `drawVertices`) | Phones render at 2.5–3× density. Accept, or draw the canvas at 2× and downscale if it looks rough |

## 11. Left to the builder

The exact Dart file split, typed-list reuse, the PNG generation script, and light or exposure tweaks after
seeing Cappy on the real phones. Light tweaks go in `cappy.json` so the design canvas stays in step: after
changing the JSON, re-upload it to the canvas.
