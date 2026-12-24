import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_phone.dart';
import 'app_feedback.dart' show AppEmptyState;
import 'app_glyph.dart';
import 'motion/page_arrival.dart';

/// Where a widget stands in the computer's card look: straight on a page's pale ground, or on a white card. [none] is
/// everywhere else (a phone, the sign-in, the setup), where the shared widgets keep their own look.
enum Desk {
  none,
  page,
  card;

  static Desk of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<DeskScope>()?.desk ?? none;
}

/// Says to everything under it where it stands ([Desk]). The computer's frame says [Desk.page]; every card, pane and
/// dialog in it says [Desk.card].
class DeskScope extends InheritedWidget {
  const DeskScope({super.key, required this.desk, required super.child});

  final Desk desk;

  /// [child] on a card when the page is in the card look, and as it is otherwise. For what opens over the page (a dialog).
  static Widget card(BuildContext context, {required Widget child}) => context.onDesk ? DeskScope(desk: Desk.card, child: child) : child;

  @override
  bool updateShouldNotify(DeskScope old) => old.desk != desk;
}

extension DeskContext on BuildContext {
  /// In the computer's card look, on the page or on a card.
  bool get onDesk => Desk.of(this) != Desk.none;
  bool get onCard => Desk.of(this) == Desk.card;

  /// The ground of a page or of a part of one: nothing on a card, which has its own.
  Color get ground => onCard ? Colors.transparent : colors.bgCanvas;

  /// Something set into the surface it stands on (a tile, a search field): the page's own colour on a card.
  Color get inset => onCard ? colors.bgCanvas : colors.bgSubtle;
}

/// The measures of the card look.
abstract final class DeskSizes {
  /// Between two cards.
  static const double gap = 20;

  /// From a card's edge to what it holds.
  static const double edge = 20;

  /// The first line of a page or a pane: its name and its actions.
  static const double titleHeight = 52;
  static const double paneTitleHeight = 40;

  /// The reading column of a form in a wide pane.
  static const double column = 760;

  /// From this width a window is large: more air beside the menu, and a wider list.
  static const double large = 1700;

  /// Around the cards of a page; the menu's side is the wider one.
  static EdgeInsetsDirectional page(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return EdgeInsetsDirectional.fromSTEB(width >= large ? 44 : width < Breakpoints.wide ? 24 : 32, 28, width >= large ? 28 : 20, 28);
  }

  /// The list beside a detail. [roomy] is for rows that carry more than a name and a line.
  static double list(BuildContext context, {bool roomy = false}) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < Breakpoints.wide) return 340;
    if (width >= large) return roomy ? 520 : 440;
    return roomy ? 460 : 400;
  }
}

abstract final class DeskShadows {
  /// Under a card: a hairline ring and a soft low shadow. In the dark a shadow says nothing, and the ring is enough.
  static List<BoxShadow> card(BuildContext context) => _with(context, const BoxShadow(color: Color(0x400A1F4D), offset: Offset(0, 6), blurRadius: 16, spreadRadius: -10));

  /// Under what floats over the page: a menu, a picker.
  static List<BoxShadow> float(BuildContext context) => _with(context, const BoxShadow(color: Color(0x660A1F4D), offset: Offset(0, 24), blurRadius: 60, spreadRadius: -20), evenDark: true);

  static List<BoxShadow> _with(BuildContext context, BoxShadow shadow, {bool evenDark = false}) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return [
      BoxShadow(color: dark ? c.borderDefault : c.borderHair, spreadRadius: 1),
      if (!dark) shadow else if (evenDark) const BoxShadow(color: Color(0xCC000000), offset: Offset(0, 24), blurRadius: 60, spreadRadius: -16),
    ];
  }
}

/// A white card on the page's pale ground. It holds rows, text and tiles, never another card.
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.padding = const EdgeInsets.symmetric(horizontal: DeskSizes.edge, vertical: 18), this.radius = Radii.card});

  /// A card whose rows and tables run to its edges: they bring their own padding.
  const AppCard.flush({super.key, required this.child, this.radius = Radii.card}) : padding = EdgeInsets.zero;

  /// One of a pair that fills the page's height.
  const AppCard.pane({super.key, required this.child}) : padding = EdgeInsets.zero, radius = Radii.pane;

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) => ArrivingPart(
    child: DecoratedBox(
      decoration: BoxDecoration(color: context.colors.bgSurface, borderRadius: Radii.circular(radius), boxShadow: DeskShadows.card(context)),
      child: ClipRRect(
        borderRadius: Radii.circular(radius),
        child: Material(
          type: MaterialType.transparency,
          child: DeskScope(
            desk: Desk.card,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    ),
  );
}

/// The room around a page's cards on a computer. On a phone, and for a page that stands on a card beside a list, it is only
/// its [child].
class DeskPage extends StatelessWidget {
  const DeskPage({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Desk.of(context) == Desk.page ? Padding(padding: DeskSizes.page(context), child: child) : child;
}

/// The name of a page or of a pane, a line under it, and what can be done there at the far end.
class DeskTitle extends StatelessWidget {
  const DeskTitle({super.key, required this.title, this.subtitle, this.leading, this.subtitleLines = 1, this.beside = const [], this.actions = const []});

  final String title;

  /// One quiet line under the name.
  final String? subtitle;

  /// Lines the subtitle may take; more for a sentence that says what the page is.
  final int subtitleLines;

  /// Before the name: the way back.
  final Widget? leading;

  /// Right after the name: a badge, the page's filters.
  final List<Widget> beside;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final card = context.onCard;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: card ? DeskSizes.paneTitleHeight : DeskSizes.titleHeight),
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: Space.sm)],
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: (card ? AppText.titleLarge : AppText.titleLarge.copyWith(fontSize: 28, height: 36 / 28)).copyWith(color: c.textBrand),
                        ),
                      ),
                      if (subtitle != null) Text(subtitle!, maxLines: subtitleLines, overflow: TextOverflow.ellipsis, style: context.under.copyWith(color: c.textSecondary)),
                    ],
                  ),
                ),
                for (final w in beside) ...[const SizedBox(width: Space.lg), w],
              ],
            ),
          ),
          for (final (i, a) in actions.indexed) ...[SizedBox(width: i == 0 ? Space.lg : 10), a],
        ],
      ),
    );
  }
}

/// A list beside what it opened, each on a card of its own that fills the page's height.
class DeskPair extends StatelessWidget {
  const DeskPair({super.key, required this.list, required this.detail, this.roomy = false, this.listWidth});

  final Widget list;
  final Widget detail;

  /// The list's rows carry more than a name and a line.
  final bool roomy;

  /// Instead of the usual width.
  final double? listWidth;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SizedBox(
        width: listWidth ?? DeskSizes.list(context, roomy: roomy),
        child: AppCard.pane(child: list),
      ),
      const SizedBox(width: DeskSizes.gap),
      Expanded(child: AppCard.pane(child: detail)),
    ],
  );
}

/// What the detail's card says while nothing is open beside the list.
class DeskNothingOpen extends StatelessWidget {
  const DeskNothingOpen({super.key, required this.icon, required this.text, this.description = ''});

  final AppGlyph icon;
  final String text;
  final String description;

  @override
  Widget build(BuildContext context) => Center(child: AppEmptyState(icon: icon, title: text, description: description));
}
