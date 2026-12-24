import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';

/// The layout of `showAppSheet` for sheets that keep their own state (a form whose footer button depends on it).
class CalSheetFrame extends StatelessWidget {
  const CalSheetFrame({super.key, required this.title, this.subtitle, required this.body, this.footer, this.header, this.fixedHeight = false, this.scrollKey});
  final String title;

  /// Replaces the title and subtitle when a sheet needs its own top.
  final Widget? header;
  final String? subtitle;
  final Widget body;
  final Widget? footer;

  /// The sheet always takes the full allowed height instead of the height of its content, so a sheet that swaps its
  /// content (a wizard) does not jump. The body scrolls inside it.
  final bool fixedHeight;

  /// Changes when the body is a different page, so the scroll position starts from the top.
  final Key? scrollKey;

  @override
  Widget build(BuildContext context) =>
      AppSheetFrame(title: title, subtitle: subtitle, header: header, body: body, footer: footer, fixedHeight: fixedHeight, scrollKey: scrollKey);
}

/// [dialogWidth] is how wide it opens on a computer.
Future<T?> showCalSheet<T>(BuildContext context, Widget sheet, {double dialogWidth = 560}) =>
    showAdaptiveSheet<T>(context: context, dialogWidth: dialogWidth, isScrollControlled: true, useSafeArea: true, useRootNavigator: true, constraints: sheetConstraints(context), builder: (_) => sheet);

/// The two columns of a computer's appointment dialog while it loads.
class CalSheetSkeleton extends StatelessWidget {
  const CalSheetSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: Space.xl,
    children: [
      const Row(
        spacing: 14,
        children: [
          AppSkeleton.circle(size: 64),
          Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: Space.sm, children: [AppSkeleton(width: 150, height: 18), AppSkeleton(width: 200, height: 12)]),
        ],
      ),
      for (final (label, value) in const [(90.0, 130.0), (70.0, 110.0), (80.0, 120.0), (60.0, 100.0), (86.0, 126.0)])
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [AppSkeleton(width: label, height: 13), AppSkeleton(width: value, height: 13)]),
    ],
  );
}

/// A label above a group of controls inside a sheet.
class CalFieldLabel extends StatelessWidget {
  const CalFieldLabel(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Space.sm),
    child: Text(text, style: AppText.labelMedium.copyWith(color: context.colors.textSecondary)),
  );
}

/// Label, switch and an optional explanation in one row.
class CalSwitchRow extends StatelessWidget {
  const CalSwitchRow({super.key, required this.title, this.subtitle, this.detail, required this.value, required this.onChanged});
  final String title;

  /// Explains the switch; left out on a phone.
  final String? subtitle;

  /// A fact about this very appointment, shown everywhere, under the title.
  final String? detail;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: AppText.labelLarge.copyWith(color: c.textPrimary)),
          if (detail ?? context.explain(subtitle) case final text?) Text(text, style: context.under.copyWith(color: c.textSecondary)),
        ]),
      ),
      const SizedBox(width: Space.md),
      AppSwitch(value: value, onChanged: onChanged, semanticLabel: title),
    ]);
  }
}
