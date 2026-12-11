import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_button.dart';
import 'app_icons.dart';
import 'pressable.dart';

/// Title (and optional subtitle) at the top of a sheet or dialog.
class SheetHeader extends StatelessWidget {
  const SheetHeader({super.key, required this.title, this.subtitle, this.onClose});

  final String title;
  final String? subtitle;

  /// Shows a close button at the far end when set.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppText.titleMedium.copyWith(color: c.textPrimary)),
              if (subtitle != null) ...[
                const SizedBox(height: Space.xxs),
                Text(subtitle!, style: AppText.bodySmall.copyWith(color: c.textSecondary)),
              ],
            ],
          ),
        ),
        if (onClose != null)
          AppIconButton(icon: AppIcons.close, onPressed: onClose, semanticLabel: 'סגירה'),
      ],
    );
  }
}

/// Footer buttons. Stacked: primary on top, full width, secondary below.
class SheetActions extends StatelessWidget {
  const SheetActions({
    super.key,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
    this.stacked = true,
    this.destructive = false,
  });

  final String primaryLabel;
  final VoidCallback? onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final bool stacked;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final primary = AppButton(
      label: primaryLabel,
      onPressed: onPrimary,
      style: destructive ? AppButtonStyle.danger : AppButtonStyle.primary,
      expand: true,
    );
    final secondary = secondaryLabel == null
        ? null
        : AppButton(
            label: secondaryLabel!,
            onPressed: onSecondary,
            style: AppButtonStyle.tertiary,
            expand: true,
          );
    if (secondary == null) return primary;
    if (stacked) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [primary, const SizedBox(height: Space.sm), secondary],
      );
    }
    return Row(
      children: [
        Expanded(child: primary),
        const SizedBox(width: Space.sm),
        Expanded(child: secondary),
      ],
    );
  }
}

/// Modal bottom sheet: header, scrolling body, pinned footer.
/// Bottom sheets never grow past this share of the screen height, so the page behind stays visible at the top.
const double kSheetMaxHeightFactor = 0.85;

/// Pass as `constraints:` to `showModalBottomSheet` so a sheet stops at [kSheetMaxHeightFactor].
BoxConstraints sheetConstraints(BuildContext context) =>
    BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * kSheetMaxHeightFactor);

Future<T?> showAppSheet<T>(
  BuildContext context, {
  required String title,
  String? subtitle,
  required Widget body,
  Widget? footer,
}) {
  final c = context.colors;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: sheetConstraints(context),
    builder: (sheetContext) => ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(sheetContext).height * kSheetMaxHeightFactor),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.lg),
            child: SheetHeader(title: title, subtitle: subtitle),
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
                Space.lg + MediaQuery.viewPaddingOf(sheetContext).bottom,
              ),
              child: footer,
            ),
          ],
        ],
      ),
    ),
  );
}

/// Centered dialog with fixed header and footer. Resolves to true on confirm.
Future<bool?> showAppDialog(
  BuildContext context, {
  required String title,
  String? subtitle,
  required String body,
  required String confirmLabel,
  String? cancelLabel,
  bool destructive = false,
}) {
  final c = context.colors;
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => Dialog(
      insetPadding: const EdgeInsets.all(Space.xl),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.xl, Space.xl, Space.xl, Space.lg),
              child: SheetHeader(title: title, subtitle: subtitle),
            ),
            Container(height: 1, color: c.borderDefault),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(Space.xl),
                child: Text(body, style: AppText.bodyMedium.copyWith(color: c.textSecondary)),
              ),
            ),
            Container(height: 1, color: c.borderDefault),
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.xl, Space.lg, Space.xl, Space.xl),
              child: SheetActions(
                primaryLabel: confirmLabel,
                onPrimary: () => Navigator.of(dialogContext).pop(true),
                secondaryLabel: cancelLabel,
                onSecondary: () => Navigator.of(dialogContext).pop(false),
                stacked: false,
                destructive: destructive,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class AppOption<T> {
  const AppOption(this.value, this.label, {this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

/// Sheet with a single choice; the chosen option shows a check.
Future<T?> showAppOptionsSheet<T>(
  BuildContext context, {
  required String title,
  required List<AppOption<T>> options,
  T? selected,
}) {
  final c = context.colors;
  return showAppSheet<T>(
    context,
    title: title,
    body: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final o in options)
          Pressable(
            onTap: () => Navigator.of(context).pop(o.value),
            borderRadius: Radii.md,
            semanticLabel: o.label,
            builder: (_, pressed) => Container(
              height: Sizes.controlMd,
              padding: const EdgeInsets.symmetric(horizontal: Space.sm),
              decoration: BoxDecoration(
                color: pressed ? c.bgSubtle : Colors.transparent,
                borderRadius: Radii.circular(Radii.md),
              ),
              child: Row(
                children: [
                  if (o.icon != null) ...[
                    Icon(o.icon, color: c.iconSecondary),
                    const SizedBox(width: Space.md),
                  ],
                  Expanded(
                    child: Text(
                      o.label,
                      style: AppText.bodyMedium.copyWith(
                        color: c.textPrimary,
                        fontWeight: o.value == selected ? FontWeight.w600 : null,
                      ),
                    ),
                  ),
                  if (o.value == selected) Icon(AppIcons.check, color: c.textBrand),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}
