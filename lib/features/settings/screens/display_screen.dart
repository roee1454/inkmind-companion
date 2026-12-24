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
/// A phone scrolls through all of it. On a computer the switch for the whole app and light or dark are always at the top,
/// and under them one part at a time, chosen by tabs, so a change of the switch shows at once in the examples.
class DisplayScreen extends ConsumerStatefulWidget {
  const DisplayScreen({super.key});

  /// The page's parts on a computer.
  static const parts = ['תפריט ואייקונים', 'רכיבים', 'מסכי כניסה'];

  @override
  ConsumerState<DisplayScreen> createState() => _DisplayScreenState();
}

class _DisplayScreenState extends ConsumerState<DisplayScreen> {
  /// Shorter than its name, so the switch gives it more room than the others.
  static const _wholeFlex = [15, 11, 11, 11];

  /// The open part, on a computer.
  var _part = 0;

  @override
  Widget build(BuildContext context) {
    final stored = ref.watch(displayLookProvider);
    final card = context.onCard;
    // A tile on a card has no frame around it, so four of them need less room.
    int fourOrTwo(double width) => width >= (card ? 500 : 560) ? 4 : 2;
    return SettingsPageFrame(
      title: 'תצוגה',
      subtitle: _saved,
      fill: true,
      body: ValueListenableBuilder(
        valueListenable: stored,
        builder: (context, chosen, _) {
          final byDevice = DisplayScope.deviceReducedOf(context);
          final look = chosen.resolved(deviceReduced: byDevice);
          void change(DisplayLook Function(DisplayLook now) to) => stored.value = chosen.changed(to, deviceReduced: byDevice);

          final whole = _Setting(
            label: 'כל האפליקציה',
            // On a phone the examples show what each look does; only a choice the device made is said.
            note: card || !context.onPhone || (byDevice && chosen.calm == null && look.whole == WholeLook.calm)
                ? wholeLookText(look, byDevice: byDevice && chosen.calm == null)
                : null,
            options: [for (final whole in WholeLook.values) whole.label],
            flex: _wholeFlex,
            selected: look.whole?.index ?? -1,
            onChanged: (i) => change((now) => now.withWhole(WholeLook.values[i])),
          );
          final navigation = _Choices(
            title: 'תפריט הניווט',
            footer: card ? null : _apart,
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
            footer: card ? _apart : null,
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
            headed: !card,
            footer: 'חל על לשוניות, כפתורים, כרטיסים, מגירות, חלונות, הודעות, שדות ומתגים.',
            columns: fourOrTwo,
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
          final signIn = _Choices(
            title: 'מסכי כניסה',
            headed: !card,
            footer: card ? null : signInFooter(look),
            columns: fourOrTwo,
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
          );
          final views = [
            for (final (label, what) in const [('צפייה בפתיחה', DisplayPreview.opening), ('צפייה בכניסה', DisplayPreview.signIn)])
              AppButton(
                label: label,
                icon: AppIcons.play,
                style: AppButtonStyle.secondary,
                size: AppButtonSize.small,
                expand: !card,
                onPressed: () => showDisplayPreview(context, what),
              ),
          ];

          if (card) {
            return SettingsForm(
              children: [
                SettingsGroup(margin: EdgeInsets.zero, children: [whole, const _ThemeModeChoice()]),
                _Parts(part: _part, onPart: (i) => setState(() => _part = i)),
                KeyedSubtree(
                  // Each part's examples take turns of their own.
                  key: ValueKey(_part),
                  child: switch (_part) {
                    0 => Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 20, children: [navigation, icons]),
                    1 => components,
                    _ => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: Space.lg,
                      children: [
                        signIn,
                        _Views(note: signInFooter(look), buttons: views),
                      ],
                    ),
                  },
                ),
              ],
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, Space.xxxl),
            children: [
              SettingsCard(child: whole),
              navigation,
              icons,
              components,
              signIn,
              Padding(
                padding: const EdgeInsets.only(top: Space.md),
                child: Row(spacing: Space.md, children: [for (final view in views) Expanded(child: view)]),
              ),
              const SizedBox(height: Space.xl),
              const SectionHeader(title: 'צבעים'),
              const SizedBox(height: Space.xs),
              const SettingsCard(child: _ThemeModeChoice()),
              if (!context.onPhone)
                Padding(
                  padding: const EdgeInsets.fromLTRB(Space.xs, Space.lg, Space.xs, 0),
                  child: Text(_saved, style: context.under.copyWith(color: context.colors.textSecondary)),
                ),
            ],
          );
        },
      ),
    );
  }
}

const _saved = 'הבחירות נשמרות במכשיר הזה.';
const _apart = 'המתג הכללי לא משנה את התפריט ואת האייקונים.';

/// The heading over the parts of the page on a computer, with their tabs. They have a line and not a capsule, so they do
/// not look like one more setting.
class _Parts extends StatelessWidget {
  const _Parts({required this.part, required this.onPart});

  final int part;
  final ValueChanged<int> onPart;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final narrow = box.maxWidth < SettingsLine.narrow;
      const title = SectionHeader(title: 'כל חלק לחוד');
      // The words stand on the page's edge, not the room around them.
      final toLeft = narrow == (Directionality.of(context) == TextDirection.ltr);
      final tabs = Transform.translate(
        offset: Offset(toLeft ? -AppTabs.fitSide : AppTabs.fitSide, 0),
        child: AppTabs.fit(tabs: [for (final part in DisplayScreen.parts) AppTabData(part)], index: part, onChanged: onPart),
      );
      return DecoratedBox(
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: context.colors.borderDefault))),
        child: narrow
            ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [title, tabs])
            : Row(children: [const Expanded(child: title), tabs]),
      );
    },
  );
}

/// The line under the sign-in looks on a computer: what they are for, and what can be seen at full size.
class _Views extends StatelessWidget {
  const _Views({required this.note, required this.buttons});

  final String note;
  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final text = Text(note, style: context.under.copyWith(color: context.colors.textSecondary));
      final views = Row(mainAxisSize: MainAxisSize.min, spacing: 10, children: buttons);
      return box.maxWidth < SettingsLine.narrow
          ? Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: Space.md, children: [text, views])
          : Row(spacing: Space.lg, children: [Expanded(child: text), views]);
    },
  );
}

/// A name and a switch of a few options, with a line about what the chosen one does now.
class _Setting extends StatelessWidget {
  const _Setting({required this.label, required this.options, required this.selected, required this.onChanged, this.note, this.flex});

  final String label;
  final List<String> options;
  final int selected;
  final ValueChanged<int> onChanged;
  final String? note;
  final List<int>? flex;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (context.onCard) {
      return LayoutBuilder(
        builder: (context, box) {
          final narrow = box.maxWidth < SettingsLine.narrow;
          return SettingsLine(
            title: label,
            note: note,
            noteLive: true,
            wraps: true,
            control: AppSegmentedControl(options: options, flex: flex, fit: !narrow, shrink: !narrow, selectedIndex: selected, onChanged: onChanged),
          );
        },
      );
    }
    final child = AppSegmentedControl(options: options, flex: flex, selectedIndex: selected, onChanged: onChanged);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.md,
      children: [
        Text(label, style: AppText.labelLarge.copyWith(color: c.textPrimary)),
        child,
        if (note != null)
          Semantics(
            liveRegion: true,
            child: Text(note!, style: context.under.copyWith(color: c.textSecondary)),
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
  const _Choices({required this.title, required this.columns, required this.tiles, this.last, this.footer, this.headed = true});

  final String title;

  /// Off where the tab says the name already.
  final bool headed;
  final int Function(double width) columns;
  final List<_Tile> tiles;

  /// Something to add to whatever was chosen, on or off, across the whole width under the others.
  final _Tile? last;
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final last = this.last;
    final card = context.onCard;
    return Padding(
      padding: EdgeInsets.only(top: card ? 0 : Space.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (headed && !card) ...[SectionHeader(title: title), const SizedBox(height: Space.xs)],
          if (headed && card)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Semantics(header: true, child: Text(title, style: AppText.labelLarge.copyWith(color: context.colors.textPrimary))),
            ),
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
                  spacing: card ? Space.lg : AppExampleGrid.gap,
                  children: [
                    AppExampleGrid(
                      columns: columns,
                      count: tiles.length,
                      builder: (i, width) => AppExampleTile(
                        title: tiles[i].words.$1,
                        note: context.explain(tiles[i].words.$2) ?? '',
                        example: tiles[i].example(width),
                        selected: tiles[i].selected,
                        onTap: () => choose(tiles[i]),
                      ),
                    ),
                    if (last != null) ...[
                      if (card) Container(height: 1, color: context.colors.borderHair),
                      LayoutBuilder(
                        builder: (context, box) {
                          final beside = card && box.maxWidth >= 600;
                          return AppExampleTile.toggle(
                            title: last.words.$1,
                            note: context.explain(last.words.$2) ?? '',
                            example: last.example(beside ? AppExampleTile.besideWidth : box.maxWidth),
                            beside: beside,
                            value: last.selected,
                            onChanged: (_) => choose(last),
                          );
                        },
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
          if (context.explain(footer) case final footer?)
            Padding(
              padding: card ? const EdgeInsets.only(top: Space.lg) : const EdgeInsets.fromLTRB(Space.xs, Space.sm, Space.xs, 0),
              child: Text(footer, style: context.under.copyWith(color: context.colors.textSecondary)),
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
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: notifier,
      builder: (context, mode, _) => _Setting(
        label: 'ערכת נושא',
        options: const ['לפי המכשיר', 'יום', 'לילה'],
        selected: _modeOptions.indexOf(mode),
        onChanged: (i) => notifier.value = _modeOptions[i],
      ),
    );
  }
}
