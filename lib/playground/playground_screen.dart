import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../ui/ui.dart';
import 'sections/action_items_section.dart';
import 'sections/buttons_section.dart';
import 'sections/cards_section.dart';
import 'sections/data_section.dart';
import 'sections/display_section.dart';
import 'sections/feedback_section.dart';
import 'sections/foundations_section.dart';
import 'sections/inputs_section.dart';
import 'sections/menus_section.dart';
import 'sections/messaging_section.dart';
import 'sections/motion_section.dart';
import 'sections/navigation_section.dart';
import 'sections/overlays_section.dart';
import 'sections/pickers_section.dart';
import 'sections/selection_section.dart';

class _PlayPage {
  const _PlayPage(this.label, this.icon, this.sections);

  final String label;
  final IconData icon;
  final List<Widget> sections;
}

const _pages = [
  _PlayPage('יסודות', AppIcons.sliders, [FoundationsSection(), ButtonsSection(), MotionSection()]),
  _PlayPage('קלט', AppIcons.edit, [InputsSection(), SelectionSection(), PickersSection()]),
  _PlayPage('תצוגה', AppIcons.fileText, [DisplaySection(), DataSection(), CardsSection(), ActionItemsSection()]),
  _PlayPage('משוב', AppIcons.bell, [FeedbackSection(), MenusSection(), OverlaysSection()]),
  _PlayPage('שיחה וניווט', AppIcons.chat, [MessagingSection(), NavigationSection()]),
];

/// Every base component of the design system with live demos, in both modes.
/// The pages are reached with the app's own navigation: the bottom bar on a
/// phone or tablet, the side navigation on a desktop window.
class PlaygroundScreen extends StatefulWidget {
  const PlaygroundScreen({super.key, required this.themeMode});

  final ValueNotifier<ThemeMode> themeMode;

  @override
  State<PlaygroundScreen> createState() => _PlaygroundScreenState();
}

class _PlaygroundScreenState extends State<PlaygroundScreen> {
  int _index = 0;

  /// Pages are built on first visit, then kept so demo state survives tab switches.
  final Set<int> _visited = {0};

  void _go(int i) => setState(() {
    _index = i;
    _visited.add(i);
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final wide = MediaQuery.sizeOf(context).width >= Breakpoints.desktop;

    final body = IndexedStack(
      index: _index,
      children: [
        for (var i = 0; i < _pages.length; i++)
          _visited.contains(i) ? _PageBody(page: _pages[i]) : const SizedBox.shrink(),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        title: Text('מגרש משחקים · ${_pages[_index].label}'),
        actions: [
          AppIconButton(
            icon: dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            semanticLabel: dark ? 'מצב בהיר' : 'מצב כהה',
            onPressed: () => widget.themeMode.value = dark ? ThemeMode.light : ThemeMode.dark,
          ),
          const SizedBox(width: Space.sm),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: c.borderDefault),
        ),
      ),
      body: wide
          ? Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    border: BorderDirectional(end: BorderSide(color: c.borderDefault)),
                  ),
                  child: SideNavigation(
                    index: _index,
                    onChanged: _go,
                    items: [for (final p in _pages) SideNavItemData(icon: p.icon, label: p.label)],
                  ),
                ),
                Expanded(child: body),
              ],
            )
          : body,
      bottomNavigationBar: wide
          ? null
          : AppBottomNav(
              index: _index,
              onChanged: _go,
              items: [for (final p in _pages) AppNavItem(icon: p.icon, label: p.label)],
            ),
    );
  }
}

class _PageBody extends StatelessWidget {
  const _PageBody({required this.page});

  final _PlayPage page;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(padding: const EdgeInsets.all(Space.lg), children: page.sections),
        ),
      ),
    );
  }
}
