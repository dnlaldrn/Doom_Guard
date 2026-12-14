---
name: DoomTrack
description: Sodium Street. One sodium-amber streetlight owns the night, and only after-bedtime scrolling is lit by it.
colors:
  night-sodium: "#FFA62B"
  night-on-sodium: "#2A1600"
  night-sodium-ember: "#4A2E0A"
  night-on-sodium-ember: "#FFDDB3"
  night-ash: "#77706A"
  night-ash-tile: "#33251A"
  night-on-ash-tile: "#F3E7D7"
  night-streetlight-blue: "#8FBAFF"
  night-streetlight-pool: "#15202F"
  night-on-streetlight-pool: "#D6E4FF"
  night-ground: "#120D09"
  night-ink: "#F3E7D7"
  night-ink-dim: "#B9AB99"
  night-ink-faint: "#948676"
  night-rule: "#4A3626"
  night-surface-container-low: "#1A130D"
  night-surface-container: "#22180F"
  night-surface-container-highest: "#33251A"
  day-burnt-sodium: "#9A4B00"
  day-on-burnt-sodium: "#FFFFFF"
  day-sodium-ember: "#FFDCBD"
  day-ash: "#857D75"
  day-ash-tile: "#E3DCD4"
  day-on-ash-tile: "#1E1915"
  day-streetlight-blue: "#2F5DA8"
  day-streetlight-pool: "#DCE6F7"
  day-on-streetlight-pool: "#0E2A5C"
  day-concrete: "#F2F0ED"
  day-ink: "#1E1915"
  day-ink-dim: "#4F453C"
  day-ink-faint: "#675C52"
  day-rule: "#C9C1B8"
  day-surface-container-lowest: "#FFFFFF"
  day-surface-container-low: "#ECE9E5"
  day-surface-container-highest: "#D6D0C9"
typography:
  display-total:
    fontFamily: "Roboto"
    fontSize: "57px"
    fontWeight: 300
    lineHeight: "64px"
    letterSpacing: "-0.25px"
    fontFeature: "tnum"
  headline-medium:
    fontFamily: "Roboto"
    fontSize: "28px"
    fontWeight: 400
    lineHeight: "36px"
  headline-small:
    fontFamily: "Roboto"
    fontSize: "24px"
    fontWeight: 400
    lineHeight: "32px"
  title-large:
    fontFamily: "Roboto"
    fontSize: "22px"
    fontWeight: 400
    lineHeight: "28px"
  title-medium:
    fontFamily: "Roboto"
    fontSize: "16px"
    fontWeight: 500
    lineHeight: "24px"
    letterSpacing: "0.15px"
  title-small:
    fontFamily: "Roboto"
    fontSize: "14px"
    fontWeight: 500
    lineHeight: "20px"
    letterSpacing: "0.1px"
  body-large:
    fontFamily: "Roboto"
    fontSize: "16px"
    fontWeight: 400
    lineHeight: "24px"
    letterSpacing: "0.5px"
  body-medium:
    fontFamily: "Roboto"
    fontSize: "14px"
    fontWeight: 400
    lineHeight: "20px"
    letterSpacing: "0.25px"
  label-medium:
    fontFamily: "Roboto"
    fontSize: "12px"
    fontWeight: 500
    lineHeight: "16px"
    letterSpacing: "0.5px"
  label-small:
    fontFamily: "Roboto"
    fontSize: "11px"
    fontWeight: 500
    lineHeight: "16px"
    letterSpacing: "0.5px"
rounded:
  slat: "3px"
  meter: "2px"
  bar: "4px"
  avatar: "12px"
  alert: "16px"
  card: "20px"
  panel: "28px"
  full: "9999px"
spacing:
  xs: "4px"
  sm: "8px"
  md: "12px"
  lg: "16px"
  xl: "24px"
  section: "32px"
components:
  button-primary-night:
    backgroundColor: "{colors.night-ash-tile}"
    textColor: "{colors.night-on-ash-tile}"
    rounded: "{rounded.full}"
    height: "52px"
  button-primary-day:
    backgroundColor: "{colors.day-ink}"
    textColor: "{colors.day-concrete}"
    rounded: "{rounded.full}"
    height: "52px"
  button-tonal-night:
    backgroundColor: "{colors.night-ash-tile}"
    textColor: "{colors.night-on-ash-tile}"
    rounded: "{rounded.full}"
  card-night:
    backgroundColor: "{colors.night-surface-container}"
    rounded: "{rounded.card}"
    padding: "16px"
  card-day:
    backgroundColor: "{colors.day-surface-container-lowest}"
    rounded: "{rounded.card}"
    padding: "16px"
  alert-card-night:
    backgroundColor: "{colors.night-streetlight-pool}"
    textColor: "{colors.night-on-streetlight-pool}"
    rounded: "{rounded.alert}"
  alert-card-day:
    backgroundColor: "{colors.day-streetlight-pool}"
    textColor: "{colors.day-on-streetlight-pool}"
    rounded: "{rounded.alert}"
  app-avatar-night:
    backgroundColor: "{colors.night-surface-container-highest}"
    textColor: "{colors.night-ink-dim}"
    typography: "{typography.title-medium}"
    rounded: "{rounded.avatar}"
    size: "40px"
  meter-night:
    backgroundColor: "{colors.night-surface-container-highest}"
    textColor: "{colors.night-sodium}"
    rounded: "{rounded.meter}"
    height: "4px"
---

# Design System: DoomTrack

## Overview

**Creative North Star: "Sodium Street"**

The app is a bedroom at night with a streetlight outside. The ground is a warm near-black stepped from one sodium ramp, and a single amber light falls only on after-bedtime scrolling, on today, and on whatever is selected. Everything else stays in ash and three levels of warm ink, so the light means something wherever it lands. By day the street is pale concrete and the light becomes burnt-sodium ink.

The structure is plain Material 3 on Android: native app bars, list tiles, switches, sliders, Roboto on the M3 type scale, and rounded Material icons. The identity comes from colour discipline and one signature device, light through blind slats, rather than from custom chrome. Density is calm: one column, generous section gaps, and numbers stated plainly at large sizes.

Breathing and Activities are always shown in the night scheme, whatever the phone's theme, because they open from a nudge in a dark room. The dashboard default it refuses is a white tonal dashboard with a donut chart and a single teal accent.

**Key Characteristics:**
- One amber light, with three meanings only: after-bedtime time, today, and selection.
- One cool alert colour, streetlight blue, carried in the M3 error roles.
- Text uses three ink levels only: ink, dim ink and faint ink.
- Flat tonal layering. Cards have no elevation.
- Signature: horizontal blind slats lit by sodium bands (Home's last-night card, the breathing panel, the launcher mark).
- The night scheme leads. The day scheme is the same street by daylight.

## Colors

A warm sodium-and-ash palette on near-black (night) or warm concrete (day), with one cool blue kept for alerts. Tokens prefixed `night-` and `day-` are the dark and light `ColorScheme`s in `lib/theme.dart`. The M3 role each one fills is given in brackets.

### Primary
- **Sodium Amber** (night-sodium [primary]): the streetlight. It colours the after-bedtime figure in the Home headline, the lit bands of the blinds, today's top-app meters, the after-bedtime segment of today's bar in the 7-day chart, and the default selection colour of switches and sliders. It is also the notification accent of the bedtime nudge (`notifications.dart`) and the fill of the launcher mark.
- **Ember** (night-sodium-ember [primaryContainer]): unlit amber. The breathing blinds blend from Ember towards Sodium Amber as they open, peaking at 85% so the brightest moment stays soft in the dark.
- **Burnt Sodium** (day-burnt-sodium [primary]): the day scheme's amber, with the same three meanings. It is dark enough to read as ink on concrete.
- **Past Nights** (Sodium Amber blended 25% towards the ground, computed in code): the after-bedtime segments of earlier days in the 7-day chart. Earlier days step down so that today burns brightest.

### Secondary
- **Warm Ash** (night-ash / day-ash [secondary]): daytime use. It fills the "rest of the day" segment of each chart bar and its legend swatch. Night-ash is also the background colour of the foreground-service ("watcher") notification icon.
- **Ash Tile** (night-ash-tile / day-ash-tile [secondaryContainer]): the dark tonal fill of the night primary button and of tonal buttons.

### Tertiary
- **Streetlight Blue** (night-streetlight-blue / day-streetlight-blue [error]): the only alert colour. It is used for the alert card's 1dp border, its icon and its action text. **Streetlight Pool** [errorContainer] fills the card and **on-streetlight-pool** [onErrorContainer] is its text. It is reserved for permission and loading problems.

### Neutral
- **Night Ground** (night-ground [surface]): the scaffold and app bar at night, the launcher icon background, and the dark launch window.
- **Concrete** (day-concrete [surface]): the scaffold, app bar and launch window by day.
- **Ink / Dim Ink / Faint Ink** ([onSurface] / [onSurfaceVariant] / [outline]): the three text levels. Ink is for content and titles. Dim ink is for secondary text, units, times, list icons and the granted check. Faint ink is for chart axis labels, blinds tick times and chart day initials other than today.
- **Rule** ([outlineVariant]): dividers and chart gridlines.
- **Surface steps**: night-surface-container is the night card. day-surface-container-lowest (white) is the day card, which lifts off the concrete. surface-container-low is the breathing panel. surface-container-highest is the unlit slat, the avatar tile and the meter track.

### Named Rules
**The Three Meanings Rule.** Amber marks after-bedtime time, today, and selection. Nothing else is lit. Primary buttons, headings, icons and alerts are never amber.

**The One Alert Rule.** There is one alert colour, streetlight blue, delivered through the error roles. A warning is never amber or red.

**The Today Burns Brightest Rule.** When a series mixes today with earlier days, today gets full amber (and bold ink for its label), and earlier days step down towards the ground.

## Typography

**Display Font:** Roboto (the platform default)
**Body Font:** Roboto
**Label/Mono Font:** Roboto, with tabular figures (`tabular` in `theme.dart`) wherever a number is shown

**Character:** Neutral platform type used at Material 3 sizes, made personal by one light-weight display figure and tabular numerals throughout. Sizes are sp and scale with the system font size. A 130% capture was checked.

### Hierarchy
- **Display** (display-total: 300 weight, 57sp, tabular): today's total on Home, followed in the same sentence by " today" in headline-small dim ink. Used only for this figure.
- **Headline** (headline-medium, 28sp): the onboarding welcome and the breathing phase label. Headline-small (24sp) is the dim unit word after the total.
- **Title** (title-large, 22sp): the amber after-bedtime figure, followed by title-medium dim text. Title-medium (16sp, 500) is used for Home section headings, the card title, list titles in Activities, Settings time values (tabular) and the avatar initial. Title-small (14sp, 500, dim ink) is the Settings section label.
- **Body** (body-large / body-medium): list content, app names and durations, explanations and empty states. Secondary lines use dim ink.
- **Label** (label-medium / label-small): blinds ticks, chart legend and day initials (label-medium), and chart axis values (label-small), in faint or dim ink. Labels are sentence case and never uppercase eyebrows.

### Named Rules
**The Tabular Figures Rule.** Every duration, clock time, countdown and axis value uses tabular figures, so numbers don't jitter as they change.

**The Sentence Headline Rule.** A number is introduced by the sentence it belongs to ("14m today", "14m after bedtime last night"), never by an uppercase label above it.

## Layout

There is a single scrolling column on a phone. Home uses 16dp side padding (8 top, 32 bottom). Onboarding uses 20dp side padding and a 32dp top. Settings and Activities run their list tiles edge to edge, with 24dp horizontal tile padding in Activities. The spacing steps are 4, 8, 12, 16, 24 and 32. Home section headings sit 32dp below the previous block and 12dp above their content. Settings section labels sit 24dp above and 8dp below. Cards have 16dp internal padding and a 6dp vertical margin. App rows have 8dp vertical padding, a 12dp gap between avatar and text, and a 6dp gap between the name and the meter. Primary buttons are full width and 52dp tall. Every control keeps a 48dp touch target.

## Elevation & Depth

The system is flat. Cards are elevation 0, the app bar has no scrolled-under tint (scrolledUnderElevation 0), and depth comes only from tonal steps of the sodium ramp: ground, then card, then the highest container for slats, tiles and tracks. By day the order reverses, with white cards on darker concrete.

### Named Rules
**The Tonal Lift Rule.** Separate surfaces by tone, never by shadow.

## Shapes

Shapes are soft and rounded at every scale, and they get larger as the element gets larger. Blind slats are capsules (radius up to 3dp). Meters have 2dp ends, chart bars have 4dp top corners, the avatar tile is 12dp, alert cards are 16dp, content cards are 20dp, and the breathing panel is 28dp. Buttons use the M3 stadium shape. The launcher mark is a circle cut into five horizontal slats. In-app icons are Material Rounded.

## Components

### Buttons
- **Shape:** M3 stadium (full radius).
- **Primary (`inkButton`):** a filled button that is deliberately not amber. At night it is an Ash Tile fill with ink text, because a near-white slab would be the brightest thing on a night screen. By day it is an ink fill with concrete text. It is full width and 52dp tall (Continue, Done).
- **Tonal:** M3 `FilledButton.tonal` (Ash Tile) for per-row actions such as Grant.
- **Text:** low-emphasis actions are recoloured to their context. Skip on Breathing is dim ink. Alert actions are streetlight blue.

### Cards / Containers
- **Corner Style:** 20dp.
- **Background:** night-surface-container at night and white by day, with no border and no shadow.
- **Internal Padding:** 16dp. Inside a card, rows are separated by a 1dp Rule divider indented 56dp.
- **Alert card:** a 16dp radius, Streetlight Pool fill, 1dp streetlight-blue border, a rounded icon in blue, on-pool text, and an optional blue text action.

### Lists and controls
- **List tiles:** native M3 list tiles with dim-ink rounded leading icons. Settings time values are trailing title-medium tabular text.
- **Switches and slider:** native M3. Their selection takes amber from the primary role.
- **App Avatar:** a 40dp tile with 12dp radius, the highest surface step, and the app's first letter in title-medium dim ink. Brand logos are never shipped.
- **Meter:** a 4dp `LinearProgressIndicator` with a 2dp radius, an amber value and a highest-surface track. It shows each app's share of today relative to the top app.

### Navigation
A standard M3 app bar on the surface colour with an ink title. Actions are rounded icon buttons with tooltips (the settings action is `tune_rounded`). Navigation is push by route, with no bottom bar.

### Blinds (signature)
Streetlight seen through blind slats. Horizontal capsule slats (5 by default) are painted in the highest surface step. Each band, given as start and end fractions of the width, is lit in amber across every slat, with a minimum width of 2dp so short sessions stay visible. `open` sets how much of each slat's pitch is visible (clamped to 5–100%).
- **Home, last-night card:** five slats, 72dp tall, each after-bedtime session drawn at its true time and length on the bedtime window. Three faint-ink tick times sit below, and the longest session is named underneath in dim ink.
- **Breathing:** nine slats in a 240×300dp panel (28dp radius, surface-container-low), always in the night scheme. The slats open over the 4s in-breath, stay open through the 4s hold and close over the 6s out-breath. Openness runs from 12% to 80%, and the colour blends from Ember towards amber. The 60s exercise timer keeps running when Remove animations is on. In that mode the slats cut between three states (half open, open, closed) and the phase text carries the guidance. Cappy sits on a cushion in front of the panel's lower part and breathes with it (see Cappy).
- **Mark:** the slatted disc is the launcher icon (see Android surfaces). Onboarding shows Cappy waving in its place (see Cappy).

### Cappy
DoomTrack's capybara, drawn in code by `CappyPainter` (`lib/cappy.dart`) from the reference drawings in `docs/cappy/*.svg`. Front view only, flat 2D: a round body with a lighter belly, a big soft snout with a wide flat nose, small eyes set high, little ears and rosy cheeks.
- **Palette:** fur `#A0734C`, belly `#B88E66`, snout and paws `#8F6443`, ears and feet `#7B5638`, cheeks `#C48A72`. Never amber.
- **Where:** Onboarding `wave` (168dp, in place of the mark), Home `sleep` (116dp, beside today's total), Breathing `breathe` (230dp, on a cushion in front of the panel), Activities `read` (160dp, above the list), and the nudge's large icon `peek`.
- **Motion:** only on Breathing, where the body swells with the blinds' `open` value. Under Remove animations Cappy follows the blinds' three cut states.
- **Scheme:** Cappy follows the screen's theme; the ground shadow is darker at night.
- **Rules:** decorative (`ExcludeSemantics`), and the same whatever the numbers: Cappy never reacts to usage.

### Android surfaces
- **Launcher:** an adaptive vector icon made of a slatted amber disc on night-ground. The same foreground is used as the monochrome layer.
- **Notifications:** the small icon is the slatted disc as a white silhouette. The bedtime nudge uses the amber accent, its own group key and expandable big text. The persistent watcher notification uses the ash accent. The nudge's large icon is Cappy holding a mug (`cappy_peek`), painted from `CappyPainter` by `test/tool/cappy_peek_png_test.dart`.
- **Launch window:** a plain fill of concrete by day and night-ground at night, with no splash mark.

## Do's and Don'ts

### Do:
- **Do** use amber only for after-bedtime time, today, and selection (The Three Meanings Rule).
- **Do** use `inkButton` for every primary action: Ash Tile at night, ink by day.
- **Do** route every warning through the error roles as a streetlight-blue alert card.
- **Do** limit text to the three ink levels: onSurface, onSurfaceVariant and outline.
- **Do** set every number in tabular figures, and keep today's total as the only display-size figure.
- **Do** use Rounded Material icons.
- **Do** keep anything opened from a nudge in the night scheme.
- **Do** make the Blinds painter the place where time-of-night data and moments of calm are drawn.
- **Do** keep Cappy front-facing, out of amber, decorative, and unchanged by the numbers.
- **Do** give any animated guidance a text equivalent and a cut-state version for Remove animations.

### Don't:
- **Don't** fill a primary button with amber, and don't use a near-white filled button at night.
- **Don't** use amber or red for alerts.
- **Don't** add shadows or elevation to cards. Separate surfaces by tonal steps instead.
- **Don't** introduce a fourth ink level, or tint body text amber.
- **Don't** put an uppercase eyebrow label above a number. The number sits in its sentence.
- **Don't** ship brand logos for tracked apps. Use the initial avatar.
