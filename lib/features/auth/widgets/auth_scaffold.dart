import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import 'status_icon.dart';

/// The page every auth screen shares: ink hangs from the top with the logo in it and takes whatever height the page
/// does not need, and the words and the buttons sit together at the bottom, where the thumb is. The title starts
/// between the two long drips of the ink ([InkCurtainEdge]). A wide window has the same page with a narrow column.
///
/// How it looks follows [DisplayLook.signIn]: the ink hangs still ([InkLook.regular]), lives ([LivingCurtain]; in the
/// lively look it also pours over the screen when signing in, see [InkPour]), or is not there at all and the page is
/// the plain one from before the ink.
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

  bool get isStatus => status != null && statusIcon != null;

  /// The part of the page under the ink, in every look that has ink; its lower edge is the ink's.
  @visibleForTesting
  static const ink = ValueKey('sign-in ink');

  @override
  Widget build(BuildContext context) {
    final look = DisplayScope.of(context).signIn;
    return SignInMotion(
      child: Builder(
        builder: (context) => Scaffold(
          backgroundColor: context.colors.bgCanvas,
          body: !look.hasInk
              ? _PlainPage(this)
              : look.flows && !MediaQuery.disableAnimationsOf(context)
              ? _LivingPage(this, lively: look == InkLook.lively, key: ValueKey(look))
              : _InkLayout(this),
        ),
      ),
    );
  }
}

/// The page under a curtain of ink. The curtain itself is drawn here when it hangs still; a living one is painted
/// behind the whole page ([behind]) and asks the keys where things ended up.
class _InkLayout extends StatelessWidget {
  const _InkLayout(this.page, {this.behind, this.inkKey, this.logoKey, this.buttonKey});

  final AuthScaffold page;
  final Widget? behind;
  final Key? inkKey;
  final Key? logoKey;
  final Key? buttonKey;

  /// The least ink a page shows, however much it has to say (the page scrolls before the ink gets smaller).
  static const _leastInk = 190.0;

  @override
  Widget build(BuildContext context) {
    final colors = inkCurtainColors(context);
    final inset = MediaQuery.paddingOf(context);
    final still = behind == null;
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= Breakpoints.desktop;
        // The blot around the logo is wider than the logo's own box, so this is the box of about half the ink's width.
        final logo = (box.maxHeight * 0.18).clamp(88.0, 170.0);
        final column = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              key: AuthScaffold.ink,
              child: ConstrainedBox(
                key: inkKey,
                constraints: const BoxConstraints(minHeight: _leastInk),
                child: ColoredBox(
                  color: still ? colors.ink : Colors.transparent,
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
                              child: still
                                  ? LogoMark(height: logo, color: colors.logo, inked: true)
                                  : SizedBox.fromSize(key: logoKey, size: LogoMark.sizeFor(logo)),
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
                if (still) Positioned(top: -1, left: 0, right: 0, child: InkCurtainEdge(ink: colors.ink, splash: colors.splash)),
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
        );
        return CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: still ? column : Stack(fit: StackFit.passthrough, children: [Positioned.fill(child: behind!), column]),
            ),
          ],
        );
      },
    );
  }

  Widget _content(BuildContext context, bool wide) {
    final c = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (page.isStatus) ...[
          Center(child: StatusIcon(icon: page.statusIcon!, tone: page.status!)),
          const SizedBox(height: Space.lg),
        ],
        // Clear of the long drips at the sides, so the title sits between them.
        Padding(
          padding: EdgeInsets.symmetric(horizontal: wide ? 0 : InkCurtainEdge.sideClear - Space.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Space.sm,
            children: [
              Text(page.title, textAlign: TextAlign.center, style: AppText.displayLarge.copyWith(color: c.textPrimary)),
              if (page.subtitle.isNotEmpty) Text(
                page.subtitle,
                textAlign: TextAlign.center,
                style: (wide ? AppText.bodyLarge : AppText.under).copyWith(color: c.textSecondary),
              ),
            ],
          ),
        ),
        for (final field in page.fields) ...[const SizedBox(height: Space.lg), field],
        if (page.actions.isNotEmpty) const SizedBox(height: Space.xl),
        for (final (i, action) in page.actions.indexed) ...[
          if (i > 0) const SizedBox(height: Space.md),
          i == 0 ? KeyedSubtree(key: buttonKey, child: action) : action,
        ],
      ],
    );
  }
}

/// The page under ink that moves: it breathes, drips and answers a finger, and stands ready to pour ([InkPour]).
class _LivingPage extends StatefulWidget {
  const _LivingPage(this.page, {super.key, required this.lively});

  final AuthScaffold page;
  final bool lively;

  @override
  State<_LivingPage> createState() => _LivingPageState();
}

class _LivingPageState extends State<_LivingPage> with SingleTickerProviderStateMixin {
  // Where nothing moves for now (an example that waits for its turn) it has to look right as it stands.
  late final LivingCurtain _curtain = LivingCurtain(lively: widget.lively, arrived: !TickerMode.valuesOf(context).enabled);
  late final _clock = InkClock(this, _step);
  final _ground = GlobalKey(), _ink = GlobalKey(), _logo = GlobalKey(), _button = GlobalKey();
  InkPourState? _pour;

  @override
  void initState() {
    super.initState();
    _clock.wake();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _pour = InkPour.maybeOf(context)?..offer(_curtain, () => _ground.currentContext?.findRenderObject() as RenderBox?);
  }

  @override
  void dispose() {
    _pour?.withdraw(_curtain);
    _clock.dispose();
    super.dispose();
  }

  /// Tells the curtain where the page put things.
  bool _place() {
    final ground = _ground.currentContext?.findRenderObject();
    if (ground is! RenderBox || !ground.hasSize) return false;
    Rect? box(GlobalKey key) {
      final at = key.currentContext?.findRenderObject();
      return at is RenderBox && at.hasSize ? MatrixUtils.transformRect(at.getTransformTo(ground), Offset.zero & at.size) : null;
    }

    final ink = box(_ink), logo = box(_logo), button = box(_button);
    if (ink == null || logo == null) return false;
    _curtain.place(width: ground.size.width, edge: ink.bottom, logo: logo, button: (button?.height ?? 0) >= 40 ? button : null);
    return true;
  }

  bool _step(double dt) => !_place() || _curtain.step(dt);

  void _touch(void Function(Offset) tell, Offset global) {
    final ground = _ground.currentContext?.findRenderObject();
    if (ground is! RenderBox) return;
    tell(ground.globalToLocal(global));
    _clock.wake();
  }

  @override
  Widget build(BuildContext context) {
    final colors = inkCurtainColors(context);
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (e) => _touch(_curtain.touch, e.position),
      onPointerMove: (e) => _touch(_curtain.drag, e.position),
      child: _InkLayout(
        widget.page,
        inkKey: _ink,
        logoKey: _logo,
        buttonKey: _button,
        behind: ExcludeSemantics(
          child: RepaintBoundary(
            child: CustomPaint(
              key: _ground,
              painter: _CurtainPainter(_curtain, _clock, _place, (
                ink: colors.ink,
                splash: colors.splash,
                logo: colors.logo,
                logoSplash: AppGlyphIcon.splashFor(colors.logo),
              )),
            ),
          ),
        ),
      ),
    );
  }
}

class _CurtainPainter extends CustomPainter {
  _CurtainPainter(this.curtain, Listenable clock, this.place, this.colors) : super(repaint: clock);

  final LivingCurtain curtain;
  final bool Function() place;
  final InkCurtainColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    // The first frame is painted before the clock ran, and a resting curtain has to follow a page that changed.
    place();
    curtain.paint(canvas, size, colors);
  }

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_CurtainPainter old) => true;
}

/// The page from before the ink: the mark, the words and the buttons on the plain ground. On a wide window the form sits
/// beside a brand panel; a status page centres its content.
class _PlainPage extends StatelessWidget {
  const _PlainPage(this.page);

  final AuthScaffold page;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => box.maxWidth >= Breakpoints.desktop ? _wide(context) : SafeArea(child: _phone(context)),
  );

  Widget _header(BuildContext context, {required bool wide}) {
    final c = context.colors;
    final align = page.isStatus ? TextAlign.center : TextAlign.start;
    return Column(
      crossAxisAlignment: page.isStatus ? CrossAxisAlignment.center : CrossAxisAlignment.stretch,
      spacing: Space.sm,
      children: [
        Text(page.title, textAlign: align, style: (wide ? AppText.displayLarge : AppText.titleLarge).copyWith(color: c.textPrimary)),
        if (page.subtitle.isNotEmpty) Text(page.subtitle, textAlign: align, style: (wide ? AppText.bodyLarge : AppText.bodyMedium).copyWith(color: c.textSecondary)),
      ],
    );
  }

  Widget _stacked(double spacing, List<Widget> children) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: spacing, children: children);

  Widget _phone(BuildContext context) => CustomScrollView(
    slivers: [
      SliverFillRemaining(
        hasScrollBody: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.xl, Space.xxl, Space.xl, Space.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Align(alignment: AlignmentDirectional.centerStart, child: LogoMark(height: 56, inked: false)),
              if (page.isStatus) ...[
                const Spacer(),
                Center(child: StatusIcon(icon: page.statusIcon!, tone: page.status!)),
                const SizedBox(height: Space.xl),
                _header(context, wide: false),
                const Spacer(),
                if (page.fields.isNotEmpty) ...[_stacked(Space.lg, page.fields), const SizedBox(height: Space.xl)],
              ] else ...[
                const SizedBox(height: Space.xl),
                _header(context, wide: false),
                const SizedBox(height: Space.xl),
                if (page.fields.isNotEmpty) ...[_stacked(Space.lg, page.fields), const SizedBox(height: Space.xl)],
              ],
              _stacked(Space.md, page.actions),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _wide(BuildContext context) => Row(
    children: [
      Expanded(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: Space.xxl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: _stacked(Space.xl, [
                if (page.isStatus) Center(child: StatusIcon(icon: page.statusIcon!, tone: page.status!)),
                _header(context, wide: true),
                if (page.fields.isNotEmpty) _stacked(Space.lg, page.fields),
                _stacked(Space.md, page.actions),
              ]),
            ),
          ),
        ),
      ),
      const BrandPanel(),
    ],
  );
}
