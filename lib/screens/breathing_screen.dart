import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../cappy.dart';
import '../theme.dart';
import '../widgets.dart';

const kBreathingTotal = Duration(seconds: 60);

/// Label and circle scale (0.5–1.0) at [sec] into the exercise: 4s in, 4s hold, 6s out.
(String, double) breathPhase(double sec) {
  final t = sec % 14;
  if (t < 4) return ('Breathe in', 0.5 + 0.5 * t / 4);
  if (t < 8) return ('Hold', 1.0);
  return ('Breathe out', 1.0 - 0.5 * (t - 8) / 6);
}

class BreathingScreen extends StatefulWidget {
  const BreathingScreen({super.key});
  @override
  State<BreathingScreen> createState() => _BreathingScreenState();
}

class _BreathingScreenState extends State<BreathingScreen> with SingleTickerProviderStateMixin {
  // A timer, not decoration: preserve keeps Remove animations from shrinking the 60 s exercise to 3 s.
  late final _c = AnimationController(vsync: this, duration: kBreathingTotal, animationBehavior: AnimationBehavior.preserve)
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) _finish();
    })
    ..forward();

  void _finish() => Navigator.of(context).pushReplacementNamed('/activities');

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme, t = Theme.of(context).textTheme;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light, // always the night scheme, whatever the phone's theme
      child: Scaffold(
        body: SafeArea(
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final sec = _c.value * kBreathingTotal.inSeconds;
              final (label, scale) = breathPhase(sec);
              // Blinds open on the in-breath and close on the out-breath. With Remove animations on,
              // they cut between three phase states instead; the phase text carries the guidance.
              final open = MediaQuery.disableAnimationsOf(context)
                  ? switch (label) {
                      'Breathe in' => 0.5,
                      'Hold' => 1.0,
                      _ => 0.0,
                    }
                  : (scale - 0.5) * 2;
              final left = kBreathingTotal.inSeconds - sec.floor();
              return SizedBox(
                width: double.infinity,
                child: Column(
                  children: [
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // On a short phone with large text the art scales down, so Skip stays on screen.
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: ExcludeSemantics(
                                  child: SizedBox(
                                    width: 300,
                                    height: 404,
                                    child: Stack(
                                      children: [
                                        Positioned(
                                          left: 30,
                                          top: 0,
                                          child: Container(
                                            width: 240,
                                            height: 300,
                                            clipBehavior: Clip.antiAlias,
                                            decoration: BoxDecoration(
                                              color: s.surfaceContainerLow,
                                              borderRadius: BorderRadius.circular(28),
                                            ),
                                            child: Blinds(
                                              bands: const [(0, 1)],
                                              slats: 9,
                                              height: 300,
                                              // Capped below fully open and full amber: slats stay readable and the peak stays soft in the dark.
                                              open: 0.12 + 0.68 * open,
                                              lit: Color.lerp(s.primaryContainer, s.primary, 0.85 * open),
                                            ),
                                          ),
                                        ),
                                        // Cappy sits on a cushion in front of the window and breathes with the blinds.
                                        Positioned(
                                          left: 35,
                                          top: 174,
                                          child: Cappy(CappyPose.breathe, size: 230, breath: open),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(label, style: t.headlineMedium, semanticsLabel: label),
                            const SizedBox(height: 8),
                            Text(
                              '$left s',
                              style: t.bodyLarge!.copyWith(color: s.onSurfaceVariant, fontFeatures: tabular),
                            ),
                          ],
                        ),
                      ),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(foregroundColor: s.onSurfaceVariant),
                      onPressed: _finish,
                      child: const Text('Skip'),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
