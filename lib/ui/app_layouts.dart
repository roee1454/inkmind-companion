import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_desk.dart';
import 'app_glyph.dart';

/// A list beside the item it opened, for computers: two cards that fill the page, the list in a fixed width at the start
/// edge and the item in the rest. With nothing open the item's card says what to do, under an icon. The open item's text
/// can be selected with the mouse.
class MasterDetail extends StatelessWidget {
  const MasterDetail({
    super.key,
    required this.list,
    required this.detail,
    required this.emptyIcon,
    required this.emptyText,
    this.emptyDescription = '',
    this.roomy = false,
  });

  final Widget list;

  /// The open item; null shows [emptyText].
  final Widget? detail;
  final AppGlyph emptyIcon;
  final String emptyText;

  /// A quiet line under [emptyText].
  final String emptyDescription;

  /// The list's rows carry more than a name and a line, and get a wider card ([DeskSizes.list]).
  final bool roomy;

  @override
  Widget build(BuildContext context) => Padding(
    padding: DeskSizes.page(context),
    child: DeskPair(
      roomy: roomy,
      list: list,
      // With a mouse, the open item's text can be selected and copied (a phone number, an address, a note).
      detail: detail == null ? DeskNothingOpen(icon: emptyIcon, text: emptyText, description: emptyDescription) : SelectionArea(child: detail!),
    ),
  );
}

/// The scrolling body of an item's page. Narrow, it is one column of [primary] then [secondary], at most [narrowMaxWidth]
/// wide and centred. From [twoColumnsFrom] wide the two lists stand side by side ([primary] at the start edge), so
/// a big screen shows the whole item without a long scroll. The two columns are equally wide.
class AdaptiveColumns extends StatelessWidget {
  const AdaptiveColumns({
    super.key,
    required this.primary,
    this.secondary = const [],
    this.header = const [],
    this.padding = const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, Space.xl),
    this.narrowMaxWidth = 720,
    this.twoColumnsFrom = 760,
    this.wideMaxWidth = 1240,
    this.gap = 0,
  });

  final List<Widget> primary;
  final List<Widget> secondary;

  /// Spans both columns, above them (a record's name and actions). In one column it simply comes first.
  final List<Widget> header;
  final EdgeInsets padding;
  final double narrowMaxWidth;
  final double twoColumnsFrom;
  final double wideMaxWidth;

  /// Space between [primary] and [secondary] when they stand in one column. Side by side both columns start at the top, so
  /// [secondary] must not begin with a gap of its own.
  final double gap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      const physics = AlwaysScrollableScrollPhysics();
      if (secondary.isEmpty || box.maxWidth < twoColumnsFrom) {
        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: narrowMaxWidth),
            child: ListView(physics: physics, padding: padding, children: [...header, ...primary, if (gap > 0 && secondary.isNotEmpty) SizedBox(height: gap), ...secondary]),
          ),
        );
      }
      return SingleChildScrollView(
        physics: physics,
        padding: padding.copyWith(left: Space.xl, right: Space.xl),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: wideMaxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ...header,
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: primary)),
                    const SizedBox(width: Space.xl),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: secondary)),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
