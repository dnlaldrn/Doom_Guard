import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Cappy, DoomTrack's capybara: front view, flat 2D. Every shape and number here is copied from
/// docs/cappy/cappy.svg.tmpl (a 200 x 200 box standing on y = 189) and docs/cappy/cappy-vals.js; the
/// drawings in `docs/cappy/<pose>.svg` are the reference this must match.
enum CappyPose { idle, peek, breathe, read, sleep, wave }

/// A paw: an oval at [c], turned [tilt] degrees about its own centre.
typedef CappyPaw = ({Offset c, double rx, double ry, double tilt});

const _fur = Color(0xFFA0734C);
const _belly = Color(0xFFB88E66);
const _snout = Color(0xFF8F6443);
const _ear = Color(0xFF7B5638);
const _innerEar = Color(0xFF5E4130);
const _nose = Color(0xFF3B2A1F);
const _eye = Color(0xFF1A130D);
const _glint = Color(0xFFF3E7D7);
const _cheek = Color(0xFFC48A72);
const _cushion = Color(0xFF4A3626);
const _mug = Color(0xFFB9AB99);
const _cocoa = Color(0xFF4A2E0A);
const _book = Color(0xFF5E4A3A);
const _pages = Color(0xFFD9CFC2);

/// Every colour Cappy is drawn in. None of them is amber: amber keeps its three meanings.
const cappyPalette = <Color>[
  _fur, _belly, _snout, _ear, _innerEar, _nose, _eye, _glint, _cheek, _cushion, _mug, _cocoa, _book, _pages,
];

/// One pose's values: what cappyVals() returns in the design canvas.
class CappyLook {
  final double shadowRx;
  final bool cushion;
  final Offset rootShift;

  /// The head (ears included) moves by [headShift], then turns [headTilt] degrees about (100, 120).
  final Offset headShift;
  final double headTilt;

  /// Body and belly scale about (100, 186).
  final (double, double) bodyScale;
  final double bodyCy, bodyRx, bodyRy, bellyCy, bellyRx, bellyRy;
  final bool feet, eyesClosed;
  final double eyeCy, eyeRy;
  final bool glint, mug, book;
  final CappyPaw pawL, pawR;

  const CappyLook({
    required this.shadowRx,
    required this.cushion,
    required this.rootShift,
    required this.headShift,
    required this.headTilt,
    required this.bodyScale,
    required this.bodyCy,
    required this.bodyRx,
    required this.bodyRy,
    required this.bellyCy,
    required this.bellyRx,
    required this.bellyRy,
    required this.feet,
    required this.eyesClosed,
    required this.eyeCy,
    required this.eyeRy,
    required this.glint,
    required this.mug,
    required this.book,
    required this.pawL,
    required this.pawR,
  });
}

CappyPaw _paw(double x, double y, double rx, double ry, [double tilt = 0]) => (c: Offset(x, y), rx: rx, ry: ry, tilt: tilt);

/// [breath] is 0 to 1 (Breathing passes its blinds' open value); anything outside is clamped.
CappyLook cappyLook(CappyPose pose, {double breath = 0}) {
  final b = breath.clamp(0.0, 1.0);
  var shadowRx = 58.0, cushion = false, rootShift = Offset.zero, headShift = Offset.zero, headTilt = 0.0;
  var bodyScale = (1.0, 1.0);
  var bodyCy = 147.0, bodyRx = 56.0, bodyRy = 40.0, bellyCy = 157.0, bellyRx = 34.0, bellyRy = 26.0;
  var feet = true, eyesClosed = false, eyeCy = 52.0, eyeRy = 6.0, glint = true, mug = false, book = false;
  var pawL = _paw(52, 150, 9, 14, 12), pawR = _paw(148, 150, 9, 14, -12);
  switch (pose) {
    case CappyPose.idle:
      break;
    case CappyPose.wave:
      pawR = _paw(156, 113, 10, 15, -22);
      headTilt = -3;
    case CappyPose.peek:
      mug = true;
      pawL = _paw(84, 153, 9, 11);
      pawR = _paw(116, 153, 9, 11);
      headTilt = 4;
    case CappyPose.read:
      book = true;
      pawL = _paw(64, 160, 9, 11);
      pawR = _paw(136, 160, 9, 11);
      eyeCy = 55;
      eyeRy = 3.4;
      glint = false;
      headShift = const Offset(0, 3);
    case CappyPose.sleep:
      eyesClosed = true;
      feet = false;
      shadowRx = 68;
      (bodyCy, bodyRx, bodyRy, bellyCy, bellyRx, bellyRy) = (158, 66, 31, 168, 40, 17);
      headShift = const Offset(0, 18);
      headTilt = -7;
      pawL = _paw(76, 162, 13, 8);
      pawR = _paw(124, 162, 13, 8);
    case CappyPose.breathe:
      eyesClosed = true;
      cushion = true;
      shadowRx = 78;
      rootShift = const Offset(0, -7);
      bodyScale = (1 + 0.035 * b, 1 + 0.06 * b);
      headShift = Offset(0, -4 * b);
      pawL = _paw(50, 166, 9, 12, 20);
      pawR = _paw(150, 166, 9, 12, -20);
  }
  return CappyLook(
    shadowRx: shadowRx,
    cushion: cushion,
    rootShift: rootShift,
    headShift: headShift,
    headTilt: headTilt,
    bodyScale: bodyScale,
    bodyCy: bodyCy,
    bodyRx: bodyRx,
    bodyRy: bodyRy,
    bellyCy: bellyCy,
    bellyRx: bellyRx,
    bellyRy: bellyRy,
    feet: feet,
    eyesClosed: eyesClosed,
    eyeCy: eyeCy,
    eyeRy: eyeRy,
    glint: glint,
    mug: mug,
    book: book,
    pawL: pawL,
    pawR: pawR,
  );
}

class CappyPainter extends CustomPainter {
  final CappyPose pose;
  final double breath;
  final bool night;
  CappyPainter(this.pose, {this.breath = 0, this.night = true});

  @override
  void paint(Canvas canvas, Size size) {
    final v = cappyLook(pose, breath: breath);
    final fill = Paint();
    Paint solid(Color c) => fill..color = c;
    Paint line(Color c, double w, {StrokeCap cap = StrokeCap.round}) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = cap
      ..strokeJoin = StrokeJoin.round;
    void oval(double cx, double cy, double rx, double ry, Color c) =>
        canvas.drawOval(Rect.fromCenter(center: Offset(cx, cy), width: rx * 2, height: ry * 2), solid(c));
    void rrect(double x, double y, double w, double h, double r, Color c) =>
        canvas.drawRRect(RRect.fromLTRBR(x, y, x + w, y + h, Radius.circular(r)), solid(c));
    void turned(Offset about, double degrees, void Function() draw) {
      canvas
        ..save()
        ..translate(about.dx, about.dy)
        ..rotate(degrees * math.pi / 180)
        ..translate(-about.dx, -about.dy);
      draw();
      canvas.restore();
    }

    void head(void Function() draw) {
      canvas
        ..save()
        ..translate(v.headShift.dx, v.headShift.dy);
      turned(const Offset(100, 120), v.headTilt, draw);
      canvas.restore();
    }

    void paw(CappyPaw p) => turned(p.c, p.tilt, () => oval(p.c.dx, p.c.dy, p.rx, p.ry, _snout));

    canvas
      ..save()
      ..scale(size.width / 200, size.height / 200);
    oval(100, 189, v.shadowRx, 7, Colors.black.withValues(alpha: night ? 0.32 : 0.14));
    if (v.cushion) oval(100, 182, 80, 13, _cushion);
    canvas
      ..save()
      ..translate(v.rootShift.dx, v.rootShift.dy);

    head(() {
      oval(63, 32, 10, 9, _ear);
      oval(137, 32, 10, 9, _ear);
      oval(64.5, 33.5, 4.5, 4, _innerEar);
      oval(135.5, 33.5, 4.5, 4, _innerEar);
    });
    if (v.feet) {
      oval(76, 184, 15, 7, _ear);
      oval(124, 184, 15, 7, _ear);
    }
    canvas
      ..save()
      ..translate(100, 186)
      ..scale(v.bodyScale.$1, v.bodyScale.$2)
      ..translate(-100, -186);
    oval(100, v.bodyCy, v.bodyRx, v.bodyRy, _fur);
    oval(100, v.bellyCy, v.bellyRx, v.bellyRy, _belly);
    canvas.restore();

    head(() {
      rrect(50, 26, 100, 102, 38, _fur);
      canvas.drawPath(
        Path()
          ..moveTo(96, 28)
          ..quadraticBezierTo(97, 19, 103, 17)
          ..moveTo(101, 28)
          ..quadraticBezierTo(104, 21, 110, 21),
        line(_ear, 3),
      );
      rrect(55, 68, 90, 58, 27, _snout);
      oval(72, 96, 9, 5.5, _cheek.withValues(alpha: 0.65));
      oval(128, 96, 9, 5.5, _cheek.withValues(alpha: 0.65));
      rrect(78, 73, 44, 15, 7.5, _nose);
      canvas.drawPath(
        Path()
          ..moveTo(100, 88)
          ..lineTo(100, 98)
          ..moveTo(91, 98)
          ..quadraticBezierTo(95.5, 103, 100, 98)
          ..quadraticBezierTo(104.5, 103, 109, 98),
        line(_nose, 2.5),
      );
      if (v.eyesClosed) {
        canvas.drawPath(
          Path()
            ..moveTo(69, 52)
            ..quadraticBezierTo(76, 58, 83, 52)
            ..moveTo(117, 52)
            ..quadraticBezierTo(124, 58, 131, 52),
          line(_eye, 3),
        );
      } else {
        oval(76, v.eyeCy, 5, v.eyeRy, _eye);
        oval(124, v.eyeCy, 5, v.eyeRy, _eye);
        if (v.glint) {
          canvas.drawCircle(const Offset(77.8, 49.5), 1.8, solid(_glint));
          canvas.drawCircle(const Offset(125.8, 49.5), 1.8, solid(_glint));
        }
      }
    });

    if (v.mug) {
      canvas.drawPath(
        Path()
          ..moveTo(95, 133)
          ..quadraticBezierTo(92, 129, 95, 125)
          ..quadraticBezierTo(98, 121, 95, 117)
          ..moveTo(105, 133)
          ..quadraticBezierTo(102, 129, 105, 125)
          ..quadraticBezierTo(108, 121, 105, 117),
        line(_mug.withValues(alpha: 0.55), 2),
      );
      canvas.drawPath(
        Path()
          ..moveTo(115, 143)
          ..quadraticBezierTo(125, 143, 125, 151)
          ..quadraticBezierTo(125, 159, 115, 159),
        line(_mug, 4, cap: StrokeCap.butt),
      );
      rrect(84, 136, 32, 32, 6, _mug);
      oval(100, 139, 12.5, 3.2, _cocoa);
    }
    if (v.book) {
      canvas.drawPath(Path()..addPolygon(const [Offset(63, 150), Offset(100, 158), Offset(137, 150), Offset(137, 168), Offset(100, 176), Offset(63, 168)], true), solid(_book));
      canvas.drawPath(
        Path()
          ..addPolygon(const [Offset(67, 147), Offset(100, 154), Offset(100, 171), Offset(67, 164)], true)
          ..addPolygon(const [Offset(133, 147), Offset(100, 154), Offset(100, 171), Offset(133, 164)], true),
        solid(_pages),
      );
      canvas.drawPath(
        Path()
          ..moveTo(73, 153)
          ..lineTo(94, 157.5)
          ..moveTo(73, 158)
          ..lineTo(94, 162.5)
          ..moveTo(106, 157.5)
          ..lineTo(127, 153)
          ..moveTo(106, 162.5)
          ..lineTo(127, 158),
        line(_mug, 1.5),
      );
    }
    paw(v.pawL);
    paw(v.pawR);
    canvas
      ..restore()
      ..restore();
  }

  @override
  bool shouldRepaint(CappyPainter o) => o.pose != pose || o.breath != breath || o.night != night;
}

/// Cappy at [size] dp, following the theme: the night drawing on dark screens, the day one on light.
class Cappy extends StatelessWidget {
  final CappyPose pose;
  final double size;
  final double breath;
  const Cappy(this.pose, {super.key, required this.size, this.breath = 0});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: CappyPainter(pose, breath: breath, night: Theme.of(context).brightness == Brightness.dark),
      ),
    ),
  );
}
