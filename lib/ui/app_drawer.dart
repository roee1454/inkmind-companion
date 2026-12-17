import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_button.dart' show AppIconButton;
import 'app_icons.dart';

/// A panel that slides in from the end edge of the window (the left in Hebrew) over a dimmed page, for settings that act
/// on the screen behind it, such as filters. It takes the full height; on a wide window it is [maxWidth] wide, on a
/// phone at most 88% of the width. The page behind stays visible so the effect of each choice can be seen.
///
/// [builder] gets the drawer's own context, whose Navigator.pop closes it.
Future<T?> showAppDrawer<T>(
  BuildContext context, {
  required String title,
  String? subtitle,
  required WidgetBuilder builder,
  Widget Function(BuildContext)? footerBuilder,
  double maxWidth = 380,
}) {
  final c = context.colors;
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'סגירה',
    barrierColor: c.bgOverlay,
    useRootNavigator: true,
    transitionDuration: const Duration(milliseconds: 260),
    pageBuilder: (dialogContext, _, _) {
      final dc = dialogContext.colors;
      final width = (MediaQuery.sizeOf(dialogContext).width * 0.88).clamp(0.0, maxWidth);
      return Align(
        alignment: AlignmentDirectional.centerEnd,
        child: SizedBox(
          width: width,
          height: double.infinity,
          child: Material(
            color: dc.bgSurface,
            surfaceTintColor: Colors.transparent,
            elevation: 8,
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: Space.lg, end: Space.xs, top: Space.sm, bottom: Space.sm),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(title, style: AppText.titleMedium.copyWith(color: dc.textPrimary)),
                              if (subtitle != null) Text(subtitle, style: AppText.bodySmall.copyWith(color: dc.textSecondary)),
                            ],
                          ),
                        ),
                        AppIconButton(icon: AppIcons.close, onPressed: () => Navigator.of(dialogContext).pop(), semanticLabel: 'סגירה'),
                      ],
                    ),
                  ),
                  Container(height: 1, color: dc.borderDefault),
                  Expanded(child: SingleChildScrollView(child: builder(dialogContext))),
                  if (footerBuilder != null) ...[
                    Container(height: 1, color: dc.borderDefault),
                    Padding(padding: const EdgeInsets.all(Space.lg), child: footerBuilder(dialogContext)),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (ctx, animation, _, child) {
      final rtl = Directionality.of(ctx) == TextDirection.rtl;
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
      return SlideTransition(position: Tween(begin: Offset(rtl ? -1 : 1, 0), end: Offset.zero).animate(curved), child: child);
    },
  );
}
