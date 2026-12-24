import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_phone.dart';
import 'app_desk.dart';
import 'app_glyph.dart';
import 'app_icons.dart';
import 'app_list.dart' show HoverLit;
import 'pressable.dart';

/// Words that open something else in the app (a customer, a project, a conversation, a day in the calendar).
///
/// They read as a link: the link colour, a line under them when the mouse is over or the keyboard is on them, the hand
/// cursor, and "link" to a screen reader. Sits in a table cell, a heading or a line of details. Without [onTap] (the
/// thing it would open is gone) the words stay as plain text.
class AppLinkText extends StatefulWidget {
  const AppLinkText(this.text, {super.key, required this.onTap, this.style, this.icon, this.maxLines = 1, this.semanticLabel});

  final String text;
  final VoidCallback? onTap;

  /// The size and weight of the words; the colour is the link's. Defaults to the body text of a table cell.
  final TextStyle? style;

  /// A small glyph before the words, for a link that stands alone (the customer's name under a title).
  final AppGlyph? icon;
  final int maxLines;

  /// What a screen reader says when the words alone do not say where the link leads ("the customer card of Dana Levi").
  final String? semanticLabel;

  @override
  State<AppLinkText> createState() => _AppLinkTextState();
}

class _AppLinkTextState extends State<AppLinkText> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final base = widget.style ?? AppText.labelMedium;
    final onTap = widget.onTap;
    if (onTap == null) {
      return Text(widget.text, maxLines: widget.maxLines, overflow: TextOverflow.ellipsis, style: base.copyWith(color: c.textPrimary));
    }
    final icon = widget.icon;
    Widget words(bool lit) => Text(
      widget.text,
      maxLines: widget.maxLines,
      overflow: TextOverflow.ellipsis,
      style: base.copyWith(
        color: c.textLink,
        decoration: lit ? TextDecoration.underline : TextDecoration.none,
        decorationColor: c.textLink,
      ),
    );
    return Semantics(
      link: true,
      label: widget.semanticLabel ?? widget.text,
      excludeSemantics: true,
      onTap: onTap,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => onTap()),
          // What Enter sends in a browser.
          ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(onInvoke: (_) => onTap()),
        },
        // The line follows the mouse itself: the detector's own hover report stops after a touch on a touch screen.
        child: HoverLit(
          builder: (_, over) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: icon == null
                ? words(over || _focused)
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppGlyphIcon(icon, size: 16, color: c.iconSecondary),
                      const SizedBox(width: 6),
                      Flexible(child: words(over || _focused)),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// One thing related to what is on screen, as a row that opens it: a glyph, what it is ("the conversation"), the thing
/// itself in the link colour ("Dana Levi") and, when there is more to say, a second line. Rows stand in an [AppLinkList].
///
/// With [value] alone it is a single line ("Open the conversation"). On a computer's card the row has no frame and no
/// padding of its own, and [value] is a title in the text's own colour that takes the link colour under the mouse.
class AppLinkRow extends StatelessWidget {
  const AppLinkRow({super.key, required this.icon, required this.value, required this.onTap, this.label, this.detail, this.leading, this.showDivider = true});

  final AppGlyph icon;

  /// What kind of thing this is, in small words above [value].
  final String? label;

  /// The thing itself, in the link colour.
  final String value;

  /// A second line: when, how much, what state.
  final String? detail;

  /// In place of the glyph, for a person: their avatar.
  final Widget? leading;
  final VoidCallback? onTap;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final enabled = onTap != null;
    if (context.onCard) return _DeskLinkRow(this);
    final flat = context.onPhone && !phoneGroupsRaised;
    return Pressable(
      onTap: onTap,
      borderRadius: Radii.none,
      motion: PressMotion.none,
      isButton: false,
      builder: (_, pressed) => Semantics(
        link: enabled,
        child: Container(
          constraints: BoxConstraints(minHeight: label == null && detail == null ? 48 : 56),
          padding: EdgeInsets.symmetric(horizontal: flat ? 0 : Space.lg),
          decoration: BoxDecoration(
            color: pressed ? c.bgSubtle : null,
            border: showDivider ? Border(bottom: BorderSide(color: c.borderDefault)) : null,
          ),
          child: Row(
            children: [
              if (flat && leading == null) AppGlyphIcon(icon, size: 26, color: c.iconPrimary) else leading ??
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: c.bgAccentSubtle, shape: BoxShape.circle),
                    child: AppGlyphIcon(icon, size: 20, color: c.iconPrimary),
                  ),
              const SizedBox(width: Space.md),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: Space.sm),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (label != null) Text(label!, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.meta.copyWith(color: c.textSecondary)),
                      Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: (flat ? AppText.labelLarge : AppText.labelMedium).copyWith(color: enabled && !flat ? c.textLink : c.textPrimary)),
                      if (detail != null) Text(detail!, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.meta.copyWith(color: c.textSecondary)),
                    ],
                  ),
                ),
              ),
              if (enabled) ...[const SizedBox(width: Space.sm), AppGlyphIcon(AppIcons.forward, size: 20, color: c.iconSecondary)],
            ],
          ),
        ),
      ),
    );
  }
}

class _DeskLinkRow extends StatelessWidget {
  const _DeskLinkRow(this.row);
  final AppLinkRow row;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final r = row;
    final enabled = r.onTap != null;
    Text small(String s) => Text(s, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.under.copyWith(color: c.textSecondary));
    return HoverLit(
      enabled: enabled,
      builder: (context, lit) => Pressable(
        onTap: r.onTap,
        borderRadius: Radii.sm,
        motion: PressMotion.none,
        isButton: false,
        hoverTint: false,
        builder: (_, _) => Semantics(
          link: enabled,
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(vertical: Space.sm),
            decoration: r.showDivider ? BoxDecoration(border: Border(bottom: BorderSide(color: c.borderHair))) : null,
            child: Row(
              children: [
                r.leading ??
                    Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: c.bgAccentSubtle, borderRadius: Radii.circular(Radii.md)),
                      child: AppGlyphIcon(r.icon, size: 20, color: c.iconPrimary),
                    ),
                const SizedBox(width: Space.md),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (r.label != null) small(r.label!),
                      Text(
                        r.value,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.labelMedium.copyWith(color: lit ? c.textLink : c.textPrimary),
                      ),
                      if (r.detail != null) small(r.detail!),
                    ],
                  ),
                ),
                if (enabled) ...[const SizedBox(width: Space.sm), AppGlyphIcon(AppIcons.forward, size: 18, color: c.iconSecondary)],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The rows of everything related to a record, in one bordered surface (on a card, straight on it). The last row loses its line. Given a wide place
/// (under a table instead of beside it) the rows stand in two surfaces side by side, the first half at the start.
class AppLinkList extends StatelessWidget {
  const AppLinkList({super.key, required this.rows});

  final List<AppLinkRow> rows;

  /// From this width two columns of rows still have room for their words.
  static const double _twoColumnsFrom = 560;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      if (box.maxWidth < _twoColumnsFrom || rows.length < 3) return _surface(context, rows);
      final half = (rows.length + 1) ~/ 2;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _surface(context, rows.sublist(0, half))),
          const SizedBox(width: Space.lg),
          Expanded(child: _surface(context, rows.sublist(half))),
        ],
      );
    },
  );

  static Widget _surface(BuildContext context, List<AppLinkRow> rows) {
    final c = context.colors;
    final card = context.onCard || (context.onPhone && !phoneGroupsRaised);
    return Container(
      decoration: card ? null : BoxDecoration(color: c.bgSurface, borderRadius: Radii.circular(Radii.md), border: Border.all(color: c.borderDefault)),
      clipBehavior: card ? Clip.none : Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, r) in rows.indexed)
            i < rows.length - 1 || !r.showDivider
                ? r
                : AppLinkRow(icon: r.icon, value: r.value, onTap: r.onTap, label: r.label, detail: r.detail, leading: r.leading, showDivider: false),
        ],
      ),
    );
  }
}
