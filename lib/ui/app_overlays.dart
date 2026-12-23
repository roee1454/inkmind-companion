import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_button.dart';
import 'app_icons.dart';
import 'motion/elastic_sheet.dart';
import 'motion/ink_dialog.dart';
import 'pressable.dart';
import 'app_glyph.dart';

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
    this.loading = false,
  });

  final String primaryLabel;
  final VoidCallback? onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final bool stacked;
  final bool destructive;

  /// The main action is running: its button shows it and neither button takes a press.
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final primary = AppButton(
      label: primaryLabel,
      onPressed: onPrimary,
      style: destructive ? AppButtonStyle.danger : AppButtonStyle.primary,
      loading: loading,
      expand: true,
    );
    // With the keyboard open a sheet has little room: only the main button stays, the rest returns with the keyboard down.
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    final secondary = secondaryLabel == null || typing
        ? null
        : AppButton(
            label: secondaryLabel!,
            onPressed: loading ? null : onSecondary,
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
/// Makes a bottom sheet absorb the on-screen keyboard: the sheet keeps the height it had without the keyboard,
/// so its top edge stays put, and its content area shrinks (and scrolls) by the keyboard height instead of the
/// whole sheet being pushed up. Short sheets keep at least [minVisible] of content above the keyboard.
class KeyboardAnchored extends StatefulWidget {
  const KeyboardAnchored({super.key, required this.child, this.minVisible = 220});

  final Widget child;
  final double minVisible;

  @override
  State<KeyboardAnchored> createState() => _KeyboardAnchoredState();
}

class _KeyboardAnchoredState extends State<KeyboardAnchored> {
  final _key = GlobalKey();
  double? _restHeight;

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    if (inset == 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final h = _key.currentContext?.size?.height;
        if (h != null) _restHeight = h;
      });
    }
    final rest = _restHeight;
    final cap = MediaQuery.sizeOf(context).height * kSheetMaxHeightFactor;
    final height = inset > 0 && rest != null ? (rest > inset + widget.minVisible ? rest : (inset + widget.minVisible).clamp(0.0, cap)) : null;
    // Same widget chain with or without the keyboard, so the focused field keeps its state.
    return SizedBox(
      height: height,
      child: Padding(
        padding: EdgeInsets.only(bottom: inset),
        child: KeyedSubtree(key: _key, child: widget.child),
      ),
    );
  }
}

/// Bottom sheets never grow past this share of the screen height, so the page behind stays visible at the top.
const double kSheetMaxHeightFactor = 0.85;

/// Pass as `constraints:` to `showModalBottomSheet` so a sheet stops at [kSheetMaxHeightFactor].
BoxConstraints sheetConstraints(BuildContext context) =>
    BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * kSheetMaxHeightFactor);

/// A bottom sheet on a phone (dragged, flung and sprung by [showElasticSheet]); on a computer the same content opens as a dialog in the middle of the window, which fades
/// in, because a panel rising from the bottom edge of a wide window is a phone's movement, not the web's.
Future<T?> showAdaptiveSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool useRootNavigator = false,
  bool isScrollControlled = false,
  bool useSafeArea = false,
  BoxConstraints? constraints,
  Color? backgroundColor,
}) {
  if (!AppMotion.isWide(context)) {
    return showElasticSheet<T>(
      context: context,
      useRootNavigator: useRootNavigator,
      isScrollControlled: isScrollControlled,
      useSafeArea: useSafeArea,
      constraints: constraints,
      backgroundColor: backgroundColor,
      builder: builder,
    );
  }
  final c = context.colors;
  final maxHeight = MediaQuery.sizeOf(context).height * kSheetMaxHeightFactor;
  return showInkDialog<T>(
    context: context,
    useRootNavigator: useRootNavigator,
    barrierColor: c.bgOverlay,
    color: backgroundColor,
    constraints: BoxConstraints(maxWidth: 560, maxHeight: maxHeight),
    // The sheets' content leaves room for a drag handle at the top; a dialog has none.
    builder: (dialogContext) => Padding(padding: const EdgeInsets.only(top: Space.md), child: builder(dialogContext)),
  );
}

/// [title] may be null for a sheet that needs no header (just the drag handle and the body).
Future<T?> showAppSheet<T>(
  BuildContext context, {
  String? title,
  String? subtitle,
  required Widget body,
  Widget? footer,
}) {
  final c = context.colors;
  return showAdaptiveSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: sheetConstraints(context),
    builder: (sheetContext) => KeyboardAnchored(child: ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(sheetContext).height * kSheetMaxHeightFactor),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.lg),
              child: SheetHeader(title: title, subtitle: subtitle),
            ),
            Container(height: 1, color: c.borderDefault),
          ],
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(Space.lg, title == null ? Space.xs : Space.lg, Space.lg, Space.lg),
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
    )),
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
  return showInkDialog<bool>(
    context: context,
    constraints: const BoxConstraints(maxWidth: 400),
    builder: (dialogContext) => AppDialogContent(
      title: title,
      subtitle: subtitle,
      body: body,
      confirmLabel: confirmLabel,
      onConfirm: () => Navigator.of(dialogContext).pop(true),
      cancelLabel: cancelLabel,
      onCancel: () => Navigator.of(dialogContext).pop(false),
      destructive: destructive,
    ),
  );
}

/// What stands on the card of [showAppDialog]: header, body and the two buttons.
class AppDialogContent extends StatelessWidget {
  const AppDialogContent({
    super.key,
    required this.title,
    this.subtitle,
    required this.body,
    required this.confirmLabel,
    required this.onConfirm,
    this.cancelLabel,
    this.onCancel,
    this.destructive = false,
  });

  final String title;
  final String? subtitle;
  final String body;
  final String confirmLabel;
  final VoidCallback? onConfirm;
  final String? cancelLabel;
  final VoidCallback? onCancel;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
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
            onPrimary: onConfirm,
            secondaryLabel: cancelLabel,
            onSecondary: onCancel,
            stacked: false,
            destructive: destructive,
          ),
        ),
      ],
    );
  }
}

class AppOption<T> {
  const AppOption(this.value, this.label, {this.icon});

  final T value;
  final String label;
  final AppGlyph? icon;
}

/// Sheet with a single choice; the chosen option shows a check.
Future<T?> showAppOptionsSheet<T>(
  BuildContext context, {
  String? title,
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
            onTap: () => Navigator.of(context, rootNavigator: true).pop(o.value),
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
                    AppGlyphIcon(o.icon!, color: c.iconSecondary),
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
                  if (o.value == selected) AppGlyphIcon(AppIcons.check, color: c.textBrand),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}
