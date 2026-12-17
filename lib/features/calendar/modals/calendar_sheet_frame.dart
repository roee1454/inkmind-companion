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
  Widget build(BuildContext context) {
    final c = context.colors;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.9),
      child: KeyboardAnchored(
        child: Column(mainAxisSize: fixedHeight ? MainAxisSize.max : MainAxisSize.min, children: [
          Padding(padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.lg), child: header ?? SheetHeader(title: title, subtitle: subtitle)),
          Container(height: 1, color: c.borderDefault),
          Flexible(fit: fixedHeight ? FlexFit.tight : FlexFit.loose, child: SingleChildScrollView(key: scrollKey, padding: const EdgeInsets.all(Space.lg), child: body)),
          if (footer != null) ...[
            Container(height: 1, color: c.borderDefault),
            Padding(padding: EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, Space.lg + (MediaQuery.viewInsetsOf(context).bottom > 0 ? 0 : MediaQuery.viewPaddingOf(context).bottom)), child: footer),
          ],
        ]),
      ),
    );
  }
}

Future<T?> showCalSheet<T>(BuildContext context, Widget sheet) =>
    showAdaptiveSheet<T>(context: context, isScrollControlled: true, useSafeArea: true, useRootNavigator: true, constraints: sheetConstraints(context), builder: (_) => sheet);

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
  const CalSwitchRow({super.key, required this.title, this.subtitle, required this.value, required this.onChanged});
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: AppText.labelLarge.copyWith(color: c.textPrimary)),
          if (subtitle != null) Text(subtitle!, style: AppText.bodySmall.copyWith(color: c.textSecondary)),
        ]),
      ),
      const SizedBox(width: Space.md),
      AppSwitch(value: value, onChanged: onChanged, semanticLabel: title),
    ]);
  }
}
