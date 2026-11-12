---
version: 1
slug: "lib-main-dart"
primary_target: "lib/main.dart"
related_targets: ["lib/screens/home_screen.dart","lib/screens/onboarding_screen.dart","lib/screens/settings_screen.dart","lib/screens/breathing_screen.dart","lib/screens/activities_screen.dart"]
---

# DoomTrack app (all screens)

Scope: the whole Flutter Android app: onboarding, home/reports, settings, breathing, activities, debug. Visitor mode: **Operate**.

Audience and job: someone in bed at night, eyes dark-adapted, who either just tapped a bedtime nudge (breathing → activities) or opened the app on purpose to see how much they scrolled (home) and adjust the rules (settings). Constraints: Material 3 structure and native controls; Roboto; sp type; 48dp targets; light and dark both composed; no medical claims; gentle-friend voice.

Memorable moment: last night drawn as streetlight through blinds, and the breathing pause as the blinds slowly opening and closing.

## Direction contract

THESIS: One sodium-amber light owns the night, and only after-bedtime scrolling is lit by it. Refuses the category default of a white tonal dashboard with a donut chart and one teal accent.

OWN-WORLD: Warm near-black ground from one stepped sodium ramp (raised from the exposure record); amber only marks after-bedtime time, today, and the selected item (raised from the transit diagram: selection burns brightest); daytime use in warm ash; three ink levels only (raised from the centre rail); one cool streetlight-blue alert reserved for permission problems, never amber (raised from the boarding pass). Light scheme: the same street by day, pale concrete with burnt-sodium ink. Rounded Material icons throughout.

STORY: The person sees today's total, how much of it fell after bedtime, which nights ran late, and gets a calm pause instead of a scolding.

FIRST VIEWPORT: Home. Top app bar "DoomTrack" + settings icon. Alerts as blue-outlined cards. "TODAY" label, total in 57sp light tabular figures, "38m of it after bedtime" in amber. Then the Last-night card: bedtime window as five horizontal slats, each late session lit amber across all slats at its exact time and length on a fixed scale (raised from labanotation), ticks below, longest session named beside it (raised from monochrome marketing: number beside its proof). Then top apps with meters, then the 7-day chart with each bar split daytime ash / after-bedtime amber.

FORM: Sodium Street, candidate 4 of 7 on the ordered list (glow stars, blue-hour sky, risograph zine, sodium streetlight, lava lamp, door hanger, last-train board). seed:07571e96f82d9553. Signature move: blind-slat light bands (Home's last-night strip; Breathing's slats opening on in-breath and closing on out-breath).

FINISH: unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance

## Unresolved

- Launcher icon: replace the Flutter default with a vector adaptive icon in the world (no rasters).
