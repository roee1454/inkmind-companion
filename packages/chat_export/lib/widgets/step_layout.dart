import 'package:inkmind_ui/theme/app_theme.dart';
import 'package:inkmind_ui/ui/ui.dart';
import 'package:material_ui/material_ui.dart';

/// A step on the card: what to do now and its buttons, and beside them a picture of what the phone looks like meanwhile.
class StepLayout extends StatelessWidget {
  const StepLayout({super.key, required this.title, this.words, this.children = const [], this.actions = const [], this.beside});

  final String title;

  /// The sentence or two under the title.
  final String? words;
  final List<Widget> children;

  /// At the foot of the card, the main one first.
  final List<Widget> actions;

  /// Null when there is nothing to show, and the words have the whole card.
  final Widget? beside;

  /// Narrower than this the picture would press the words, and it goes.
  static const double _pictureFrom = 720;

  /// A line longer than this is hard to follow.
  static const double _column = 520;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final beside = box.maxWidth >= _pictureFrom ? this.beside : null;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 7, child: _words(context)),
          if (beside != null)
            Expanded(
              flex: 5,
              child: ColoredBox(color: context.colors.bgAccentSubtle, child: beside),
            ),
        ],
      );
    },
  );

  Widget _words(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(40, 36, 40, Space.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _column),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      liveRegion: true,
                      child: Text(title, style: AppText.displayLarge.copyWith(color: c.textBrand)),
                    ),
                    if (words != null) ...[
                      const SizedBox(height: Space.md),
                      Text(words!, style: AppText.bodyLarge.copyWith(color: c.textSecondary)),
                    ],
                    ...children,
                  ],
                ),
              ),
            ),
          ),
          if (actions.isNotEmpty) ...[
            const SizedBox(height: Space.lg),
            Wrap(spacing: Space.md, runSpacing: Space.sm, crossAxisAlignment: WrapCrossAlignment.center, children: actions),
          ],
        ],
      ),
    );
  }
}

/// Things to do one after the other.
class NumberedSteps extends StatelessWidget {
  const NumberedSteps(this.steps, {super.key});

  final List<String> steps;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      children: [
        for (final (i, step) in steps.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 28,
                  child: Text('${i + 1}.', style: AppText.titleSmall.copyWith(color: c.textBrand)),
                ),
                Expanded(
                  child: Text(step, style: AppText.bodyMedium.copyWith(color: c.textPrimary)),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// The program is waiting or working, in one line.
class WaitingLine extends StatelessWidget {
  const WaitingLine(this.words, {super.key});

  final String words;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const AppSpinner(),
      const SizedBox(width: Space.md),
      Flexible(
        child: Text(words, style: AppText.bodyMedium.copyWith(color: context.colors.textPrimary)),
      ),
    ],
  );
}

/// A question the person may have, whose answer opens under it.
class HelpLine extends StatefulWidget {
  const HelpLine({super.key, required this.question, required this.answer});

  final String question;
  final Widget answer;

  @override
  State<HelpLine> createState() => _HelpLineState();
}

class _HelpLineState extends State<HelpLine> {
  bool _open = false;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(
        expanded: _open,
        child: AppLinkText(
          widget.question,
          icon: _open ? AppIcons.chevronUp : AppIcons.chevronDown,
          onTap: () => setState(() => _open = !_open),
        ),
      ),
      AnimatedSize(
        duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        alignment: AlignmentDirectional.topStart,
        child: !_open
            ? const SizedBox(width: double.infinity)
            : Padding(
                padding: const EdgeInsets.only(top: Space.md),
                child: widget.answer,
              ),
      ),
    ],
  );
}
