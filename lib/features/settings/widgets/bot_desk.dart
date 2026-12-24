import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import 'bot_widgets.dart';
import 'settings_frame.dart';

/// The parts the "בוט לקוחות" pages share on a computer. A phone draws its own rows.

/// Changes that are saved on the spot, each under the key of its line: the line shows what was chosen and waits, and goes
/// back to what is saved when the save is refused.
mixin BotLineSaves<T extends StatefulWidget> on State<T> {
  final _saving = <String, Object?>{};

  bool isSaving(String key) => _saving.containsKey(key);

  /// What the line of [key] shows: the choice on its way to the server, or what is saved.
  V chosen<V>(String key, V saved) => isSaving(key) ? _saving[key] as V : saved;

  Future<void> saveLine(String key, Object? value, Future<void> Function() action) async {
    if (isSaving(key)) return;
    setState(() => _saving[key] = value);
    await saveBotSetting(context, action);
    if (mounted) setState(() => _saving.remove(key));
  }
}

/// A line of the bot's first page: a name, what is set there now, and the way in. In a narrow card the value goes under the
/// name.
class BotOpenLine extends StatelessWidget {
  const BotOpenLine({super.key, required this.title, this.value, this.number, this.badge, this.loading = false, this.oneLine = false, required this.onTap});

  final String title;

  /// Said in parts (" · "): it breaks between them and never inside one.
  final String? value;

  /// The step's place on the customer's way.
  final int? number;

  /// What still waits for somebody here.
  final Widget? badge;

  /// More of [value] is on its way.
  final bool loading;

  /// The studio's own words: only where they start.
  final bool oneLine;
  final VoidCallback onTap;

  static String _parts(String value) => value.split(' · ').map((p) => p.replaceAll(' ', '\u00A0')).join('\u00A0· ');

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final narrow = MediaQuery.sizeOf(context).width < Breakpoints.wide;
    final value = this.value;
    final words = value == null || value.isEmpty
        ? null
        : Text(
            oneLine ? value : _parts(value),
            semanticsLabel: value,
            maxLines: oneLine ? 1 : null,
            overflow: oneLine ? TextOverflow.ellipsis : null,
            textAlign: narrow ? TextAlign.start : TextAlign.end,
            style: AppText.bodySmall.copyWith(color: c.textSecondary),
          );
    const wait = AppSkeleton(width: 64, height: 12);
    final number = this.number;
    return HoverLit(
      builder: (context, lit) {
        final name = Text(title, style: AppText.labelLarge.copyWith(color: lit ? c.textLink : c.textPrimary, height: 1.375));
        return Pressable(
          onTap: onTap,
          borderRadius: Radii.sm,
          motion: PressMotion.none,
          hoverTint: false,
          builder: (_, _) => ConstrainedBox(
            constraints: BoxConstraints(minHeight: narrow ? 58 : 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.sm),
              child: Row(
                children: [
                  if (number != null) ...[BotStepNumber(number), const SizedBox(width: Space.md)],
                  if (narrow)
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          name,
                          if (words != null || badge != null || loading)
                            Wrap(spacing: Space.sm, runSpacing: Space.xs, crossAxisAlignment: WrapCrossAlignment.center, children: [?words, if (loading) wait, ?badge]),
                        ],
                      ),
                    )
                  else ...[
                    name,
                    const SizedBox(width: Space.lg),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (words != null) Flexible(child: words),
                          if (loading) ...[const SizedBox(width: Space.sm), wait],
                          if (badge != null) ...[const SizedBox(width: 10), badge!],
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(width: Space.md),
                  AppGlyphIcon(AppIcons.forward, size: 18, color: c.iconSecondary),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The number of a step, in a circle. [current] is the step that is open.
class BotStepNumber extends StatelessWidget {
  const BotStepNumber(this.number, {super.key, this.current = false, this.size = 26});

  final int number;
  final bool current;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: current ? c.actionPrimary : c.bgAccentSubtle, shape: BoxShape.circle),
      child: Text('$number', style: AppText.labelSmall.copyWith(fontSize: 13, height: 1, color: current ? c.textOnPrimary : c.textBrand)),
    );
  }
}

/// A line of words that opens: a message, a template, a question with its answer. Its [text] is cut after [lines] lines.
class BotTextLine extends StatelessWidget {
  const BotTextLine({super.key, required this.title, this.tag, required this.text, this.icon, this.end, this.glyph, this.lines = 1, this.minHeight = 52, required this.onTap});

  final String title;

  /// What kind of thing it is, small beside the name ("תבנית").
  final String? tag;
  final String text;

  /// On a small tile before the words, where lines of two kinds stand together.
  final AppGlyph? icon;

  /// Where it stands: a badge, or quiet words.
  final Widget? end;

  /// What a press does; the arrow of a line that leads on when null.
  final AppGlyph? glyph;

  /// Lines the name and the text may each take.
  final int lines;
  final double minHeight;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final icon = this.icon;
    return HoverLit(
      enabled: onTap != null,
      builder: (context, lit) => Pressable(
        onTap: onTap,
        borderRadius: Radii.sm,
        motion: PressMotion.none,
        hoverTint: false,
        builder: (_, _) => ConstrainedBox(
          constraints: BoxConstraints(minHeight: minHeight),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: lines > 1 ? 10 : 6),
            child: Row(
              children: [
                if (icon != null) ...[
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: c.bgAccentSubtle, borderRadius: Radii.circular(Radii.md)),
                    child: AppGlyphIcon(icon, size: 20, color: c.textBrand),
                  ),
                  const SizedBox(width: Space.md),
                ],
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text.rich(
                        TextSpan(
                          text: title,
                          children: [if (tag != null) TextSpan(text: '  $tag', style: AppText.caption.copyWith(color: c.textSecondary))],
                        ),
                        maxLines: lines,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.labelLarge.copyWith(color: lit ? c.textLink : c.textPrimary, height: 1.375),
                      ),
                      Text(text, maxLines: lines, overflow: TextOverflow.ellipsis, style: AppText.bodySmall.copyWith(color: c.textSecondary)),
                    ],
                  ),
                ),
                if (end != null) ...[const SizedBox(width: Space.lg), end!],
                const SizedBox(width: Space.md),
                AppGlyphIcon(glyph ?? AppIcons.forward, size: 18, color: c.iconSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The place of a [BotTextLine] whose words are still loading.
class BotTextLineSkeleton extends StatelessWidget {
  const BotTextLineSkeleton({super.key, required this.at, this.minHeight = 52});

  /// Its place in the list, which sets how long its lines are.
  final int at;
  final double minHeight;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(minHeight: minHeight, minWidth: double.infinity),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 9,
      children: [
        AppSkeleton(width: 110.0 + at * 47 % 80, height: 14),
        FractionallySizedBox(alignment: AlignmentDirectional.centerStart, widthFactor: 0.45 + (at * 83 % 40) / 100, child: const AppSkeleton(height: 12)),
      ],
    ),
  );
}

/// Two parts of a page side by side, or one under the other where the card is narrow.
class BotTwoParts extends StatelessWidget {
  const BotTwoParts({super.key, required this.first, required this.second});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < Breakpoints.wide) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: Space.xl, children: [first, second]);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: width >= DeskSizes.large ? 40 : 28,
      children: [
        Expanded(child: first),
        Expanded(child: second),
      ],
    );
  }
}

/// A sentence in quiet words, at the page's own edge.
class BotNote extends StatelessWidget {
  const BotNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(text, style: AppText.bodySmall.copyWith(color: context.colors.textSecondary));
}

/// A setting whose value is words or a link: what is written now, and the word that opens it for a change.
class BotWordsLine extends StatelessWidget {
  const BotWordsLine({super.key, required this.title, required this.value, this.note, this.link = false, this.missing = false, required this.onEdit});

  final String title;

  /// Empty while nothing was written.
  final String value;

  /// What it is for; shown only while nothing was written.
  final String? note;
  final bool link;

  /// The bot cannot do without it: an empty one is marked instead of said.
  final bool missing;

  /// Null for a viewer who may not change it.
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final empty = value.isEmpty;
    return SettingsLine(
      title: title,
      note: empty ? note : null,
      state: empty
          ? (missing ? const StatusBadge(label: 'חסר', tone: StatusTone.warning, dot: false) : const SettingsLineValue('לא הוגדר'))
          : Tooltip(
              message: value,
              excludeFromSemantics: true,
              waitDuration: const Duration(milliseconds: 600),
              child: Text(
                value,
                maxLines: link ? 1 : 2,
                overflow: TextOverflow.ellipsis,
                textDirection: link ? TextDirection.ltr : null,
                style: (link ? AppText.labelLarge : AppText.labelMedium).copyWith(color: c.textPrimary, height: 1.375),
              ),
            ),
      control: onEdit == null ? null : SettingsLineAction(empty ? 'הוספה' : 'שינוי', onPressed: onEdit),
    );
  }
}
