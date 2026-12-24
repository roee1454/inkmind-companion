import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';

/// The parts a settings page is made of on a computer: the column it keeps to, one setting on one line, the choice at the
/// end of a line, and the line of a connected service. A phone draws its own rows and panels.

/// Keeps what a settings page holds to one column at the start edge of its card, whatever the card's width.
class SettingsColumn extends StatelessWidget {
  const SettingsColumn({super.key, required this.child});

  final Widget child;

  /// The width of the words and the fields; a large window has a little more.
  static double textWidth(BuildContext context) => MediaQuery.sizeOf(context).width >= DeskSizes.large ? 700 : 640;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.topStart,
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: textWidth(context) + DeskSizes.edge * 2),
      child: Padding(padding: const EdgeInsets.symmetric(horizontal: DeskSizes.edge), child: child),
    ),
  );
}

/// One setting on one line: its name and at most a short grey note at the start, then its state in quiet words or a badge,
/// and its control at the end (a switch, a [SettingsSelect], a button). It starts and ends where the page's text does.
/// Lines stand in a `SettingsGroup`, which draws the hairlines between them.
///
/// With [onTap] the whole line opens something and shows it with an arrow; with [expanded] too, it opens in place and
/// [below] is what it opened.
class SettingsLine extends StatelessWidget {
  const SettingsLine({
    super.key,
    required this.title,
    this.note,
    this.noteTone,
    this.noteMark,
    this.noteLive = false,
    this.leading,
    this.state,
    this.control,
    this.wraps = false,
    this.below,
    this.onTap,
    this.expanded,
    this.quiet = false,
    this.semanticLabel,
  });

  final String title;
  final String? note;

  /// The note says how something went (red for a failure); null leaves it grey.
  final StatusTone? noteTone;

  /// A badge the note starts with, for a setting that still waits for a decision.
  final Widget? noteMark;

  /// The note changes with the choice at the end of the line: a screen reader says it anew.
  final bool noteLive;
  final Widget? leading;

  /// Where the setting stands: a [SettingsLineValue], a badge or a skeleton.
  final Widget? state;
  final Widget? control;

  /// The control is a button with words: where the line is too narrow for both, it goes under the note.
  final bool wraps;

  /// Under the line and part of it: steps to follow, a list of devices.
  final Widget? below;
  final VoidCallback? onTap;

  /// Whether a line that opens in place is open; null for one that leads to another page.
  final bool? expanded;

  /// The name steps back, for a line there is nothing left to do about.
  final bool quiet;
  final String? semanticLabel;

  /// Under this width a button goes below the words.
  static const double narrow = 460;

  @override
  Widget build(BuildContext context) {
    final line = HoverLit(
      enabled: onTap != null,
      builder: (context, lit) => LayoutBuilder(builder: (context, box) => _line(context, box.maxWidth, lit)),
    );
    final below = this.below;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (onTap == null)
          line
        else
          Semantics(
            expanded: expanded,
            child: Pressable(
              onTap: onTap,
              borderRadius: Radii.sm,
              motion: PressMotion.none,
              hoverTint: false,
              semanticLabel: semanticLabel,
              builder: (_, _) => line,
            ),
          ),
        ?below,
      ],
    );
  }

  Widget _line(BuildContext context, double width, bool lit) {
    final c = context.colors;
    final under = wraps && control != null && width < narrow;
    final arrow = switch (expanded) {
      _ when onTap == null => null,
      null => AppIcons.forward,
      true => AppIcons.chevronUp,
      false => AppIcons.chevronDown,
    };
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 60),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: Space.md)],
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: quiet
                        ? AppText.bodyMedium.copyWith(color: lit ? c.textLink : c.textSecondary)
                        : AppText.labelLarge.copyWith(color: lit ? c.textLink : c.textPrimary, height: 1.375),
                  ),
                  if (note != null)
                    Semantics(
                      liveRegion: noteLive,
                      child: Text.rich(
                        TextSpan(
                          children: [
                            if (noteMark != null)
                              WidgetSpan(alignment: PlaceholderAlignment.middle, child: Padding(padding: const EdgeInsetsDirectional.only(top: 2, end: Space.sm), child: noteMark)),
                            TextSpan(text: note),
                          ],
                        ),
                        style: AppText.bodySmall.copyWith(color: noteTone == null ? c.textSecondary : statusToneColors(c, noteTone!).$2),
                      ),
                    ),
                  if (under) Padding(padding: const EdgeInsets.only(top: 10, bottom: Space.xxs), child: control),
                ],
              ),
            ),
            if (state != null) ...[
              const SizedBox(width: Space.lg),
              // A long value takes no more than its share; the name keeps the rest.
              ConstrainedBox(constraints: BoxConstraints(maxWidth: width * 0.48), child: state),
            ],
            if (control != null && !under) ...[const SizedBox(width: Space.lg), control!],
            if (arrow != null) ...[const SizedBox(width: Space.sm), AppGlyphIcon(arrow, size: 20, color: c.iconSecondary)],
          ],
        ),
      ),
    );
  }
}

/// A value at the end of a [SettingsLine]: quiet words for a state that is in order, [strong] for a fact the page is about.
class SettingsLineValue extends StatelessWidget {
  const SettingsLineValue(this.text, {super.key, this.strong = false, this.ltr = false});

  final String text;
  final bool strong;

  /// Latin text and numbers (an id, a time zone).
  final bool ltr;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Text(
      text,
      textDirection: ltr ? TextDirection.ltr : null,
      textAlign: ltr ? TextAlign.left : TextAlign.end,
      style: strong ? AppText.labelLarge.copyWith(color: c.textPrimary, height: 1.375) : AppText.bodySmall.copyWith(color: c.textSecondary),
    );
  }
}

/// The choice at the end of a [SettingsLine]: the chosen one of a short list, with the rest in a menu under it. A choice is
/// made on the spot; while it is [busy] being saved the field waits.
class SettingsSelect<T> extends StatelessWidget {
  const SettingsSelect({super.key, required this.label, required this.options, required this.value, required this.onChanged, this.hint = 'לא נבחר', this.busy = false});

  /// What is chosen here, for a screen reader: the name of the line.
  final String label;
  final List<(String, T)> options;
  final T value;

  /// Null for a choice that cannot be changed.
  final ValueChanged<T>? onChanged;
  final String hint;
  final bool busy;

  /// Every field of a page is as wide as the others, whatever is chosen in it.
  static double widthOf(BuildContext context) => switch (MediaQuery.sizeOf(context).width) {
    < 1100 => 168,
    < Breakpoints.wide => 176,
    _ => 220,
  };

  @override
  Widget build(BuildContext context) {
    final shown = options.where((o) => o.$2 == value).firstOrNull?.$1;
    return SizedBox(
      width: widthOf(context),
      child: AppMenuButton(
        entries: [
          for (final (name, option) in options)
            AppMenuEntry(
              label: name,
              checked: option == value,
              onSelected: () {
                if (option != value) onChanged?.call(option);
              },
            ),
        ],
        builder: (context, toggle) => AppSelectField(
          semanticLabel: shown == null ? label : '$label, $shown',
          value: shown,
          hint: hint,
          enabled: onChanged != null && !busy,
          busy: busy,
          onTap: toggle,
        ),
      ),
    );
  }
}

/// The line at the top of a page about a connected service: the service's own mark, its name and whether it is connected,
/// what there is to say about that, and the one thing to do. In a narrow card the button goes under the words.
class SettingsConnectionLine extends StatelessWidget {
  const SettingsConnectionLine({super.key, required this.asset, required this.label, required this.title, required this.badge, this.note, this.action});

  final String asset;

  /// The service's name, for a screen reader.
  final String label;
  final String title;
  final Widget badge;
  final Widget? note;
  final Widget? action;

  /// Under this width the words and the button do not stand side by side.
  static const double _narrow = 460;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final narrow = box.maxWidth < _narrow;
      final c = context.colors;
      final name = Wrap(
        spacing: 10,
        runSpacing: Space.xxs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(title, style: AppText.labelLarge.copyWith(color: c.textPrimary, height: 1.375)),
          badge,
        ],
      );
      final words = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Space.xxs,
        children: [name, if (note != null) note!],
      );
      return ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Row(
          crossAxisAlignment: narrow ? CrossAxisAlignment.start : CrossAxisAlignment.center,
          children: [
            BrandTile(asset: asset, label: label, size: 48),
            const SizedBox(width: 14),
            Expanded(
              child: narrow && action != null
                  ? Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: Space.md, children: [words, action!])
                  : words,
            ),
            if (action != null && !narrow) ...[const SizedBox(width: Space.lg), action!],
          ],
        ),
      );
    },
  );
}

/// What a connection gives, as a list of checks.
class SettingsBenefits extends StatelessWidget {
  const SettingsBenefits(this.lines, {super.key});

  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        for (final line in lines)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(padding: const EdgeInsets.only(top: 2), child: AppGlyphIcon(AppIcons.check, size: 20, color: c.textSuccess)),
              const SizedBox(width: 10),
              Expanded(child: Text(line, style: AppText.bodyMedium.copyWith(color: c.textPrimary))),
            ],
          ),
      ],
    );
  }
}

/// A small thing to do at the end of a line, said as a link ("הסרה"): its last letter stands on the page's edge.
class SettingsLineAction extends StatelessWidget {
  const SettingsLineAction(this.label, {super.key, required this.onPressed, this.busy = false});

  final String label;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) => Transform.translate(
    // The room a small button keeps around its words.
    offset: Offset(busy ? 0 : (Directionality.of(context) == TextDirection.rtl ? -14 : 14), 0),
    child: AppButton(label: label, style: AppButtonStyle.tertiary, size: AppButtonSize.small, loading: busy, onPressed: onPressed),
  );
}

/// Under a long list of lines: opens the rest of it, or closes it back to the latest. Its sign stands on the page's edge.
class SettingsMoreButton extends StatelessWidget {
  const SettingsMoreButton({super.key, required this.label, required this.open, required this.onPressed});

  final String label;
  final bool open;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: Offset(Directionality.of(context) == TextDirection.rtl ? 14 : -14, 0),
    child: AppButton(
      label: label,
      style: AppButtonStyle.tertiary,
      size: AppButtonSize.small,
      icon: open ? AppIcons.chevronUp : AppIcons.chevronDown,
      onPressed: onPressed,
    ),
  );
}

/// The place of a [SettingsLine] (or, with [mark], of a [SettingsConnectionLine]) whose content is still loading. What is
/// known before the answer, the [title], stands there already.
class SettingsLineSkeleton extends StatelessWidget {
  const SettingsLineSkeleton({super.key, this.title, this.titleWidth = 130, this.note, this.mark, this.end = const AppSkeleton(width: 90, height: 14)});

  final String? title;
  final double titleWidth;

  /// The width of the grey note under the name; null for a line without one.
  final double? note;

  /// What stands before the name: an avatar, a radio, a brand mark.
  final Widget? mark;
  final Widget? end;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(minHeight: mark == null ? 60 : 64),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          if (mark != null) ...[mark!, const SizedBox(width: Space.md)],
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Space.sm,
              children: [
                if (title != null)
                  Text(title!, style: AppText.labelLarge.copyWith(color: context.colors.textPrimary, height: 1.375))
                else
                  AppSkeleton(width: titleWidth, height: 14),
                if (note != null) AppSkeleton(width: note, height: 12),
              ],
            ),
          ),
          if (end != null) ...[const SizedBox(width: Space.lg), end!],
        ],
      ),
    ),
  );
}
