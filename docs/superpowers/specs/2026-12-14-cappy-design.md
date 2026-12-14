# Cappy: Design Spec

Date: 2026-12-14
Status: Draft, awaiting approval
Visual reference: the "Cappy, DoomTrack's capybara" design canvas (claude.ai artifact 7v1QVLUJ34RHRzokUycQfS)

## 1. Why

DoomTrack's voice is already "a gentle friend" (PRODUCT.md): "Time for a breather?", never scolding.
Cappy, a 3D capybara, gives that friend a face, so a bedtime nudge feels like someone checking in rather
than an alarm. Capybaras are known for being calm, which is what the app asks of the person.

## 2. Goals, non-goals, anti-goals

**Goals**
- Cappy has a 3D look, built like a real capybara and rendered softly. Cappy ships in the app as pictures.
- Cappy appears at five moments: nudge, Breathing, Activities, Home and Onboarding.
- On Breathing, Cappy breathes in time with the blinds (4 s in, 4 s hold, 6 s out).
- No new package, no new permission, no network.

**Non-goals**
- No live 3D in the app, no drag to turn, and no blinking. Every Cappy except Breathing's is a still.
- Cappy doesn't talk. No speech bubbles, and the app's wording doesn't change.
- No outfits, customisation, sounds or unlockables.
- No Lottie, Rive or any other animation package.

**Anti-goals** (a failure even if it works)
- Cappy looks sad, disappointed or worried, or reacts to usage numbers in any way.
- Cappy is the brightest thing on a night screen, or glows amber.
- Cappy delays or blocks the breathing flow. If a picture fails to load, every screen works without it.

## 3. Approaches

| Approach | Trade-off | Decision |
|---|---|---|
| **3D look shipped as pictures** | Rendered ahead of time from a 3D model, then bundled as image assets. No renderer in the app, no package, no permission, no device risk. Pictures can have anti-aliasing, a depth buffer and dense meshes. Costs: about 0.5 MB of assets, no live turning, and pictures must be re-exported when the model changes. | **Chosen** by the user |
| Live 3D with a built-in renderer on `Canvas.drawVertices` | Real-time 3D with no package. Costs about 250 lines of renderer to port and maintain, an Impeller check on each phone, no depth buffer (visible seams), no anti-aliasing, and a ticker's battery cost. | Picked first, then replaced by pictures |
| Thermion (Filament) with a GLB model | Best live lighting, but pre-1.0, several MB of native libraries, and build risk on the team's Flutter SDK | Not picked |
| WebView viewers (flutter_3d_controller, o3d, model_viewer_plus) | Serve the model over `http://localhost` and need the INTERNET permission, which breaks "no network calls" and "nothing leaves the phone". The WebView also starts slowly | Ruled out |
| flutter_scene (Flutter GPU) | Needs Flutter GPU from the master channel. Its docs say "Experimental: Do not use in production" | Ruled out |

## 4. The character

Cappy is built like a real capybara, lit softly like a clay model. It has a long barrel body, a high round
rump with no tail, a deep chest and a thick short neck. The head is blunt, deep and nearly rectangular, and
the snout carries on the line of the forehead. The flat dark nose has nostrils on top, and there is a split
upper lip. Small eyes and small rounded ears are set high on the head. The legs are short and sturdy, with
dark feet, and the hind feet are long. Calm, a little sleepy, never in a hurry. (This replaced a first,
chibi-style draft at the user's request: "make it more realistic".)

**Palette** (in the shape file). Fur `#94673F`, darkening along the back to `#7A5232` and lightening on the
belly to `#B48D61`. Face `#8C603C`, nose `#5C4130`, feet and ears `#4E3726`, eyes and nostrils `#120C08`,
glint `#F3E7D7`. Props: cushion `#4A3626`, mug `#B9AB99` with cocoa `#4A2E0A`, book `#5E4A3A` with
`#B9AB99` pages. Cappy is never amber (The Three Meanings Rule in DESIGN.md).

**Lighting.** A warm key light from the upper left, a dim ash fill and a soft ink rim. Two settings: night
(dimmer, so Cappy stays darker than the ink text) and day. There is no amber rim light.

**Poses:**

| Pose | Used on | What Cappy does |
|---|---|---|
| `idle` | design canvas only | Standing, head a little low |
| `peek` | Nudge | Standing beside a warm mug, head raised and turned to you |
| `breathe` | Breathing | Lying on a cushion, eyes closed. The body swells with the breath value |
| `read` | Activities | Lying down, head lowered over an open book on the ground, eyes half closed |
| `sleep` | Home | Lying down, chin low, eyes closed |
| `wave` | Onboarding | Standing, head turned to you, one front paw lifted |

## 5. Where Cappy appears

| Screen | Picture | Size (dp) | Scheme | Motion |
|---|---|---|---|---|
| Onboarding | `wave` | 216 × 144, replacing the 64 dp launcher mark above "Welcome to DoomTrack" | follows the phone: day and night pictures | none |
| Home | `sleep` | 156 × 104, right of the "14m today" headline | follows the phone: day and night pictures | none |
| Nudge | `peek` | 256 × 256 px, the notification's large icon | night | none |
| Breathing | `breathe` ×5 | 300 × 200, lying in front of the lower part of the blinds panel | always night | breath, cross-faded between five pictures |
| Activities | `read` | 216 × 144, between the app bar and the list | always night | none |

The pictures are 3:2 because Cappy is long. On Home, Cappy is the same every day, whatever the numbers.
The blinds stay the signature: on Breathing they become the window behind Cappy, in the bedroom-at-night
setting DESIGN.md already describes.

**This amends the written design system.** DESIGN.md says Onboarding shows the launcher mark: Cappy replaces
it. DESIGN.md makes the Blinds painter the place where moments of calm are drawn: on Breathing, Cappy now
shares that moment with the blinds. PRODUCT.md says no illustrations or brand assets exist. Stage 5 (§9)
updates all three.

## 6. How it's built

### The source: a shape file and a renderer, outside the app

- **The shape file** (`assets/cappy/cappy.json` today; Stage 1 moves it to `tool/cappy/cappy.json`, because
  the app no longer reads it). It holds parts (ellipsoid, superellipsoid via `round`, cylinder and box,
  each with a centre, radii, rotation, colour, mesh segments, and optional `over` / `under` colours for the
  darker back and lighter belly), groups with pivots, the palette, the lights, the camera, the breath
  deltas and the poses.
- **The renderer** (`docs/cappy/cappy-render.js` today; Stage 1 moves it to `tool/cappy/cappy-render.js`).
  It does CPU lighting into vertex colours, then WebGL with a depth buffer and anti-aliasing. `detail`
  multiplies mesh density (2 for pictures), and `aspect` / `zoom` frame the 3:2 pictures (zoom 1.35). The
  design canvas runs this same renderer, so the canvas shows exactly what gets exported.

### Exporting the pictures

`tool/cappy/export.html` loads the shape file and the renderer and draws each picture in the table below.
It renders at twice the final pixel size with detail 2, scales down with high-quality smoothing, and encodes
with the browser's encoder. `tool/cappy/serve.py` is a small local server that serves the repo and accepts
`PUT` only to the eleven output paths below, writing them in place. To re-export: run `python
tool/cappy/serve.py`, open the export page, press Export. Re-export after any change to the shape file.

| File | Pose | Lighting | Pixels |
|---|---|---|---|
| `assets/cappy/wave_night.webp`, `wave_day.webp` | wave | night, day | 648 × 432 |
| `assets/cappy/sleep_night.webp`, `sleep_day.webp` | sleep | night, day | 468 × 312 |
| `assets/cappy/read.webp` | read | night | 648 × 432 |
| `assets/cappy/breathe_0.webp` … `breathe_4.webp` | breathe, breath 0, 0.25, 0.5, 0.75, 1 | night | 900 × 600 |
| `android/app/src/main/res/drawable-nodpi/cappy_peek.png` | peek, zoom 1, square | night | 256 × 256 |

All pictures have transparent backgrounds. They're 3× the dp size, the density of most phones. The WebP
files are lossy (quality 0.9) with alpha, which Android and Flutter decode natively (minSdk 24). The
notification picture is a PNG.

### In the app

- **`pubspec.yaml`**: add `assets/cappy/`.
- **One small widget** in `lib/widgets.dart`, next to the other house widgets: `CappyPicture(name, width,
  height)`. It draws `Image.asset('assets/cappy/$name.webp')` wrapped in `ExcludeSemantics`, with
  `gaplessPlayback: true` and an `errorBuilder` that returns an empty box of the same size. For `wave` and
  `sleep` it appends `_day` or `_night` from `Theme.of(context).brightness`.
- **Breathing** passes its existing `open` value (0–1, from `breathPhase()`). Cappy shows frame
  `i = min(3, (open * 4).floor())` and fades frame `i + 1` over it at opacity `open * 4 − i`. With Remove
  animations on, `open` already cuts between 0, 0.5 and 1, which land exactly on frames 0, 2 and 4, so no
  fade shows. Precache the five frames in `didChangeDependencies`, so the first breath doesn't flicker
  when Breathing opens from a nudge.
- **Nudge**: set `largeIcon: DrawableResourceAndroidBitmap('cappy_peek')` in `showNudge`
  (`lib/nudge/notifications.dart`). That works from the watcher isolate. The drawable is named only from
  Dart, so add `@drawable/cappy_peek` to `tools:keep` in `android/app/src/main/res/raw/keep.xml`, next to
  `ic_stat_nudge`. Without it, release resource shrinking removes the picture. The small status-bar icon
  stays the slatted disc, which Android requires to be a one-colour silhouette.

Nothing animates except Breathing's cross-fade, so there is no ticker and no battery cost.

## 7. Accessibility

Cappy is decorative: `ExcludeSemantics`. Breathing's phase text stays the guidance, and under Remove
animations Cappy follows the blinds' three cut states. Text and controls are unchanged, so system font
scaling is unaffected. Cappy's pictures have fixed dp sizes and don't grow with the font size.

## 8. Testing

**Unit and widget tests:**
- the breath frame choice: `open` 0 → frame 0, no fade; 0.5 → frame 2, no fade; 1 → frame 4 (or frame 3
  fully faded to 4); 0.6 → frame 2 with frame 3 at 0.4
- every Cappy asset path the app names loads from the bundle (catches a missing export)
- `CappyPicture` picks `_day` under the light theme and `_night` under the dark one, and shows an empty box
  of the same size when a picture is missing
- no shape-file palette colour equals the theme's amber (`#FFA62B`) or the day amber (`#9A4B00`). This is a
  check in the export page, so a bad colour never reaches a picture

**On a device** (added to `docs/device-checklist.md`):
- Breathing opens from a nudge with Cappy already showing, and Cappy breathes in step with the blinds with
  no visible stepping
- the nudge shows Cappy's picture in a release build, on both phone brands
- the release APK grows by less than 1 MB

## 9. Build order

| Stage | Build | Done when |
|---|---|---|
| 1. Export | Move the shape file and renderer to `tool/cappy/`. Add `export.html` and `serve.py`. Export the eleven pictures and check them in | The files exist at the sizes in §6 and match the design canvas |
| 2. Stills | `pubspec.yaml` assets, `CappyPicture`, and Cappy on Onboarding, Home and Activities | Widget tests pass. Each screen matches its artboard, in both themes where it applies |
| 3. Breathing | The cross-fade driven by `open`, plus precaching | Unit test passes. The device check in §8 passes |
| 4. Nudge | `largeIcon` and `keep.xml` | The nudge shows Cappy on both phones in a release build |
| 5. Docs | DESIGN.md: a Cappy section plus amended Mark and Blinds entries. Also `.impeccable/design.json` and PRODUCT.md (brand assets now exist) | The docs describe what ships |

## 10. Risks

| Risk | Mitigation |
|---|---|
| Pictures drift from the shape file after an edit | The export page is the only way pictures are made, and it re-exports all eleven in one press |
| Cross-fade ghosting at the edge of the body | Neighbouring frames differ by about 1 px at 300 dp. If it shows, export nine frames in place of five |
| App size | About 0.5 MB expected. Lower the WebP quality or the breath frame count if the APK grows by more than 1 MB |
| A phone denser than 3× upscales the pictures slightly | Barely visible at these sizes. Export at 4× if it shows |

## 11. Left to the builder

The export page's layout, the `serve.py` details (it must accept only the eleven paths), the WebP quality,
and light or exposure tweaks after seeing the pictures on the real phones. Light tweaks go in the shape
file, then re-export. Re-upload the shape file to the design canvas so it stays in step.
