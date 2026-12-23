import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_badge.dart';
import 'motion/page_arrival.dart';
import 'pressable.dart';

/// A titled block of a dashboard on a wide screen: a surface with a header row (the title, an optional count, and a link
/// at the end) over its content. The content sits flush with the edges, so list rows run edge to edge; pad it yourself
/// for anything else.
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
    return ArrivingPart(
      child: Container(
        decoration: BoxDecoration(
          color: c.bgSurface,
          borderRadius: Radii.circular(Radii.md),
          border: Border.all(color: c.borderDefault),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(Space.lg, Space.md, Space.sm, Space.md),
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
                            style: AppText.titleSmall.copyWith(color: c.textPrimary),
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
            Container(height: 1, color: c.borderDefault),
            child,
          ],
        ),
      ),
    );
  }
}
