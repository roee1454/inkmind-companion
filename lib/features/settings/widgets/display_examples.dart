import 'package:material_ui/material_ui.dart';

import '../../../core/routing/route_guard.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../auth/widgets/auth_scaffold.dart';
import '../../chats/logic/chat_format.dart' show initialsOf;
import '../../shell/destinations.dart';
import 'example_stage.dart';

/// The examples on the display page: the app's real components, small, in the look each choice gives.

/// The app's own tabs of the bottom bar, as the shell shows them.
final _navItems = [
  for (final d in tabDestinations) AppNavItem(icon: d.icon, label: d.label),
  const AppNavItem(icon: AppIcons.more, label: 'עוד'),
];

/// The bottom navigation of a phone, tapped from one item to the next. A phone's on a computer too, whose own one stands
/// beside the page and changes at once.
class NavigationExample extends StatelessWidget {
  const NavigationExample({super.key, required this.id, required this.look, required this.width, required this.quiet});

  final Object id;
  final DisplayLook look;
  final double width;
  final bool quiet;

  @override
  Widget build(BuildContext context) => ExampleStage(
    id: id,
    look: look,
    width: width,
    minWidth: 360,
    height: 108,
    quiet: quiet,
    length: 5.2,
    script: [
      for (final (at, item) in const [(0.5, 2), (1.7, 1), (2.9, 3), (4.1, 0)])
        ExampleTouch(at, (stage) => Offset(stage.size.width * (1 - (item + 0.5) / _navItems.length), stage.size.height - 45)),
    ],
    builder: (_, _) => const DeskScope(desk: Desk.none, child: Align(alignment: Alignment.bottomCenter, child: _LiveNav())),
  );
}

class _LiveNav extends StatefulWidget {
  const _LiveNav();

  @override
  State<_LiveNav> createState() => _LiveNavState();
}

class _LiveNavState extends State<_LiveNav> {
  int _index = 0;

  @override
  Widget build(BuildContext context) => AppBottomNav(items: _navItems, index: _index, onChanged: (i) => setState(() => _index = i));
}

/// Icons everyone knows from the app, side by side.
class IconsExample extends StatelessWidget {
  const IconsExample({super.key, required this.look, required this.width});

  final DisplayLook look;
  final double width;

  static const _icons = [AppIcons.chat, AppIcons.calendar, AppIcons.folder, AppIcons.users, AppIcons.wallet, AppIcons.bell];

  @override
  Widget build(BuildContext context) => DisplayScope(
    look: look,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.lg, horizontal: Space.md),
      child: Column(
        spacing: Space.lg,
        children: [
          for (final row in width >= 300 ? [_icons] : [_icons.sublist(0, 3), _icons.sublist(3)])
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [for (final icon in row) AppGlyphIcon(icon, size: 32, color: context.colors.iconPrimary)],
            ),
        ],
      ),
    ),
  );
}

/// The filters of a page and a button: the two things touched most.
class ComponentsExample extends StatefulWidget {
  const ComponentsExample({super.key, required this.id, required this.look, required this.width, required this.quiet, this.beside = false});

  final Object id;
  final DisplayLook look;
  final double width;
  final bool quiet;

  /// The two side by side, for a tile as wide as the page.
  final bool beside;

  @override
  State<ComponentsExample> createState() => _ComponentsExampleState();
}

class _ComponentsExampleState extends State<ComponentsExample> {
  final _tabs = GlobalKey(), _button = GlobalKey();
  int _index = 0;

  static const _names = [AppTabData('הכל'), AppTabData('בוט'), AppTabData('צוות')];

  Offset? Function(RenderBox) _tab(int i) => (stage) {
    final box = _tabs.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    return box.localToGlobal(Offset(box.size.width * (1 - (i + 0.5) / _names.length), box.size.height / 2), ancestor: stage);
  };

  @override
  Widget build(BuildContext context) {
    final beside = widget.beside;
    return ExampleStage(
      id: widget.id,
      look: widget.look,
      width: widget.width,
      minWidth: beside ? 320 : 168,
      height: beside ? 88 : 164,
      quiet: widget.quiet,
      length: 4.6,
      script: [
        ExampleTouch(0.4, _tab(1)),
        ExampleTouch(1.3, _tab(2)),
        ExampleTouch(2.3, ExampleTouch.on(_button), hold: 0.2),
        ExampleTouch(3.4, _tab(0)),
      ],
      builder: (context, _) {
        final tabs = AppFilterTabs(key: _tabs, tabs: _names, index: _index, onChanged: (i) => setState(() => _index = i));
        final button = AppButton(key: _button, label: 'שמירה', expand: true, onPressed: () {});
        // Without ink the filters of a phone are a row of the white bar at the top of the page.
        if (!DisplayScope.of(context).components.hasInk && !context.onDesk) {
          final c = context.colors;
          final bar = DecoratedBox(
            decoration: BoxDecoration(color: c.bgSurface, border: Border(bottom: BorderSide(color: c.borderDefault))),
            child: tabs,
          );
          const around = EdgeInsets.symmetric(horizontal: Space.md);
          return beside
              ? Padding(padding: around, child: Row(spacing: Space.md, children: [Expanded(child: bar), Expanded(child: button)]))
              : Column(children: [bar, Expanded(child: Center(child: Padding(padding: around, child: button)))]);
        }
        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: beside ? 440 : 220),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.md),
              child: beside
                  ? Row(spacing: Space.md, children: [Expanded(child: tabs), Expanded(child: button)])
                  // Room between the two for a drop to fall.
                  : Column(mainAxisSize: MainAxisSize.min, spacing: Space.xl, children: [tabs, button]),
            ),
          ),
        );
      },
    );
  }
}

/// Signing in, on a screen as small as the tile.
class SignInExample extends StatefulWidget {
  const SignInExample({super.key, required this.id, required this.look, required this.width, required this.quiet});

  final Object id;
  final DisplayLook look;
  final double width;
  final bool quiet;

  @override
  State<SignInExample> createState() => _SignInExampleState();
}

class _SignInExampleState extends State<SignInExample> {
  SignInShowState? _show;

  @override
  Widget build(BuildContext context) {
    final look = widget.look;
    return ExampleStage(
      id: widget.id,
      look: look,
      width: widget.width,
      minWidth: 390,
      height: 580,
      quiet: widget.quiet,
      startsOver: true,
      length: look.signIn == InkLook.lively && !look.signInCalm ? 5.6 : 4.2,
      script: [ExampleTouch(2.4, (stage) => ExampleTouch.on(_show!.button)(stage))],
      // Ink that lives holds still between its turns.
      builder: (_, playing) => TickerMode(enabled: playing || !look.signIn.flows || look.signInCalm, child: SignInShow(onShow: (show) => _show = show)),
    );
  }
}

/// The sign-in page and the app behind it: its button goes in the way the app does, with the ink pouring into the
/// navigation in the lively look, and lifted out of the way in the gentle one of a computer. Nobody is signed in. The
/// page is outside the computer's card look, as signing in always is; [AppShow] puts the app it leads to in it.
class SignInShow extends StatefulWidget {
  const SignInShow({super.key, this.onShow, this.onIn});

  /// Hands over its state, for whoever goes in without a finger.
  final ValueChanged<SignInShowState>? onShow;

  /// The app is there and the ink has come to rest.
  final VoidCallback? onIn;

  @override
  State<SignInShow> createState() => SignInShowState();
}

class SignInShowState extends State<SignInShow> {
  /// The button that goes in.
  final button = GlobalKey();

  final _pour = GlobalKey<InkPourState>(), _navigation = GlobalKey(), _side = GlobalKey<SideNavigationState>();
  bool _in = false;
  bool _pours = false;

  @override
  void initState() {
    super.initState();
    widget.onShow?.call(this);
  }

  /// Goes in, as the button does.
  void enter() {
    if (_in) return;
    final look = DisplayScope.of(context), pour = _pour.currentState;
    final pours = switch (look.signIn) {
      _ when look.signInCalm || pour == null => false,
      InkLook.lively => pour.pour(),
      InkLook.gentle => look.navigation == NavLook.ink && AppMotion.isWide(context) && pour.lift(),
      _ => false,
    };
    setState(() {
      _in = true;
      _pours = pours;
    });
    if (!pours) widget.onIn?.call();
  }

  @override
  Widget build(BuildContext context) {
    final calm = DisplayScope.of(context).signInCalm;
    return DeskScope(desk: Desk.none, child: InkPour(
      key: _pour,
      target: (space) => navigationPlace(space, bottom: _navigation, side: _side),
      onDone: widget.onIn,
      child: AnimatedSwitcher(
        // The ink covers the change; without it the pages fade into each other.
        duration: _pours || calm ? Duration.zero : const Duration(milliseconds: 300),
        layoutBuilder: (current, previous) => Stack(fit: StackFit.expand, children: [...previous, ?current]),
        child: _in
            ? AppShow(navigation: _navigation, side: _side)
            : AuthScaffold(
                title: 'כניסה לסטודיו',
                subtitle: 'נכנסים עם חשבון Google של הסטודיו.',
                actions: [KeyedSubtree(key: button, child: GoogleSignInButton(onPressed: enter))],
              ),
      ),
    ));
  }
}

/// A page of the app with made-up conversations, for something to stand behind the ink.
class AppShow extends StatefulWidget {
  const AppShow({super.key, required this.navigation, required this.side});

  /// Find its navigation: the bottom one, and the side one that a computer's window has instead.
  final GlobalKey navigation;
  final GlobalKey<SideNavigationState> side;

  @override
  State<AppShow> createState() => _AppShowState();
}

class _AppShowState extends State<AppShow> {
  int _page = 0, _tab = 0;

  /// The conversations' place in the side navigation, where the pages of the computer are listed too.
  int _sidePage = destinations.indexWhere((d) => d.path == Paths.chats);

  static const _people = [
    ('נועה בן־דוד', 'מתאים לי יום רביעי, תודה!', true),
    ('עומר כהן', 'שלחתי תמונה של המקום ביד', true),
    ('מאיה פרץ', 'אפשר להזיז לשעה מאוחרת יותר?', false),
    ('איתי לוי', 'קיבלתי, נתראה בסטודיו', false),
    ('שירה אדלר', 'כמה זמן ייקח קעקוע כזה?', false),
  ];

  @override
  Widget build(BuildContext context) {
    if (!AppMotion.isWide(context)) {
      return Scaffold(
        extendBody: true,
        backgroundColor: context.colors.bgCanvas,
        body: Column(
          children: [
            _bar(),
            Expanded(child: UnderTopBar(child: _list())),
          ],
        ),
        bottomNavigationBar: AppBottomNav(key: widget.navigation, items: _navItems, index: _page, onChanged: (i) => setState(() => _page = i)),
      );
    }
    return Scaffold(
      backgroundColor: context.colors.bgCanvas,
      body: PageArrival(
        page: _sidePage,
        child: Row(
          children: [
            SideNavigation(
              key: widget.side,
              items: [for (final d in destinations.where((d) => !d.adminOnly)) SideNavItemData(icon: d.icon, label: d.label)],
              index: _sidePage,
              onChanged: (i) => setState(() => _sidePage = i),
            ),
            Expanded(
              child: DeskScope(
                desk: Desk.page,
                child: DeskPage(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _bar(),
                      Flexible(
                        child: AppCard.flush(
                          child: Padding(padding: const EdgeInsets.symmetric(vertical: Space.sm), child: _list(shrink: true)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bar() => AppTopBar(
    title: 'שיחות',
    tabs: const [AppTabData('הכל'), AppTabData('בוט'), AppTabData('צוות')],
    index: _tab,
    onChanged: (i) => setState(() => _tab = i),
  );

  Widget _list({bool shrink = false}) => ListView(
    shrinkWrap: shrink,
    padding: shrink ? EdgeInsets.zero : null,
    physics: const NeverScrollableScrollPhysics(),
    children: [
      for (final (name, text, unread) in _people)
        AppListRow(title: name, subtitle: text, unread: unread, leading: AppAvatar(initials: initialsOf(name), colorKey: name)),
    ],
  );
}
