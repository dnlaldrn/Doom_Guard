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

Cappy is soft and rounded like a clay toy: a loaf-shaped body, a large head with a boxy capybara snout,
a dark nose pad, small eyes set high with a glint, tiny ears, and four stubby legs. Calm, a little sleepy,
never in a hurry.

**Palette** (in `assets/cappy/cappy.json`). Fur `#97714F`, paws and ears `#6B4E38`, snout `#8A6749`,
nose `#2A1E14`, eyes `#1A130D`, glint `#F3E7D7`, cushion `#4A3626`, mug `#B9AB99` with cocoa `#4A2E0A`,
book `#7A6450` with a `#B9AB99` band. Cappy is never amber (The Three Meanings Rule in DESIGN.md).

**Lighting.** A warm key light from the upper left, a dim ash fill and a soft ink rim, all fixed to the
camera. Two settings: night (dimmer, so Cappy stays darker than the ink text) and day. There is no amber
rim light.

**Poses** (keyframes in the same file):

| Pose | Used on | What Cappy does |
|---|---|---|
| `idle` | design canvas only | Awake, resting, blinking |
| `peek` | Nudge (still) | Looks up from a warm mug, head tilted |
| `breathe` | Breathing | Eyes closed on a cushion. The body swells with the breath value |
| `read` | Activities | Holds a small book at the chest, eyes half closed |
| `sleep` | Home | Lying low, head down, eyes closed |
| `wave` | Onboarding | Raises a front paw and waves |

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
deltas and the poses. The design canvas and the app both draw from this file. A change to Cappy is a
change to this file.

**The algorithm** is `docs/cappy/cappy-render.js`, the reference the design canvas runs. The Dart port is a
straight translation:
1. On load, build each part's mesh in model space. Drop triangles buried inside another part of the same
   group (snout in head, nose in snout), using a 0.8 inside test so seams overlap. Eyes and glints are
   excluded because they squash per frame.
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
- the model stays under 3,000 triangles, and buried-triangle culling removes some triangles from the snout
  and head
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
| **0. Render check** | A temporary debug screen that draws about 2,500 vertex-coloured triangles with `drawVertices` | On both phones under Impeller: vertex colours show (`BlendMode.dst`), alpha in the shadow blends, there are no hairline cracks between triangles, and it holds 60 fps. If `BlendMode.dst` fails, try `BlendMode.modulate` with a white paint before going on |
| 1. Port | `cappy_model.dart` and `cappy_frame.dart` plus the unit tests in §8 | Tests pass. A debug screen shows all six poses and they match the design canvas |
| 2. Breathing | Cappy on Breathing, driven by `open` | Device checks in §8 pass |
| 3. Other screens | Onboarding, Activities, Home | Each matches its artboard. Home doesn't repaint at rest |
| 4. Nudge still | Generate `cappy_peek.png`, wire `largeIcon`, extend `keep.xml` | The nudge shows Cappy on both phones in a release build |
| 5. Docs | DESIGN.md: a Cappy section plus amended Mark and Blinds entries. Also `.impeccable/design.json` and PRODUCT.md (brand assets now exist) | The docs describe what ships |

## 10. Risks

| Risk | Mitigation |
|---|---|
| `drawVertices` behaves differently under Impeller (blend mode, alpha, cracks) | Stage 0 runs first. Flat-colour fallback per triangle if vertex colours fail |
| CPU cost of transforming and sorting about 2,500 triangles per frame on a low-end phone | Reuse typed lists across frames. Only Breathing animates continuously, for 60 s. Lower the mesh segments in the JSON if needed |
| Sort artefacts where parts of different groups meet (head and body) | Part `bias` in the JSON. Keep parts nested or touching |
| Jagged silhouettes (no anti-aliasing on `drawVertices`) | Phones render at 2.5–3× density. Accept, or draw the canvas at 2× and downscale if it looks rough |

## 11. Left to the builder

The exact Dart file split, typed-list reuse, the PNG generation script, and light or exposure tweaks after
seeing Cappy on the real phones. Light tweaks go in `cappy.json` so the design canvas stays in step: after
changing the JSON, re-upload it to the canvas.
