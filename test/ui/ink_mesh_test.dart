import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:companion/ui/motion/ink_mesh.dart';
import 'package:companion/ui/motion/ink_live.dart';
import 'package:companion/ui/motion/ink_wet_island.dart';
import 'package:flutter_test/flutter_test.dart';

/// Ink drawn as triangles has to look like the same shape drawn as a path.
const _ink = Color(0xFF0B1F4B);
const _wide = 400, _high = 200;

Future<Uint8List> _picture(void Function(Canvas canvas) draw) async {
  final recorder = PictureRecorder();
  final canvas = Canvas(recorder)..drawColor(const Color(0xFFFFFFFF), BlendMode.src);
  draw(canvas);
  final picture = recorder.endRecording(), image = await picture.toImage(_wide, _high);
  final data = await image.toByteData();
  picture.dispose();
  image.dispose();
  return data!.buffer.asUint8List();
}

/// The pixels that differ clearly, in one of the two or in the other.
int _unlike(Uint8List a, Uint8List b) {
  var n = 0;
  for (var i = 0; i < a.length; i += 4) {
    if ((a[i] - b[i]).abs() > 150) n++;
  }
  return n;
}

Future<void> _same(void Function(Canvas canvas) mesh, Path path) async {
  final paint = Paint()..color = _ink;
  final drawn = await _picture(mesh), asked = await _picture((c) => c.drawPath(path, paint)), empty = await _picture((_) {});
  expect(_unlike(asked, empty), greaterThan(500), reason: 'there is something to compare');
  expect(_unlike(drawn, asked), lessThan(40));
}

void main() {
  const box = Rect.fromLTWH(20, 50, 360, 90);
  final island = inkIslandOutline(box, 30, rough: InkWetIsland.rough);

  test('a closed shape, whichever way its line runs', () async {
    await _same((c) => drawInkShape(c, island, _ink), inkPolygon(island));
    await _same((c) => drawInkShape(c, island.reversed.toList(), _ink), inkPolygon(island));
  });

  test('ink between a wavy surface and the foot of the screen', () async {
    double edge(double x) => 80 + 20 * math.sin(x / 40);
    await _same(
      (c) => drawInkField(c, _ink, left: 0, right: 400, foot: 200, edge: edge),
      inkPolygon([for (var x = 0.0; x <= 400; x += 5) Offset(x, edge(x)), const Offset(400, 200), const Offset(0, 200)]),
    );
  });

  test('a blob', () async {
    const middle = Offset(200, 100);
    final blob = [for (var i = 0; i < 90; i++) middle + Offset.fromDirection(i / 45 * math.pi, 60 + 14 * math.sin(i / 3))];
    await _same((c) => drawInkStar(c, middle, blob, _ink), inkPolygon(blob));
  });

  test('a band between two lines', () async {
    final one = [for (var x = 0.0; x <= 400; x += 10) Offset(x, 60 + 10 * math.sin(x / 30))];
    final other = [for (final p in one) p + const Offset(0, 24)];
    await _same((c) => drawInkRibbon(c, one, other, _ink), inkPolygon([...one, ...other.reversed]));
  });

  test('what is left of a shape under a line, also in several pieces', () async {
    // Its crests reach over the shape, so what is left hangs together nowhere.
    double level(double x) => 125 + 30 * math.sin(x / 25);
    final above = Path()..addPolygon([const Offset(0, -10), for (var x = 0.0; x <= 400; x += 2) Offset(x, level(x)), const Offset(400, -10)], true);
    await _same((c) => drawInkBelow(c, island, level, _ink), Path.combine(PathOperation.difference, inkPolygon(island), above));
    final gone = await _picture((c) => drawInkBelow(c, island, (_) => 190, _ink));
    expect(_unlike(gone, await _picture((_) {})), 0);
  });

  test('a stamp is recorded once for each of its colours', () async {
    var drawn = 0;
    final stamp = InkStamp<Color>((canvas, color) {
      drawn++;
      canvas.drawPath(inkPolygon(island), Paint()..color = color);
    });
    void twice(Canvas canvas) => stamp
      ..draw(canvas, _ink)
      ..draw(canvas, _ink);
    await _same(twice, inkPolygon(island));
    expect(drawn, 1);
    await _picture((c) => stamp.draw(c, const Color(0xFF1677D2)));
    expect(drawn, 2);
  });
}
