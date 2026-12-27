import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_bubble.dart' show wordsDirection;
import 'app_button.dart';
import 'app_controls.dart';
import 'app_desk.dart';
import 'app_phone.dart';
import 'app_icons.dart';
import 'dialog_enter.dart';
import 'motion/elastic_sheet.dart';
import 'motion/ink_dialog.dart';
import 'pressable.dart';
import 'app_glyph.dart';

/// Title (and optional subtitle) at the top of a sheet or dialog.
class SheetHeader extends StatelessWidget {
  const SheetHeader({super.key, required this.title, this.subtitle, this.onClose});

  final String title;
  final String? subtitle;

  /// Shows a close button at the far end when set. A dialog on a computer always has one.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final desk = context.onDesk;
    final onClose = this.onClose ?? (desk ? () => Navigator.of(context).maybePop() : null);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: (desk ? AppText.titleLarge.copyWith(fontSize: 22) : AppText.titleMedium).copyWith(color: desk ? c.textBrand : c.textPrimary)),
              if (subtitle != null) ...[
                const SizedBox(height: Space.xxs),
                Text(subtitle!, style: context.under.copyWith(color: c.textSecondary)),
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

/// Footer buttons. Stacked: primary on top, full width, secondary below. In a computer's dialog they stand side by side at
/// the start, as wide as their words.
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
    this.primaryIcon,
    this.secondaryStyle = AppButtonStyle.tertiary,
    this.end,
  });

  final String primaryLabel;
  final VoidCallback? onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final bool stacked;
  final bool destructive;

  /// The main action is running: its button shows it and neither button takes a press.
  final bool loading;

  /// Before the main action's words in a computer's dialog. Not shown on a phone.
  final AppGlyph? primaryIcon;

  /// In a computer's dialog: [AppButtonStyle.secondary] when the second button does something too, instead of leaving.
  final AppButtonStyle secondaryStyle;

  /// Apart from the two, at the far end of a computer's dialog: the action that deletes what the dialog is about. Not shown
  /// on a phone.
  final Widget? end;

  @override
  Widget build(BuildContext context) {
    final desk = context.onDesk;
    final primary = AppButton(
      label: primaryLabel,
      onPressed: onPrimary,
      icon: desk ? primaryIcon : null,
      style: destructive ? AppButtonStyle.danger : AppButtonStyle.primary,
      loading: loading,
      expand: !desk,
    );
    // With the keyboard open a sheet has little room: only the main button stays, the rest returns with the keyboard down.
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    final secondary = secondaryLabel == null || typing
        ? null
        : AppButton(
            label: secondaryLabel!,
            onPressed: loading ? null : onSecondary,
            style: desk ? secondaryStyle : AppButtonStyle.tertiary,
            expand: !desk,
          );
    if (desk) {
      return Row(
        children: [
          Expanded(
            // Two long names that do not fit side by side stand one under the other instead of being cut.
            child: Wrap(
              spacing: Space.sm,
              runSpacing: Space.xs,
              children: [
                DialogEnterTarget(onEnter: destructive || loading ? null : onPrimary, child: primary),
                ?secondary,
              ],
            ),
          ),
          if (end != null) ...[const SizedBox(width: Space.lg), end!],
        ],
      );
    }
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

/// Makes a bottom sheet absorb the on-screen keyboard. A tall sheet keeps the height it had without the keyboard, so its
/// top edge stays put and its content shrinks (and scrolls). Where that would leave less than [comfortable] above the
/// keyboard the sheet rises instead, by as much as its content asks for: a short sheet stands whole on the keyboard, and
/// a field being typed in is not squeezed between the title and the button.
class KeyboardAnchored extends StatefulWidget {
  const KeyboardAnchored({super.key, required this.child, this.comfortable = 380});

  final Widget child;

  /// Room for the title, a text area of a few lines and the main button.
  final double comfortable;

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
    // Only a limit, not a height: what the content does not need stays the page's. The sheet itself stops at the top of
    // the screen.
    final limit = inset > 0 ? math.max(_restHeight ?? 0, inset + widget.comfortable) : double.infinity;
    // Same widget chain with or without the keyboard, so the focused field keeps its state.
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: limit),
      child: Padding(
        padding: EdgeInsets.only(bottom: inset),
        child: KeyedSubtree(key: _key, child: widget.child),
      ),
    );
  }
}

/// Bottom sheets never grow past this share of the screen height, so the page behind stays visible at the top. Only with the
/// keyboard open may one go higher (see [KeyboardAnchored]).
const double kSheetMaxHeightFactor = 0.85;

/// Pass as `constraints:` to `showModalBottomSheet` so a sheet stops at [kSheetMaxHeightFactor].
BoxConstraints sheetConstraints(BuildContext context) =>
    BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * kSheetMaxHeightFactor);

/// A bottom sheet on a phone (dragged, flung and sprung by [showElasticSheet]); on a computer the same content opens as a dialog in the middle of the window, which fades
/// in, because a panel rising from the bottom edge of a wide window is a phone's movement, not the web's. [dialogWidth] is
/// the most the dialog takes there.
Future<T?> showAdaptiveSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool useRootNavigator = false,
  bool isScrollControlled = false,
  bool useSafeArea = false,
  BoxConstraints? constraints,
  Color? backgroundColor,
  double dialogWidth = 560,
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
    constraints: BoxConstraints(maxWidth: dialogWidth, maxHeight: maxHeight),
    // The sheets' content leaves room for a drag handle at the top; a dialog has none.
    builder: (dialogContext) => Padding(padding: EdgeInsets.only(top: dialogContext.onDesk ? 0 : Space.md), child: builder(dialogContext)),
  );
}

/// The layout of a sheet, and of the dialog it is on a computer: a title, a body that scrolls, and a footer that stays. For
/// a sheet that keeps its own state (a form whose footer hangs on it); [showAppSheet] makes one from its parts.
class AppSheetFrame extends StatelessWidget {
  const AppSheetFrame({super.key, this.title, this.subtitle, this.header, required this.body, this.footer, this.onClose, this.fixedHeight = false, this.scrollKey, this.rows = false});

  /// Null for a sheet that needs no header.
  final String? title;
  final String? subtitle;

  /// Instead of the title, when a sheet needs its own top.
  final Widget? header;
  final Widget body;
  final Widget? footer;
  final VoidCallback? onClose;

  /// The sheet always takes the full allowed height instead of the height of its content, so a sheet that swaps its
  /// content (a wizard) does not jump.
  final bool fixedHeight;

  /// Changes when the body is a different page, so the scroll position starts from the top.
  final Key? scrollKey;

  /// The body is a list of rows with frames of their own: in a computer's dialog the frames reach a little past the line of
  /// the title, so that what is in them stands on it.
  final bool rows;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final desk = context.onDesk;
    final top = header ?? (title == null ? null : SheetHeader(title: title!, subtitle: subtitle, onClose: onClose));
    final line = Container(height: 1, color: desk ? c.borderHair : c.borderDefault);
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    // Tighter around the title and the button while typing: the room goes to the field.
    final gap = typing ? Space.sm : Space.lg;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: typing && !desk ? double.infinity : MediaQuery.sizeOf(context).height * kSheetMaxHeightFactor),
      child: KeyboardAnchored(
        child: Column(
          mainAxisSize: fixedHeight ? MainAxisSize.max : MainAxisSize.min,
          children: [
            if (top != null) ...[
              Padding(
                padding: desk ? const EdgeInsets.fromLTRB(Space.xl, 20, Space.xl, Space.md) : EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, gap),
                child: top,
              ),
              if (!desk) line,
            ],
            Flexible(
              fit: fixedHeight ? FlexFit.tight : FlexFit.loose,
              child: SingleChildScrollView(
                key: scrollKey,
                padding: desk
                    ? EdgeInsets.fromLTRB(Space.xl - (rows ? Space.sm : 0), top == null ? Space.xl : Space.xs, Space.xl - (rows ? Space.sm : 0), 20)
                    : EdgeInsets.fromLTRB(Space.lg, top == null ? Space.xs : Space.lg, Space.lg, Space.lg),
                child: body,
              ),
            ),
            if (footer != null) ...[
              line,
              Padding(
                padding: desk
                    ? const EdgeInsets.fromLTRB(Space.xl, 14, Space.xl, 20)
                    : EdgeInsets.fromLTRB(Space.lg, gap, Space.lg, gap + (typing ? 0 : MediaQuery.viewPaddingOf(context).bottom)),
                child: footer,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// [title] may be null for a sheet that needs no header (just the drag handle and the body).
Future<T?> showAppSheet<T>(
  BuildContext context, {
  String? title,
  String? subtitle,
  required Widget body,
  Widget? footer,
  double dialogWidth = 560,
  bool rows = false,
}) {
  return showAdaptiveSheet<T>(
    context: context,
    dialogWidth: dialogWidth,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: sheetConstraints(context),
    builder: (_) => AppSheetFrame(title: title, subtitle: subtitle, footer: footer, rows: rows, body: body),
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
    final actions = SheetActions(
      primaryLabel: confirmLabel,
      onPrimary: onConfirm,
      secondaryLabel: cancelLabel,
      onSecondary: onCancel,
      stacked: false,
      destructive: destructive,
    );
    if (context.onDesk) {
      return AppSheetFrame(
        title: title,
        subtitle: subtitle,
        onClose: onCancel,
        body: SizedBox(width: double.infinity, child: Text(body, style: AppText.bodyMedium.copyWith(color: c.textPrimary))),
        footer: actions,
      );
    }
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
        Padding(padding: const EdgeInsets.fromLTRB(Space.xl, Space.lg, Space.xl, Space.xl), child: actions),
      ],
    );
  }
}

class AppOption<T> {
  const AppOption(this.value, this.label, {this.icon, this.detail});

  final T value;
  final String label;

  /// What choosing it means: after the label on a phone, under it in the computer's dialog.
  final String? detail;
  final AppGlyph? icon;
}

/// The width of a computer's dialog that asks one thing or lists a few.
const double kSmallDialogWidth = 400;

/// One option of a single choice in a computer's dialog: a radio, the name and a line under it. The chosen one is tinted.
/// Null [onTap] while it cannot be chosen.
class AppPickRow extends StatelessWidget {
  const AppPickRow({super.key, required this.title, this.detail, this.leading, this.trailing, required this.selected, this.divider = true, this.plain = false, required this.onTap});

  final String title;
  final String? detail;

  /// Between the radio and the words: an avatar, a glyph.
  final Widget? leading;

  /// At the end of the row: a badge.
  final Widget? trailing;
  final bool selected;

  /// The hairline under it, for every row but the last.
  final bool divider;

  /// Among the other fields of a dialog, with a [detail] of a few lines: no frame and no tint, it starts and ends where they
  /// do, and the radio stands beside the name.
  final bool plain;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          inMutuallyExclusiveGroup: true,
          checked: selected,
          child: Pressable(
            onTap: onTap,
            borderRadius: Radii.inner,
            motion: PressMotion.none,
            hoverTint: !plain,
            semanticLabel: (detail ?? '').isEmpty ? title : '$title, $detail',
            builder: (_, pressed) => Container(
              constraints: const BoxConstraints(minHeight: 52),
              padding: plain ? const EdgeInsets.symmetric(vertical: 10) : const EdgeInsets.symmetric(horizontal: Space.md, vertical: 6),
              decoration: plain ? null : BoxDecoration(color: selected ? c.bgAccentSubtle : pressed ? c.bgSubtle : Colors.transparent, borderRadius: Radii.circular(Radii.inner)),
              child: Row(
                crossAxisAlignment: plain ? CrossAxisAlignment.start : CrossAxisAlignment.center,
                spacing: plain ? Space.md : 14,
                children: [
                  AppRadio(selected: selected),
                  ?leading,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: AppText.labelLarge.copyWith(color: c.textPrimary)),
                        if ((detail ?? '').isNotEmpty) Text(detail!, textDirection: wordsDirection(detail!), style: context.under.copyWith(color: c.textSecondary)),
                      ],
                    ),
                  ),
                  ?trailing,
                ],
              ),
            ),
          ),
        ),
        if (divider) Container(height: 1, margin: EdgeInsets.symmetric(horizontal: plain ? 0 : Space.sm), color: selected && !plain ? Colors.transparent : c.borderHair),
      ],
    );
  }
}

/// Sheet with a single choice; the chosen option shows a check. On a computer it is a small dialog of radio rows.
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
    dialogWidth: kSmallDialogWidth,
    rows: true,
    body: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, o) in options.indexed)
          if (AppMotion.isWide(context))
            AppPickRow(
              title: o.label,
              detail: o.detail,
              leading: o.icon == null ? null : AppGlyphIcon(o.icon!, color: c.iconSecondary),
              selected: o.value == selected,
              divider: i < options.length - 1,
              onTap: () => Navigator.of(context, rootNavigator: true).pop(o.value),
            )
          else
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
                      [o.label, ?o.detail].join(' · '),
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
