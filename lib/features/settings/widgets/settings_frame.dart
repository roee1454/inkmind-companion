import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/routing/back_navigation.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../onboarding/widgets/setup_card.dart' show SetupPageContext;
import '../settings_paths.dart';
import 'settings_line.dart';
import 'settings_workspace.dart';

export 'settings_line.dart';

/// The frame of every settings page: the one top bar (the page's name as its single tab, a back button to the settings list
/// on a sub-page, optional actions) and the body, centred and no wider than a reading column.
///
/// Back is the bar's: the button and the system back (Android back, the browser's) both pop to the page this one was opened
/// from, or go to the settings list when it was opened by address. A page that is a destination of the navigation
/// (closures, FAQ) passes `showBack: false`, like every other page of the navigation.
///
/// On a computer the page is the card beside the settings list: its name at the top, then one column at the start edge
/// ([SettingsColumn]). A page whose body keeps to that column by itself ([SettingsForm], [SectionView], [FormSkeleton],
/// [SettingsColumn]) passes [fill], so the mouse wheel works over the whole card and the save bar's line runs across it.
class SettingsPageFrame extends StatelessWidget {
  const SettingsPageFrame({
    super.key,
    required this.title,
    required this.body,
    this.actions = const [],
    this.showBack = true,
    this.backTo = SettingsPaths.home,
    this.notice,
    this.subtitle,
    this.below,
    this.fill = false,
    this.maxWidth = 720,
  });

  final String title;
  final Widget body;

  /// On a computer, a sentence under the name that says what the page is. A phone does not show it.
  final String? subtitle;

  /// A line of controls under the name, for a card too narrow to hold them beside it.
  final Widget? below;

  /// On a computer the body gets the whole card and keeps to the column itself.
  final bool fill;

  /// The page's column. A table on a computer takes more than the form column.
  final double maxWidth;

  /// Buttons at the far end of the header (an "add" button).
  final List<Widget> actions;

  /// Sub-pages of the settings go back to the list; a page of the navigation has nothing to go back to.
  final bool showBack;

  /// Where back goes when the page was opened by address and has nothing to pop to.
  final String backTo;

  /// A strip above the header row (offline).
  final Widget? notice;

  /// The page's address, when it was opened through the router (not in a bare widget test).
  static String? _path(BuildContext context) {
    try {
      return GoRouterState.of(context).uri.path;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final card = context.onCard;
    // Beside the settings list the page is a card, and what it holds keeps to a column at the start edge.
    final width = card && maxWidth <= 720 ? SettingsColumn.textWidth(context) + DeskSizes.edge * 2 : maxWidth;
    final edge = context.onDesk ? AlignmentDirectional.topStart : Alignment.topCenter;
    return Scaffold(
      backgroundColor: context.ground,
      body: DeskPage(child: Column(
        children: [
          AppTopBar(
            maxWidth: width,
            notice: notice,
            // Beside the settings list on a computer, a page opened from the list needs no way back to it.
            onBack: showBack && !(backTo == SettingsPaths.home && SettingsWorkspace.of(context))
                ? () => goBack(context, fallback: backTo)
                : null,
            title: title,
            subtitle: subtitle,
            below: below,
            tabs: [AppTabData(title)],
            index: 0,
            onChanged: (_) {},
            actions: actions,
          ),
          // Which setup stage this page belongs to, while a step it sets is still open. The list beside it has the same address.
          if (_path(context) case final path? when !card || SettingsWorkspace.of(context))
            Align(
              alignment: edge,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: width),
                child: SetupPageContext(path: path),
              ),
            ),
          Expanded(
            child: Align(
              alignment: edge,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: card && fill ? double.infinity : width),
                child: UnderTopBar(child: body),
              ),
            ),
          ),
        ],
      )),
    );
  }
}

/// A form page: the fields scroll, and the save bar waits under them. It appears when something changed (and stays while it
/// saves), so a long form never makes you scroll to the bottom to find "save", and a page nobody has touched carries no dead
/// button. Without [onSave] (a page the viewer may only read, or one that saves each change by itself) there is no bar.
///
/// On a computer it is the way to lay out any settings page: pass `fill: true` to the frame, and its children stand one
/// under the other in the column, the titled groups further apart than the fields.
class SettingsForm extends StatelessWidget {
  const SettingsForm({
    super.key,
    required this.children,
    this.onSave,
    this.dirty = false,
    this.busy = false,
    this.canSave = true,
    this.readOnly = false,
    this.onRefresh,
  });

  final List<Widget> children;
  final VoidCallback? onSave;
  final bool dirty;
  final bool busy;

  /// False while the form holds something that cannot be saved as it is (a text past its limit): the bar stays where it
  /// is and its button waits, so the way to save does not vanish while the reason is on the page.
  final bool canSave;

  /// The viewer may read but not change this page.
  final bool readOnly;

  /// On a computer, pulling the page down (on a touch screen) loads it again.
  final Future<void> Function()? onRefresh;

  /// A heading brings its own room above it, and needs none under the page's name.
  static bool _titled(Widget w) => w is FormSection || (w is SettingsGroup && w.title != null);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final card = context.onCard;
    final showBar = onSave != null && (dirty || busy);
    final save = SaveButton(dirty: dirty && canSave, busy: busy, onSave: onSave ?? () {});
    final all = [if (readOnly) const ReadOnlyNotice(), ...children];
    final onRefresh = this.onRefresh;
    Widget column() => SingleChildScrollView(
      physics: onRefresh == null ? null : const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(top: all.isNotEmpty && _titled(all.first) ? 0 : Space.sm, bottom: Space.xxl),
      child: SettingsColumn(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 20, children: all),
      ),
    );
    return Column(
      children: [
        Expanded(
          child: card
              ? onRefresh == null
                    ? column()
                    : AppRefresh(onRefresh: onRefresh, child: column())
              : SingleChildScrollView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, Space.xxl),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: Space.lg, children: all),
                ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          alignment: Alignment.bottomCenter,
          child: SizedBox(
            width: double.infinity,
            child: showBar
                ? DecoratedBox(
                    decoration: BoxDecoration(
                      color: c.bgSurface,
                      border: context.onPhone ? null : Border(top: BorderSide(color: card ? c.borderHair : c.borderDefault)),
                      boxShadow: context.onPhone ? const [BoxShadow(color: Color(0x1F0A1F4D), offset: Offset(0, -4), blurRadius: 16)] : null,
                    ),
                    child: Padding(
                      padding: card ? const EdgeInsets.symmetric(vertical: Space.md) : const EdgeInsets.all(Space.md),
                      child: card ? SettingsColumn(child: save) : save,
                    ),
                  )
                : null,
          ),
        ),
      ],
    );
  }
}

/// A part of a form under its own heading: the fields that belong together.
class FormSection extends StatelessWidget {
  const FormSection({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: context.onCard ? Space.xs : Space.sm),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.lg,
      children: [
        SectionHeader(title: title),
        ...children,
      ],
    ),
  );
}

/// What a page shows for a section that is loading, failed, or has data.
class SectionView<T> extends StatelessWidget {
  const SectionView({
    super.key,
    required this.value,
    required this.onRetry,
    required this.builder,
    this.skeleton,
    this.errorTitle = 'לא הצלחנו לטעון את ההגדרות',
  });

  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(BuildContext context, T data) builder;

  /// Placeholder while the first load runs.
  final Widget? skeleton;
  final String errorTitle;

  @override
  Widget build(BuildContext context) {
    if (value.hasValue) return builder(context, value.requireValue);
    if (value.hasError) {
      final error = value.error;
      final network = error is AppError && error.code == AppError.network.code;
      return Center(
        child: SingleChildScrollView(
          child: AppEmptyState(
            icon: AppIcons.alertCircle,
            title: errorTitle,
            description: network
                ? 'אין חיבור לשרת. בדקו את החיבור ונסו שוב.'
                : 'יש בעיה בחיבור לשרת. נסו שוב.',
            tells: network,
            actionLabel: 'ניסיון חוזר',
            onAction: onRetry,
          ),
        ),
      );
    }
    return skeleton ?? const FormSkeleton();
  }
}

/// Grey blocks where a form's fields will be.
class FormSkeleton extends StatelessWidget {
  const FormSkeleton({super.key, this.fields = 3});

  final int fields;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    physics: const NeverScrollableScrollPhysics(),
    padding: context.onCard ? const EdgeInsets.only(top: Space.sm) : const EdgeInsets.all(Space.lg),
    child: context.onCard ? SettingsColumn(child: _fields(context)) : _fields(context),
  );

  Widget _fields(BuildContext context) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.xl,
      children: [
        for (var i = 0; i < fields; i++)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Space.sm,
            children: [
              const AppSkeleton(width: 96, height: 14),
              AppSkeleton(height: Sizes.controlMd, radius: context.onCard ? Radii.inner : Radii.md),
            ],
          ),
      ],
    );
}

/// What an artist reads on a page they may read but not change: a strip, or on a computer a quiet sentence. It is the first
/// thing in the page and scrolls away.
class ReadOnlyNotice extends StatelessWidget {
  const ReadOnlyNotice({super.key});

  static const _text = 'רק בעלים ומנהלים יכולים לשנות את ההגדרות האלה.';

  @override
  Widget build(BuildContext context) => context.onCard
      ? Text(_text, style: context.under.copyWith(color: context.colors.textSecondary))
      : AppBanner(message: context.onPhone ? 'לצפייה בלבד. רק בעלים ומנהלים משנים.' : _text, tone: FeedbackTone.neutral);
}

/// The surface everything on a settings page sits on: a rounded, outlined panel. On a computer the page is a card already,
/// and nothing in it has a surface of its own.
BoxDecoration settingsPanel(BuildContext context) {
  if (context.onCard || (context.onPhone && !phoneGroupsRaised)) return const BoxDecoration();
  if (context.onPhone) return phoneCard(context);
  final c = context.colors;
  return BoxDecoration(
    color: c.bgSurface,
    borderRadius: Radii.circular(Radii.lg),
    border: Border.all(color: c.borderDefault),
  );
}

/// One panel with its content padded: the status of a thing, a fact, a switch.
class SettingsCard extends StatelessWidget {
  const SettingsCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Space.lg),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: context.onCard || (context.onPhone && !phoneGroupsRaised) ? padding.resolve(Directionality.of(context)).copyWith(left: 0, right: 0) : padding,
    decoration: settingsPanel(context),
    child: child,
  );
}

/// Rows grouped under a small heading in one inset panel, with a hairline between them. [inset] pads rows that are not list
/// rows (a fact, a field) to the same edge as a list row's content.
///
/// On a computer there is no panel: the rows stand straight on the page's card, start and end where its text does
/// ([FlushRows]), and [inset] means nothing.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({
    super.key,
    this.title,
    required this.children,
    this.footer,
    this.intro,
    this.inset = false,
    this.margin = const EdgeInsets.fromLTRB(Space.lg, Space.xl, Space.lg, 0),
  });

  final String? title;
  final List<Widget> children;

  /// A line of small print under the panel.
  final String? footer;

  /// On a computer, a line under the heading that explains the rows before they are read. A phone does not show it.
  final String? intro;
  final bool inset;

  /// Around the group: room for a list that has none of its own; a form passes zero.
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final card = context.onCard;
    final phone = context.onPhone;
    final plain = card || (phone && !phoneGroupsRaised);
    final around = margin.resolve(Directionality.of(context));
    return Padding(
      // On a card everything stands on one edge; the room above a heading is counted from its words.
      padding: !card
          ? around
          : around.copyWith(
              left: around.left > 0 ? DeskSizes.edge : 0,
              right: around.right > 0 ? DeskSizes.edge : 0,
              top: around.top == 0 && title != null ? Space.xs : around.top,
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.xs),
              child: SectionHeader(title: title!),
            ),
          if (card && intro != null)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.xs),
              child: Text(intro!, style: context.under.copyWith(color: c.textSecondary)),
            ),
          DecoratedBox(
            decoration: settingsPanel(context),
            child: ClipRRect(
              borderRadius: Radii.circular(plain ? 0 : Radii.lg - 1),
              child: plain
                  ? FlushRows(child: _rows(phone ? c.borderDefault : c.borderHair))
                  : _rows(c.borderDefault, sides: inset ? Space.lg : 0),
            ),
          ),
          if (footer != null && !phone)
            Padding(
              padding: EdgeInsets.fromLTRB(card ? 0 : Space.xs, Space.sm, card ? 0 : Space.xs, 0),
              child: Text(
                footer!,
                style: context.under.copyWith(color: c.textSecondary),
              ),
            ),
        ],
      ),
    );
  }

  Widget _rows(Color line, {double sides = 0}) => Column(
    children: [
      for (final (i, child) in children.indexed) ...[
        if (i > 0) Container(height: 1, color: line),
        sides > 0 ? Padding(padding: EdgeInsets.symmetric(horizontal: sides), child: child) : child,
      ],
    ],
  );
}

/// A row of the settings list: an icon, the name, a line under it and, on the far side, the state of that setting.
class SettingsNavRow extends StatelessWidget {
  const SettingsNavRow({
    super.key,
    this.icon,
    this.leading,
    required this.title,
    this.subtitle,
    this.status,
    this.onTap,
    this.selected = false,
    this.subtitleMaxLines = 1,
    this.dense = false,
  });

  final AppGlyph? icon;

  /// Lines the subtitle may take, as for [AppListRow].
  final int subtitleMaxLines;

  /// A lower row, for the list beside the open page in a low window.
  final bool dense;

  /// The page this row opens is the one beside the list.
  final bool selected;

  /// Shown inside the round leading container instead of [icon], e.g. a brand mark. One of the two is required.
  final Widget? leading;
  final String title;
  final String? subtitle;

  /// A badge, a skeleton while loading, or nothing.
  final Widget? status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    assert(
      icon != null || leading != null,
      'SettingsNavRow needs an icon or a leading widget',
    );
    final c = context.colors;
    final card = context.onCard;
    final phone = context.onPhone;
    return AppListRow(
      title: title,
      subtitle: phone ? null : subtitle,
      subtitleMaxLines: subtitleMaxLines,
      showDivider: false,
      dense: dense,
      selected: selected,
      onTap: onTap,
      // On a phone the sign stands on the page itself.
      leading: phone
          ? SizedBox(
              width: 32,
              child: leading == null ? AppGlyphIcon(icon!, size: 26, color: c.textBrand) : Transform.scale(scale: 1.3, child: leading),
            )
          : Container(
        width: card ? 36 : Sizes.controlSm,
        height: card ? 36 : Sizes.controlSm,
        decoration: BoxDecoration(
          color: card ? c.bgAccentSubtle : c.bgSubtle,
          shape: card ? BoxShape.rectangle : BoxShape.circle,
          borderRadius: card ? Radii.circular(Radii.md) : null,
        ),
        child: leading ?? (icon == null ? null : AppGlyphIcon(icon!, size: 20, color: card ? c.textBrand : c.iconSecondary)),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ?status,
          // Beside the page it opens, the tint of the open row says that rows lead there.
          if (onTap != null && (!card || FlushRows.of(context))) ...[
            const SizedBox(width: Space.sm),
            // chevron_right mirrors itself in right-to-left, so it points toward the end of the row (left in Hebrew).
            AppGlyphIcon(AppIcons.forward, color: c.iconSecondary),
          ],
        ],
      ),
    );
  }
}

/// The state of a row that is in order, said quietly: plain text, no pill. Only what is left to do is a badge.
class SettingsStateText extends StatelessWidget {
  const SettingsStateText(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Text(
    label,
    style: context.under.copyWith(color: context.colors.textSecondary),
  );
}

/// A grey placeholder where a row's badge will be.
class StatusSkeleton extends StatelessWidget {
  const StatusSkeleton({super.key});

  @override
  Widget build(BuildContext context) =>
      const AppSkeleton(width: 56, height: 24, radius: Radii.full);
}

/// Latin text (links, ids, phone numbers) inside a right-to-left page: it reads left to right and stays on one line.
class LtrText extends StatelessWidget {
  const LtrText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style:
          style ??
          AppText.labelLarge.copyWith(color: context.colors.textPrimary),
    ),
  );
}

/// A choice from a short list, said as a field: the current answer on the face, a sheet to change it. On a computer it is
/// a line of the page with a [SettingsSelect] at its end.
class ChoiceField<T> extends StatelessWidget {
  const ChoiceField({
    super.key,
    required this.label,
    required this.title,
    required this.options,
    required this.value,
    required this.onChanged,
    this.helper,
    this.errorText,
    this.enabled = true,
    this.placeholder = 'לא נבחר',
  });

  final String label;

  /// The title of the sheet.
  final String title;
  final List<AppOption<T>> options;
  final T value;
  final ValueChanged<T> onChanged;
  final String? helper;
  final String? errorText;
  final bool enabled;
  final String placeholder;

  @override
  Widget build(BuildContext context) {
    if (context.onCard) {
      return SettingsLine(
        title: label,
        note: errorText ?? helper,
        noteTone: errorText == null ? null : StatusTone.danger,
        control: SettingsSelect<T>(
          label: label,
          options: [for (final o in options) (o.label, o.value)],
          value: value,
          hint: placeholder,
          onChanged: enabled ? onChanged : null,
        ),
      );
    }
    final current = options.where((o) => o.value == value).firstOrNull;
    return AppSelectField(
      label: label,
      value: current?.label,
      hint: placeholder,
      helper: helper,
      errorText: errorText,
      enabled: enabled,
      onTap: !enabled
          ? null
          : () async {
              final picked = await showAppOptionsSheet<T>(
                context,
                title: title,
                options: options,
                selected: value,
              );
              if (picked != null && picked != value) onChanged(picked);
            },
    );
  }
}

/// "Switch + what it does": one panel, the switch at its end. On a computer, a line of the page.
class SwitchRow extends StatelessWidget {
  const SwitchRow({
    super.key,
    required this.title,
    this.description,
    this.detail,
    required this.value,
    required this.onChanged,
  });

  final String title;

  /// Explains the switch; left out on a phone.
  final String? description;

  /// Something about this very item, such as the date of a holiday; shown everywhere.
  final String? detail;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    if (context.onCard) {
      return SettingsLine(title: title, note: description ?? detail, control: AppSwitch(value: value, semanticLabel: title, onChanged: onChanged));
    }
    final c = context.colors;
    return SettingsCard(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.lg,
        vertical: Space.md,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppText.labelLarge.copyWith(color: c.textPrimary),
                ),
                if (detail ?? context.explain(description) case final under?)
                  Text(
                    under,
                    style: context.under.copyWith(color: c.textSecondary),
                  ),
              ],
            ),
          ),
          const SizedBox(width: Space.md),
          AppSwitch(value: value, semanticLabel: title, onChanged: onChanged),
        ],
      ),
    );
  }
}

/// The save button of a form page, in the bar under the fields.
class SaveButton extends StatelessWidget {
  const SaveButton({
    super.key,
    required this.dirty,
    required this.busy,
    required this.onSave,
    this.label = 'שמירה',
  });

  final bool dirty;
  final bool busy;
  final VoidCallback onSave;
  final String label;

  @override
  Widget build(BuildContext context) {
    final card = context.onCard;
    final button = AppButton(
      label: busy ? 'שומרים…' : label,
      expand: !card,
      loading: busy,
      onPressed: dirty && !busy ? onSave : null,
    );
    return card ? Align(alignment: AlignmentDirectional.centerStart, child: button) : button;
  }
}

/// A brand logo in its own colors, for the round leading slot of a [SettingsNavRow] (the settings list, the setup sheet).
class SettingsBrandMark extends StatelessWidget {
  const SettingsBrandMark(this.asset, this.label, {super.key});

  final String asset;
  final String label;

  @override
  Widget build(BuildContext context) => Center(
    child: SvgPicture.asset(asset, width: 20, height: 20, semanticsLabel: label),
  );
}
