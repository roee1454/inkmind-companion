import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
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
  Widget build(BuildContext context) {
    final c = context.colors;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.9),
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.lg),
              child: SheetHeader(title: title, subtitle: subtitle, onClose: onClose),
            ),
            Container(height: 1, color: c.borderDefault),
            Flexible(
              child: SingleChildScrollView(padding: const EdgeInsets.all(Space.lg), child: body),
            ),
            if (footer != null) ...[
              Container(height: 1, color: c.borderDefault),
              Padding(
                padding: EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, Space.lg + MediaQuery.viewPaddingOf(context).bottom),
                child: footer,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

Future<T?> showTeamSheet<T>(BuildContext context, WidgetBuilder builder) =>
    showModalBottomSheet<T>(context: context, isScrollControlled: true, useSafeArea: true, constraints: sheetConstraints(context), builder: builder);
