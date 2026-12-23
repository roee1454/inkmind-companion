import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/display_look.dart';
import '../../../app/theme_mode.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../logic/display_words.dart';
import '../widgets/display_examples.dart';
import '../widgets/display_preview.dart';
import '../widgets/example_stage.dart';
import '../widgets/settings_frame.dart';

/// How the app looks and moves on this device: one switch for the whole app, then the navigation, the icons, the shared
/// components and the sign-in screens each on their own, and light or dark. Every choice has a live example, made of the
/// app's real components in the look that choosing it gives.
///
/// A phone scrolls through all of it. On a computer the page is in parts, as tabs under its name, and shows one part at a
/// time, so nothing is far down the page.
class DisplayScreen extends ConsumerStatefulWidget {
  const DisplayScreen({super.key});

  /// The page's parts on a computer.
  static const sections = ['כללי', 'תפריט ואייקונים', 'רכיבים', 'מסכי כניסה'];

  @override
  ConsumerState<DisplayScreen> createState() => _DisplayScreenState();
}

class _DisplayScreenState extends ConsumerState<DisplayScreen> {
  /// Shorter than its name, so the switch gives it more room than the others.
  static const _wholeFlex = [15, 11, 11, 11];

  /// The open part, on a computer.
  var _section = 0;

  static int _fourOrTwo(double width) => width >= 560 ? 4 : 2;

  @override
  Widget build(BuildContext context) {
    final stored = ref.watch(displayLookProvider);
    final wide = AppMotion.isWide(context);
    return SettingsPageFrame(
      title: 'תצוגה',
      sections: wide ? DisplayScreen.sections : null,
      section: _section,
      onSection: (i) => setState(() => _section = i),
      body: ValueListenableBuilder(
        valueListenable: stored,
        builder: (context, chosen, _) {
          final byDevice = DisplayScope.deviceReducedOf(context);
          final look = chosen.resolved(deviceReduced: byDevice);
          void change(DisplayLook Function(DisplayLook now) to) => stored.value = chosen.changed(to, deviceReduced: byDevice);

          final whole = SettingsCard(
            child: _Labelled(
              label: 'כל האפליקציה',
              note: wholeLookText(look, byDevice: byDevice && chosen.calm == null),
              child: AppSegmentedControl(
                options: [for (final whole in WholeLook.values) whole.label],
                flex: _wholeFlex,
                selectedIndex: look.whole?.index ?? -1,
                onChanged: (i) => change((now) => now.withWhole(WholeLook.values[i])),
              ),
            ),
          );
          final navigation = _Choices(
            title: 'תפריט הניווט',
            footer: 'המתג הכללי לא משנה את התפריט ואת האייקונים.',
            columns: (width) => width >= 480 ? 2 : 1,
            tiles: [
              for (final value in NavLook.values)
                _Tile(
                  id: value,
                  words: navLookWords(value),
                  selected: look.navigation == value,
                  onChosen: () => change((now) => now.withNavigation(value)),
                  example: (width) => NavigationExample(id: value, look: look.withNavigation(value), width: width, quiet: false),
                ),
            ],
          );
          final icons = _Choices(
            title: 'אייקונים',
            columns: (_) => 2,
            tiles: [
              for (final value in IconLook.values)
                _Tile(
                  id: value,
                  words: iconLookWords(value),
                  selected: look.icons == value,
                  onChosen: () => change((now) => now.withIcons(value)),
                  example: (width) => IconsExample(look: look.withIcons(value), width: width),
                ),
            ],
          );
          final components = _Choices(
            title: 'רכיבים',
            footer: 'חל על לשוניות, כפתורים, כרטיסים, מגירות, חלונות, הודעות, שדות ומתגים.',
            columns: _fourOrTwo,
            tiles: [
              for (final value in InkLook.values)
                _Tile(
                  id: value,
                  words: componentsWords(value),
                  selected: look.components == value,
                  onChosen: () => change((now) => now.withComponents(value)),
                  example: (width) => ComponentsExample(
                    id: value,
                    look: look.withComponents(value),
                    width: width,
                    quiet: look.componentsCalm && value.flows,
                  ),
                ),
            ],
            last: _Tile(
              id: 'calm',
              words: ('פחות תנועה', 'אפשר להוסיף לכל מראה שבחרתם'),
              selected: look.componentsCalm,
              onChosen: () => change((now) => now.withComponentsCalm(!now.componentsCalm)),
              example: (width) => ComponentsExample(id: 'calm', look: look.withComponentsCalm(true), width: width, quiet: false, beside: true),
            ),
          );
          final signIn = <Widget>[
            _Choices(
              title: 'מסכי כניסה',
              footer: signInFooter(look),
              columns: _fourOrTwo,
              tiles: [
                for (final value in InkLook.values)
                  _Tile(
                    id: value,
                    words: signInWords(value),
                    selected: look.signIn == value,
                    onChosen: () => change((now) => now.withSignIn(value)),
                    example: (width) => SignInExample(
                      id: value,
                      look: look.withSignIn(value),
                      width: width,
                      quiet: look.signInCalm && value.flows,
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: Space.md),
              child: Row(
                spacing: Space.md,
                children: [
                  for (final (label, what) in const [('צפייה בפתיחה', DisplayPreview.opening), ('צפייה בכניסה', DisplayPreview.signIn)])
                    Expanded(
                      child: AppButton(
                        label: label,
                        icon: AppIcons.play,
                        style: AppButtonStyle.secondary,
                        size: AppButtonSize.small,
                        expand: true,
                        onPressed: () => showDisplayPreview(context, what),
                      ),
                    ),
                ],
              ),
            ),
          ];
          final colours = <Widget>[
            const SizedBox(height: Space.xl),
            const SectionHeader(title: 'צבעים'),
            const SizedBox(height: Space.xs),
            const SettingsCard(child: _ThemeModeChoice()),
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.xs, Space.lg, Space.xs, 0),
              child: Text(
                'הבחירות נשמרות במכשיר הזה.',
                style: AppText.bodySmall.copyWith(color: context.colors.textSecondary),
              ),
            ),
          ];

          return ListView(
            // A part is one screen; the list under it is only for a window too low to hold it.
            key: wide ? ValueKey(_section) : null,
            padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, Space.xxxl),
            children: !wide
                ? [whole, navigation, icons, components, ...signIn, ...colours]
                : switch (_section) {
                    0 => [whole, ...colours],
                    1 => [navigation, icons],
                    2 => [components],
                    _ => signIn,
                  },
          );
        },
      ),
    );
  }
}

/// A name over a control, with a line about what it does now.
class _Labelled extends StatelessWidget {
  const _Labelled({required this.label, required this.child, this.note});

  final String label;
  final Widget child;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.md,
      children: [
        Text(label, style: AppText.labelLarge.copyWith(color: c.textPrimary)),
        child,
        if (note != null)
          Semantics(
            liveRegion: true,
            child: Text(note!, style: AppText.bodySmall.copyWith(color: c.textSecondary)),
          ),
      ],
    );
  }
}

/// One thing to choose, before it is laid out.
class _Tile {
  const _Tile({required this.id, required this.words, required this.selected, required this.onChosen, required this.example});

  /// Of its example, in the group.
  final Object id;
  final (String, String) words;
  final bool selected;
  final VoidCallback onChosen;
  final Widget Function(double width) example;
}

/// A group of looks under its name. Choosing one plays its example.
class _Choices extends StatelessWidget {
  const _Choices({required this.title, required this.columns, required this.tiles, this.last, this.footer});

  final String title;
  final int Function(double width) columns;
  final List<_Tile> tiles;

  /// Something to add to whatever was chosen, on or off, across the whole width under the others.
  final _Tile? last;
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final last = this.last;
    return Padding(
      padding: const EdgeInsets.only(top: Space.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(title: title),
          const SizedBox(height: Space.xs),
          ExampleGroup(
            first: tiles.where((tile) => tile.selected).firstOrNull?.id,
            child: Builder(
              builder: (context) {
                void choose(_Tile tile) {
                  tile.onChosen();
                  ExampleGroup.of(context).play(tile.id);
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppExampleGrid.gap,
                  children: [
                    AppExampleGrid(
                      columns: columns,
                      count: tiles.length,
                      builder: (i, width) => AppExampleTile(
                        title: tiles[i].words.$1,
                        note: tiles[i].words.$2,
                        example: tiles[i].example(width),
                        selected: tiles[i].selected,
                        onTap: () => choose(tiles[i]),
                      ),
                    ),
                    if (last != null)
                      LayoutBuilder(
                        builder: (context, box) => AppExampleTile.toggle(
                          title: last.words.$1,
                          note: last.words.$2,
                          example: last.example(box.maxWidth),
                          value: last.selected,
                          onChanged: (_) => choose(last),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          if (footer != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.xs, Space.sm, Space.xs, 0),
              child: Text(footer!, style: AppText.bodySmall.copyWith(color: context.colors.textSecondary)),
            ),
        ],
      ),
    );
  }
}

const _modeOptions = [ThemeMode.system, ThemeMode.light, ThemeMode.dark];

/// System, light or dark. Saved on this device and applied at once.
class _ThemeModeChoice extends ConsumerWidget {
  const _ThemeModeChoice();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.watch(themeModeProvider);
    return _Labelled(
      label: 'ערכת נושא',
      child: ValueListenableBuilder<ThemeMode>(
        valueListenable: notifier,
        builder: (context, mode, _) => AppSegmentedControl(
          options: const ['לפי המכשיר', 'יום', 'לילה'],
          selectedIndex: _modeOptions.indexOf(mode),
          onChanged: (i) => notifier.value = _modeOptions[i],
        ),
      ),
    );
  }
}
