import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_badge.dart';
import 'app_desk.dart';
import 'pressable.dart';

/// A titled card of a dashboard on a wide screen: a header row (the title, an optional count, and a link at the end) over
/// its content. The content sits flush with the edges, because list rows bring their own padding; pad anything else by
/// [DeskSizes.edge].
class AppPanel extends StatelessWidget {
  const AppPanel({super.key, required this.title, this.count, this.actionLabel, this.onAction, required this.child});

  final String title;

  /// A small number after the title (things waiting); hidden when null or zero.
  final int? count;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppCard.flush(
      child: Padding(
        padding: const EdgeInsets.only(bottom: Space.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(DeskSizes.edge, 18, Space.md, 6),
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.titleSmall.copyWith(color: c.textBrand),
                          ),
                        ),
                        if ((count ?? 0) > 0) ...[const SizedBox(width: Space.sm), CountBadge(count!)],
                      ],
                    ),
                  ),
                  if (actionLabel != null)
                    Pressable(
                      onTap: onAction,
                      borderRadius: Radii.sm,
                      builder: (_, _) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: Space.xs),
                        child: Text(actionLabel!, style: AppText.labelMedium.copyWith(color: c.textLink)),
                      ),
                    ),
                ],
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }
}
