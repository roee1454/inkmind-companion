import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_phone.dart';

/// How a usage stands against its ceiling: within it, close to it (80% or a forecast past it), or past it.
enum UsageTone { ok, warn, over }

/// Colours for data: the series of a chart and the fills of a meter. They come from the palette ramps and were checked
/// for colour-blind separation and contrast on both surfaces, so a chart reads the same in light and dark.
abstract final class DataColors {
  static bool _dark(BuildContext context) => Theme.of(context).brightness == Brightness.dark;

  /// The categorical series, in fixed order: the first series is always the first colour.
  static List<Color> series(BuildContext context) =>
      _dark(context) ? const [Palette.navy500, Palette.azure400] : const [Palette.navy600, Palette.azure400];

  /// The part of a bar that counts (the inquiries that became an appointment). One hue with [barRest], so the two read
  /// as a part of a whole, not as two series.
  static Color barPart(BuildContext context) => _dark(context) ? Palette.navy100 : Palette.navy900;

  /// The rest of that bar, and a bar with no part to point at. Under 3:1 on the surface, so its number is always
  /// written beside it.
  static Color barRest(BuildContext context) => _dark(context) ? Palette.night500 : Palette.navy300;

  /// The fill of a usage at [tone].
  static Color usage(BuildContext context, UsageTone tone) {
    final c = context.colors;
    return switch (tone) {
      UsageTone.ok => c.actionPrimary,
      UsageTone.warn => _dark(context) ? Palette.amber300 : Palette.amber500,
      UsageTone.over => c.textDanger,
    };
  }

  /// The text colour of a caption at [tone]: warnings stay readable on the surface.
  static Color caption(BuildContext context, UsageTone tone) {
    final c = context.colors;
    return switch (tone) {
      UsageTone.ok => c.textSecondary,
      UsageTone.warn => _dark(context) ? Palette.amber300 : c.textWarning,
      UsageTone.over => c.textDanger,
    };
  }
}

/// One part of a meter's fill, such as one provider's share of the month.
class UsageSegment {
  const UsageSegment(this.value, this.color);

  final double value;
  final Color color;
}

/// A usage against its ceiling: a label and the figures above an 8px bar, a line under it.
///
/// The bar is filled to [used]; [segments] split the fill into parts. [forecast] continues the fill as a hatched stretch
/// (where the month is heading), and [mark] draws the ceiling as a short upright line, so a usage past its ceiling shows
/// the fill running beyond the mark. The scale is the largest of [max], [used] and [forecast].
class UsageMeter extends StatelessWidget {
  const UsageMeter({
    super.key,
    required this.label,
    required this.valueText,
    required this.used,
    required this.max,
    this.forecast,
    this.mark,
    this.segments,
    this.tone = UsageTone.ok,
    this.caption,
    this.captionEnd,
  });

  final String label;

  /// The figures beside the label ("280 מתוך 480 ₪").
  final String valueText;
  final double used;
  final double max;
  final double? forecast;
  final double? mark;
  final List<UsageSegment>? segments;
  final UsageTone tone;

  /// Under the bar at the start, in the tone's colour when it warns.
  final String? caption;

  /// Under the bar at the end, quiet.
  final String? captionEnd;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      container: true,
      label: [label, valueText, ?caption, ?captionEnd].join(', '),
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Flexible(child: Text(label, style: AppText.labelMedium.copyWith(color: c.textPrimary))),
                const SizedBox(width: Space.sm),
                // On a narrow screen the figures may wrap rather than push the meter past its card.
                Flexible(
                  child: Text(valueText, textAlign: TextAlign.end, style: context.under.copyWith(color: c.textSecondary)),
                ),
              ],
            ),
            const SizedBox(height: Space.xs),
            SizedBox(
              height: 18,
              child: CustomPaint(
                painter: _MeterPainter(
                  used: used,
                  max: max,
                  forecast: forecast,
                  mark: mark,
                  segments: segments ?? [UsageSegment(used, DataColors.usage(context, tone))],
                  fill: DataColors.usage(context, tone),
                  track: c.borderDefault,
                  gap: c.bgSurface,
                  markColor: c.textPrimary,
                  rtl: Directionality.of(context) == TextDirection.rtl,
                ),
              ),
            ),
            if (caption != null || captionEnd != null) ...[
              const SizedBox(height: Space.xxs),
              Row(
                mainAxisAlignment: caption == null ? MainAxisAlignment.end : MainAxisAlignment.spaceBetween,
                children: [
                  if (caption != null)
                    Flexible(child: Text(caption!, style: AppText.caption.copyWith(color: DataColors.caption(context, tone)))),
                  if (caption != null && captionEnd != null) const SizedBox(width: Space.sm),
                  if (captionEnd != null)
                    Flexible(
                      child: Text(captionEnd!, textAlign: TextAlign.end, style: context.meta.copyWith(color: c.textTertiary)),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MeterPainter extends CustomPainter {
  _MeterPainter({
    required this.used,
    required this.max,
    required this.forecast,
    required this.mark,
    required this.segments,
    required this.fill,
    required this.track,
    required this.gap,
    required this.markColor,
    required this.rtl,
  });

  final double used;
  final double max;
  final double? forecast;
  final double? mark;
  final List<UsageSegment> segments;
  final Color fill;
  final Color track;
  final Color gap;
  final Color markColor;
  final bool rtl;

  static const _bar = 8.0;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = [max, used, forecast ?? 0, mark ?? 0].reduce(math.max);
    if (scale <= 0) return;
    final top = (size.height - _bar) / 2;
    final w = size.width;
    // Positions are measured from the start edge: the right in Hebrew.
    Rect span(double from, double to) {
      final a = (from / scale).clamp(0.0, 1.0) * w;
      final b = (to / scale).clamp(0.0, 1.0) * w;
      return rtl ? Rect.fromLTRB(w - b, top, w - a, top + _bar) : Rect.fromLTRB(a, top, b, top + _bar);
    }

    final whole = RRect.fromRectAndRadius(Rect.fromLTWH(0, top, w, _bar), const Radius.circular(_bar / 2));
    canvas.drawRRect(whole, Paint()..color = track);
    canvas.save();
    canvas.clipRRect(whole);

    var at = 0.0;
    for (var i = 0; i < segments.length; i++) {
      final s = segments[i];
      if (s.value <= 0) continue;
      final r = span(at, at + s.value);
      canvas.drawRect(r, Paint()..color = s.color);
      at += s.value;
      // A 2px cut of surface between two parts, so they read as parts.
      if (i < segments.length - 1 && at < used) {
        final x = rtl ? r.left : r.right;
        canvas.drawRect(Rect.fromLTWH(x - 1, top, 2, _bar), Paint()..color = gap);
      }
    }

    final f = forecast;
    if (f != null && f > used) {
      final r = span(used, f);
      canvas.drawRect(r, Paint()..color = fill.withValues(alpha: 0.18));
      final stripe = Paint()
        ..color = fill.withValues(alpha: 0.55)
        ..strokeWidth = 1.5;
      canvas.save();
      canvas.clipRect(r);
      for (var x = r.left - _bar; x < r.right + _bar; x += 5) {
        canvas.drawLine(Offset(x, top + _bar), Offset(x + _bar, top), stripe);
      }
      canvas.restore();
    }
    canvas.restore();

    final m = mark;
    if (m != null && m > 0) {
      final x = span(0, m);
      final mx = (rtl ? x.left : x.right).clamp(1.0, w - 1);
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(mx - 1, 0, 2, size.height), const Radius.circular(1)),
        Paint()..color = markColor,
      );
    }
  }

  @override
  bool shouldRepaint(_MeterPainter old) =>
      old.used != used ||
      old.max != max ||
      old.forecast != forecast ||
      old.mark != mark ||
      old.fill != fill ||
      old.track != track ||
      old.rtl != rtl ||
      old.segments.length != segments.length;
}
