import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';

/// The layout of `showAppSheet` for sheets that keep their own state (a form whose footer button depends on it).
class SheetFrame extends StatelessWidget {
  const SheetFrame({
    super.key,
    required this.title,
    this.subtitle,
    required this.body,
    this.footer,
  });
  final String title;

  /// A quiet line under the title: what the sheet is about.
  final String? subtitle;
  final Widget body;
  final Widget? footer;

  @override
  Widget build(BuildContext context) => AppSheetFrame(title: title, subtitle: subtitle, body: body, footer: footer);
}

Future<T?> showSheet<T>(
  BuildContext context,
  Widget Function(BuildContext) builder, {
  double dialogWidth = 560,
}) => showAdaptiveSheet<T>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  constraints: sheetConstraints(context),
  dialogWidth: dialogWidth,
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

