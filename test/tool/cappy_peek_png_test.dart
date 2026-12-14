import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:doomtrack/cappy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Paints the nudge's large icon from the same painter the app uses. It re-writes the file on every run,
// so a change to Cappy shows up as a PNG diff in git. Android needs a bitmap here, not a painter.
const _path = 'android/app/src/main/res/drawable-nodpi/cappy_peek.png';

void main() {
  testWidgets('writes the 256 px nudge picture', (tester) async {
    await tester.runAsync(() async {
      final rec = ui.PictureRecorder();
      CappyPainter(CappyPose.peek).paint(Canvas(rec), const Size.square(256));
      final image = await rec.endRecording().toImage(256, 256);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      final file = File(_path);
      file.parent.createSync(recursive: true);
      file.writeAsBytesSync(png!.buffer.asUint8List());
    });
    final bytes = File(_path).readAsBytesSync();
    final header = ByteData.sublistView(bytes, 16, 24); // PNG IHDR: width then height, big-endian
    expect([header.getUint32(0), header.getUint32(4)], [256, 256]);
  });
}
