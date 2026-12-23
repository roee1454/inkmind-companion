/// Big shapes of ink that change every frame, drawn as triangles.
///
/// In the browser a big path with a rough edge is filled in by the processor, pixel by pixel, and sent to the graphics
/// chip as a picture, again for every frame it moves: a sea of ink over an iPhone's screen is millions of pixels a
/// frame. The same shape as triangles is a few hundred numbers, and the chip fills it in by itself. A small shape can
/// stay a [Path]: a drip, a drop. One that never changes goes on an [InkStamp].
///
/// Triangles have hard edges, so each shape gets a rim one pixel wide in which its colour fades out.
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

/// Ink between the line [edge] and the height [foot], from [left] to [right]. The line is the edge that shows; the
/// other three sides are cut off straight, so they belong off the screen or under something.
void drawInkField(
  Canvas canvas,
  Color color, {
  required double left,
  required double right,
  required double foot,
  required double Function(double x) edge,
  double step = 5,
}) {
  final n = math.max(1, ((right - left) / step).ceil());
  final line = [for (var i = 0; i <= n; i++) _at(edge, left + (right - left) * i / n)];
  final rim = _rimOf(canvas), down = foot >= line.first.dy ? -1.0 : 1.0;
  final mesh = _Mesh((n + 1) * 3, n * 12);
  for (final (i, p) in line.indexed) {
    final along = line[math.min(i + 1, n)] - line[math.max(i - 1, 0)], far = along.distance;
    // Straight out of the ink: up where the ink is under the line, down where it is over it.
    final out = Offset(-along.dy * down, along.dx * down) / far * rim;
    mesh
      ..point(p + out, faded: true)
      ..point(p - out)
      ..point(Offset(p.dx, foot));
    if (i == 0) continue;
    final a = (i - 1) * 3, b = i * 3;
    mesh
      ..quad(a, b, a + 1, b + 1)
      ..quad(a + 1, b + 1, a + 2, b + 2);
  }
  mesh.draw(canvas, color);
}

Offset _at(double Function(double x) edge, double x) => Offset(x, edge(x));

/// The shape inside the closed line [outline]. It has to have one upper and one lower side: going from its left end to
/// its right end along either never leads back by more than a little roughness, as with an island, a blot or a card.
void drawInkShape(Canvas canvas, List<Offset> outline, Color color) {
  final n = outline.length;
  if (n < 3) return;
  final mesh = _Mesh(n * 2, n * 9);
  _rim(mesh, outline, _rimOf(canvas));
  // Zip the two sides together from the left end to the right end.
  var first = 0, last = 0;
  for (var i = 1; i < n; i++) {
    if (outline[i].dx < outline[first].dx) first = i;
    if (outline[i].dx > outline[last].dx) last = i;
  }
  int on(int i) => (i + 1) % n;
  int back(int i) => (i + n - 1) % n;
  var a = first, b = first;
  while (a != last || b != last) {
    if (b == last || a != last && outline[on(a)].dx <= outline[back(b)].dx) {
      mesh.triangle(a, on(a), b);
      a = on(a);
    } else {
      mesh.triangle(a, back(b), b);
      b = back(b);
    }
  }
  mesh.draw(canvas, color);
}

/// The ribbon between two lines that run side by side, with as many points each.
void drawInkRibbon(Canvas canvas, List<Offset> one, List<Offset> other, Color color) {
  final n = one.length, outline = [...one, ...other.reversed];
  if (n < 2) return;
  final mesh = _Mesh(n * 4, n * 18);
  _rim(mesh, outline, _rimOf(canvas));
  for (var i = 1; i < n; i++) {
    mesh.quad(i - 1, i, n * 2 - i, n * 2 - 1 - i);
  }
  mesh.draw(canvas, color);
}

/// What is left of the shape inside [outline] (see [drawInkShape]) once everything above the line [level] is gone, and
/// everything under the line [foot]. It can be in several pieces.
void drawInkBelow(Canvas canvas, List<Offset> outline, double Function(double x) level, Color color, {double Function(double x)? foot}) {
  final (:upper, :lower) = inkSides(outline);
  final from = upper.first.dx, to = upper.last.dx;
  final along = {
    for (final p in outline) p.dx,
    for (var x = from; x < to; x += 5) x,
  }.toList()..sort();
  final tops = inkHeights(upper, along), feet = inkHeights(lower, along);
  for (final (i, x) in along.indexed) {
    tops[i] = math.max(tops[i], level(x));
    if (foot != null) feet[i] = math.min(feet[i], foot(x));
  }
  final piece = <Offset>[], under = <Offset>[];
  void end() {
    if (piece.length > 1) drawInkShape(canvas, [...piece, ...under.reversed], color);
    piece.clear();
    under.clear();
  }

  for (final (i, x) in along.indexed) {
    final deep = feet[i] - tops[i];
    if (i > 0) {
      final was = feet[i - 1] - tops[i - 1];
      // The line crosses the lower side between the two.
      if (was > 0 != deep > 0) {
        final t = was / (was - deep);
        piece.add(Offset.lerp(Offset(along[i - 1], feet[i - 1]), Offset(x, feet[i]), t)!);
        if (deep <= 0) end();
      }
    }
    if (deep <= 0) continue;
    piece.add(Offset(x, tops[i]));
    under.add(Offset(x, feet[i]));
  }
  end();
}

/// The upper and the lower side of a closed line, each from its left end to its right end.
({List<Offset> upper, List<Offset> lower}) inkSides(List<Offset> outline) {
  final n = outline.length;
  var first = 0, last = 0;
  for (var i = 1; i < n; i++) {
    if (outline[i].dx < outline[first].dx) first = i;
    if (outline[i].dx > outline[last].dx) last = i;
  }
  List<Offset> side(int way) {
    final points = [outline[first]];
    for (var i = first; i != last;) {
      i = (i + way + n) % n;
      points.add(outline[i]);
    }
    return points;
  }

  final a = side(1), b = side(-1);
  double height(List<Offset> side) => side.fold(0.0, (sum, p) => sum + p.dy) / side.length;
  return height(a) <= height(b) ? (upper: a, lower: b) : (upper: b, lower: a);
}

/// The height of a [side] at each place [along] it; those go from left to right.
List<double> inkHeights(List<Offset> side, List<double> along) {
  var at = 0;
  return [
    for (final x in along)
      () {
        while (at < side.length - 2 && side[at + 1].dx < x) {
          at++;
        }
        final a = side[at], b = side[at + 1], wide = b.dx - a.dx;
        return wide == 0 ? a.dy : a.dy + (b.dy - a.dy) * ((x - a.dx) / wide).clamp(0.0, 1.0);
      }(),
  ];
}

/// The shape inside the closed line [outline] when all of it can be seen from [centre]: a blob of paint. Its rim fades
/// into [rim], by default into nothing; with a [blendMode] that has to be the colour that changes nothing.
void drawInkStar(Canvas canvas, Offset centre, List<Offset> outline, Color color, {BlendMode blendMode = BlendMode.srcOver, Color? rim}) {
  final n = outline.length;
  if (n < 3) return;
  final mesh = _Mesh(n * 2 + 1, n * 9);
  _rim(mesh, outline, _rimOf(canvas));
  mesh.point(centre);
  for (var i = 0; i < n; i++) {
    mesh.triangle(n * 2, i, (i + 1) % n);
  }
  mesh.draw(canvas, color, blendMode: blendMode, rim: rim);
}

/// Half of one of the screen's pixels, in the canvas's own measure.
double _rimOf(Canvas canvas) {
  final m = canvas.getTransform();
  final scale = math.sqrt(m[0] * m[0] + m[1] * m[1]);
  return 0.5 / ((PlatformDispatcher.instance.implicitView?.devicePixelRatio ?? 2) * (scale < 0.01 ? 1 : scale));
}

/// The points of [outline], drawn in by [rim], and after them the same points out by it, where the colour has faded.
void _rim(_Mesh mesh, List<Offset> outline, double rim) {
  final n = outline.length;
  var area = 0.0;
  for (var i = 0; i < n; i++) {
    final a = outline[i], b = outline[(i + 1) % n];
    area += a.dx * b.dy - b.dx * a.dy;
  }
  final way = area > 0 ? rim : -rim;
  final outs = [
    for (var i = 0; i < n; i++)
      () {
        final along = outline[(i + 1) % n] - outline[(i + n - 1) % n], far = along.distance;
        return far < 1e-6 ? Offset.zero : Offset(along.dy, -along.dx) / far * way;
      }(),
  ];
  for (var i = 0; i < n; i++) {
    mesh.point(outline[i] - outs[i]);
  }
  for (var i = 0; i < n; i++) {
    mesh.point(outline[i] + outs[i], faded: true);
  }
  for (var i = 0; i < n; i++) {
    final next = (i + 1) % n;
    mesh.quad(i, next, n + i, n + next);
  }
}

class _Mesh {
  _Mesh(int points, int corners) : _places = Float32List(points * 2), _full = Uint8List(points), _corners = Uint16List(corners);

  final Float32List _places;
  final Uint8List _full;
  final Uint16List _corners;
  int _points = 0;
  int _used = 0;

  void point(Offset at, {bool faded = false}) {
    _places[_points * 2] = at.dx;
    _places[_points * 2 + 1] = at.dy;
    _full[_points++] = faded ? 0 : 1;
  }

  void triangle(int a, int b, int c) {
    _corners[_used++] = a;
    _corners[_used++] = b;
    _corners[_used++] = c;
  }

  /// Two triangles between the sides [a]-[b] and [c]-[d].
  void quad(int a, int b, int c, int d) {
    triangle(a, b, c);
    triangle(b, d, c);
  }

  void draw(Canvas canvas, Color color, {BlendMode blendMode = BlendMode.srcOver, Color? rim}) {
    final full = color.toARGB32(), none = (rim ?? color.withValues(alpha: 0)).toARGB32();
    final colors = Int32List(_points);
    for (var i = 0; i < _points; i++) {
      colors[i] = _full[i] == 1 ? full : none;
    }
    final shape = Vertices.raw(
      VertexMode.triangles,
      Float32List.sublistView(_places, 0, _points * 2),
      colors: colors,
      indices: Uint16List.sublistView(_corners, 0, _used),
    );
    // The colours of the points as they are: nothing of the paint's own.
    canvas.drawVertices(shape, BlendMode.dst, Paint()..blendMode = blendMode);
    shape.dispose();
  }
}

/// Ink that keeps its shape while things around it move, painted once for each [K] (its colours) and used again in every
/// frame. In the browser a [Path] drawn in a new frame counts as a new shape and is filled in again; one inside a
/// picture that was kept does not.
class InkStamp<K extends Object> {
  InkStamp(this._paint);

  final void Function(Canvas canvas, K colors) _paint;
  final Map<K, Picture> _kept = {};

  /// More than any screen has at once.
  static const _most = 12;

  void draw(Canvas canvas, K colors) {
    var picture = _kept[colors];
    if (picture == null) {
      if (_kept.length >= _most) _kept.remove(_kept.keys.first);
      final recorder = PictureRecorder();
      _paint(Canvas(recorder), colors);
      picture = _kept[colors] = recorder.endRecording();
    }
    canvas.drawPicture(picture);
  }
}
