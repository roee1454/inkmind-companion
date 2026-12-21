import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import 'status_icon.dart';

/// The page every auth screen shares: ink hangs from the top with the logo in it and takes whatever height the page
/// does not need, and the words and the buttons sit together at the bottom, where the thumb is. The title starts
/// between the two long drips of the ink ([InkCurtainEdge]). A wide window has the same page with a narrow column.
///
/// A status page (an invitation that ran out, no connection) has a round icon above the title.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    this.fields = const [],
    this.actions = const [],
    this.status,
    this.statusIcon,
  });

  final String title;
  final String subtitle;

  /// What sits between the words and the buttons, full width: a banner, the invitation's details, a field.
  final List<Widget> fields;

  /// Buttons, primary first, full width.
  final List<Widget> actions;

  /// Makes this a status page: the icon above the title.
  final StatusIconTone? status;
  final AppGlyph? statusIcon;

  /// The least ink a page shows, however much it has to say (the page scrolls before the ink gets smaller).
  static const _leastInk = 190.0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final colors = inkCurtainColors(context);
    final inset = MediaQuery.paddingOf(context);
    return Scaffold(
      backgroundColor: c.bgCanvas,
      body: LayoutBuilder(
        builder: (context, box) {
          final wide = box.maxWidth >= Breakpoints.desktop;
          // The blot around the logo is wider than the logo's own box, so this is the box of about half the ink's width.
          final logo = (box.maxHeight * 0.18).clamp(88.0, 170.0);
          return CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: _leastInk),
                        child: ColoredBox(
                          color: colors.ink,
                          // A stack, so the logo gives way when the page has a lot to say instead of asking for room.
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: Padding(
                                  padding: EdgeInsets.only(top: inset.top + Space.xl, bottom: Space.md),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    // Room for the blot and the paint around the logo's box, and the drips under it.
                                    child: Padding(
                                      padding: EdgeInsets.fromLTRB(logo * 0.16, logo * 0.16, logo * 0.16, logo * LogoMark.spillBelow),
                                      child: LogoMark(height: logo, color: colors.logo),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(top: -1, left: 0, right: 0, child: InkCurtainEdge(ink: colors.ink, splash: colors.splash)),
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            Space.xl + inset.left,
                            wide ? 92 : InkCurtainEdge.textTop,
                            Space.xl + inset.right,
                            (wide ? Space.xxxl : Space.xl) + inset.bottom,
                          ),
                          child: Center(
                            child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 380), child: _content(context, wide)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _content(BuildContext context, bool wide) {
    final c = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (status != null && statusIcon != null) ...[
          Center(child: StatusIcon(icon: statusIcon!, tone: status!)),
          const SizedBox(height: Space.lg),
        ],
        // Clear of the long drips at the sides, so the title sits between them.
        Padding(
          padding: EdgeInsets.symmetric(horizontal: wide ? 0 : InkCurtainEdge.sideClear - Space.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Space.sm,
            children: [
              Text(title, textAlign: TextAlign.center, style: AppText.displayLarge.copyWith(color: c.textPrimary)),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: (wide ? AppText.bodyLarge : AppText.bodyMedium).copyWith(color: c.textSecondary),
              ),
            ],
          ),
        ),
        for (final field in fields) ...[const SizedBox(height: Space.lg), field],
        if (actions.isNotEmpty) const SizedBox(height: Space.xl),
        for (final (i, action) in actions.indexed) ...[if (i > 0) const SizedBox(height: Space.md), action],
      ],
    );
  }
}
