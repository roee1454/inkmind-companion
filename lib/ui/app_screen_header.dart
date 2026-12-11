import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// The top of a list screen: the title with one line under it that says where things stand, the screen's actions at the
/// far end, and the tabs (if any) right under them, all on one surface that runs up under the status bar. One surface, not a
/// title band over a tab strip, so the top reads as one bar and the list starts at its single hairline.
class AppScreenTop extends StatelessWidget {
  const AppScreenTop({
    super.key,
    required this.title,
    this.summary,
    this.actions = const [],
    this.notice,
    this.tabs,
    this.maxWidth,
  });

  final String title;

  /// One line of state under the title ("3 unread", "9 open of 16"). Left out until the data is there.
  final String? summary;

  /// Icon buttons or a text button, at the end of the title row.
  final List<Widget> actions;

  /// A bar above the title for a state of the whole screen (offline).
  final Widget? notice;

  /// Usually an [AppTabs]; it brings its own hairline.
  final Widget? tabs;

  /// Keeps the content of the bar to a column on a wide window; the surface itself stays edge to edge.
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget bar = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ?notice,
        SizedBox(
          height: 72,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: Space.lg, end: Space.sm),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.titleLarge.copyWith(color: c.textPrimary)),
                      if (summary != null && summary!.isNotEmpty) Text(summary!, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bodySmall.copyWith(color: c.textSecondary, height: 1.3)),
                    ],
                  ),
                ),
                ...actions,
              ],
            ),
          ),
        ),
        ?tabs,
      ],
    );
    if (maxWidth != null) {
      bar = Center(
        child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth!), child: bar),
      );
    }
    return ColoredBox(
      color: c.bgSurface,
      child: SafeArea(bottom: false, child: bar),
    );
  }
}
