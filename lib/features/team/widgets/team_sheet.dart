import 'package:material_ui/material_ui.dart';

import '../../../ui/ui.dart';

/// The layout of `showAppSheet` for sheets that keep their own state: header, scrolling body, pinned footer, lifted by the keyboard.
class TeamSheetFrame extends StatelessWidget {
  const TeamSheetFrame({super.key, required this.title, this.subtitle, required this.body, this.footer, this.onClose});

  final String title;
  final String? subtitle;
  final Widget body;
  final Widget? footer;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) => AppSheetFrame(title: title, subtitle: subtitle, body: body, footer: footer, onClose: onClose);
}

/// [dialogWidth] is the width of the dialog a computer shows it as.
Future<T?> showTeamSheet<T>(BuildContext context, WidgetBuilder builder, {double dialogWidth = 560}) =>
    showAdaptiveSheet<T>(context: context, dialogWidth: dialogWidth, useRootNavigator: true, isScrollControlled: true, useSafeArea: true, constraints: sheetConstraints(context), builder: builder);
