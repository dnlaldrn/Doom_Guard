import 'dart:math';

import 'package:flutter/material.dart';

/// Streetlight through blind slats: each band (start, end as 0–1 fractions of the width) is lit
/// across every slat. [open] is the share of each slat's pitch that lets light through.
class Blinds extends StatelessWidget {
  final List<(double, double)> bands;
  final int slats;
  final double open;
  final double height;
  final Color? lit;
  const Blinds({super.key, required this.bands, this.slats = 5, this.open = 0.6, this.height = 72, this.lit});

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _BlindsPainter(bands, slats, open, lit ?? s.primary, s.surfaceContainerHighest)),
    );
  }
}

class _BlindsPainter extends CustomPainter {
  final List<(double, double)> bands;
  final int slats;
  final double open;
  final Color lit, dark;
  _BlindsPainter(this.bands, this.slats, this.open, this.lit, this.dark);

  @override
  void paint(Canvas canvas, Size size) {
    final pitch = size.height / slats;
    final h = pitch * open.clamp(0.05, 1.0);
    final litPaint = Paint()..color = lit;
    final darkPaint = Paint()..color = dark;
    for (var i = 0; i < slats; i++) {
      final row = RRect.fromRectAndRadius(
        Rect.fromLTWH(0, i * pitch + (pitch - h) / 2, size.width, h),
        Radius.circular(min(h / 2, 3)),
      );
      canvas
        ..save()
        ..clipRRect(row)
        ..drawRRect(row, darkPaint);
      for (final (a, b) in bands) {
        // 2px floor keeps a sub-minute session visible on a 7-hour scale.
        canvas.drawRect(Rect.fromLTWH(a * size.width, row.top, max((b - a) * size.width, 2.0), h), litPaint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_BlindsPainter o) =>
      o.open != open || o.bands != bands || o.lit != lit || o.dark != dark || o.slats != slats;
}

/// Initial of a tracked app; brand logos are not ours to ship.
class AppAvatar extends StatelessWidget {
  final String name;
  const AppAvatar(this.name, {super.key});

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: s.surfaceContainerHighest, borderRadius: BorderRadius.circular(12)),
        child: Text(
          name.characters.first,
          style: Theme.of(context).textTheme.titleMedium!.copyWith(color: s.onSurfaceVariant),
        ),
      ),
    );
  }
}
