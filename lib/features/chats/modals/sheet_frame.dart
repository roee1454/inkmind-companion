import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';

/// The layout of `showAppSheet` for sheets that keep their own state (a form whose footer button depends on it).
class SheetFrame extends StatelessWidget {
  const SheetFrame({
    super.key,
    required this.title,
    required this.body,
    this.footer,
  });
  final String title;
  final Widget body;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * kSheetMaxHeightFactor,
      ),
      child: KeyboardAnchored(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.lg,
                0,
                Space.lg,
                Space.lg,
              ),
              child: SheetHeader(title: title),
            ),
            Container(height: 1, color: c.borderDefault),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(Space.lg),
                child: body,
              ),
            ),
            if (footer != null) ...[
              Container(height: 1, color: c.borderDefault),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  Space.lg,
                  Space.lg,
                  Space.lg,
                  Space.lg + MediaQuery.viewPaddingOf(context).bottom,
                ),
                child: footer,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

Future<T?> showSheet<T>(
  BuildContext context,
  Widget Function(BuildContext) builder,
) => showModalBottomSheet<T>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  constraints: sheetConstraints(context),
  builder: builder,
);

/// A label above a group of controls inside a sheet.
class SheetLabel extends StatelessWidget {
  const SheetLabel(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Space.sm),
    child: Text(
      text,
      style: AppText.labelMedium.copyWith(color: context.colors.textPrimary),
    ),
  );
}

/// A row of single-choice chips.
class ChoiceChips<T> extends StatelessWidget {
  const ChoiceChips({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });
  final List<(String, T)> options;
  final T value;
  final ValueChanged<T> onChanged;
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: Space.sm,
    runSpacing: Space.sm,
    children: [
      for (final o in options)
        AppChip(
          label: o.$1,
          selected: o.$2 == value,
          onSelected: (_) => onChanged(o.$2),
        ),
    ],
  );
}
