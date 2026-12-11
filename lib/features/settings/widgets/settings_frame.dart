import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../settings_paths.dart';

/// The frame of every settings page: a header (back to the settings list, the title, optional actions) and the body,
/// centred and no wider than a reading column.
class SettingsPageFrame extends StatelessWidget {
  const SettingsPageFrame({super.key, required this.title, required this.body, this.actions = const [], this.showBack = true, this.notice});

  final String title;
  final Widget body;

  /// Buttons at the far end of the header (an "add" button).
  final List<Widget> actions;

  /// Settings sub-pages go back to the list; a page opened from the navigation (closures, FAQ) has nothing to go back to.
  final bool showBack;

  /// A strip under the header (offline, read-only).
  final Widget? notice;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      backgroundColor: c.bgCanvas,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: [
                SizedBox(
                  height: 72,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Space.lg),
                    child: Row(
                      children: [
                        if (showBack)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: Space.sm),
                            // chevron_left mirrors itself in right-to-left, so it points to the start of the line: back.
                            child: AppIconButton(icon: AppIcons.chevronLeft, semanticLabel: 'חזרה להגדרות', onPressed: () => goBackToSettings(context)),
                          ),
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.titleLarge.copyWith(color: c.textPrimary),
                          ),
                        ),
                        ...actions,
                      ],
                    ),
                  ),
                ),
                ?notice,
                Expanded(child: body),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void goBackToSettings(BuildContext context) => context.canPop() ? context.pop() : context.go(SettingsPaths.home);

/// A form page's scrolling body: padded, with room for the keyboard.
class SettingsForm extends StatelessWidget {
  const SettingsForm({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
    padding: EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, Space.xxl + MediaQuery.viewInsetsOf(context).bottom),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: Space.lg, children: children),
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
            description: network ? 'אין חיבור לשרת. בדקו את החיבור ונסו שוב.' : 'יש בעיה בחיבור לשרת. נסו שוב.',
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
    padding: const EdgeInsets.all(Space.lg),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.xl,
      children: [
        for (var i = 0; i < fields; i++)
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Space.sm,
            children: [
              AppSkeleton(width: 96, height: 14),
              AppSkeleton(height: Sizes.controlMd, radius: Radii.md),
            ],
          ),
        const AppSkeleton(height: Sizes.controlMd, radius: Radii.md),
      ],
    ),
  );
}

/// The strip an artist sees on a page they may read but not change.
class ReadOnlyNotice extends StatelessWidget {
  const ReadOnlyNotice({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.md),
    child: AppBanner(message: 'רק בעלים ומנהלים יכולים לשנות את ההגדרות האלה.', tone: FeedbackTone.neutral),
  );
}

/// A row of the settings list: an icon, the name, a line under it and, on the far side, the state of that setting.
class SettingsNavRow extends StatelessWidget {
  const SettingsNavRow({super.key, required this.icon, required this.title, this.subtitle, this.status, this.onTap, this.showDivider = true});

  final IconData icon;
  final String title;
  final String? subtitle;

  /// A badge, a skeleton while loading, or nothing.
  final Widget? status;
  final VoidCallback? onTap;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppListRow(
      title: title,
      subtitle: subtitle,
      showDivider: showDivider,
      onTap: onTap,
      leading: Container(
        width: Sizes.controlSm,
        height: Sizes.controlSm,
        decoration: BoxDecoration(color: c.bgAccentSubtle, shape: BoxShape.circle),
        child: Icon(icon, size: 20, color: c.textBrand),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ?status,
          if (onTap != null) ...[
            const SizedBox(width: Space.sm),
            // chevron_right mirrors itself in right-to-left, so it points toward the end of the row (left in Hebrew).
            Icon(AppIcons.chevronRight, color: c.iconSecondary),
          ],
        ],
      ),
    );
  }
}

/// A grey placeholder where a row's badge will be.
class StatusSkeleton extends StatelessWidget {
  const StatusSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const AppSkeleton(width: 56, height: 24, radius: Radii.full);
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
      style: style ?? AppText.labelLarge.copyWith(color: context.colors.textPrimary),
    ),
  );
}

/// A choice from a short list, said as a field: the current answer on the face, a sheet to change it.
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
              final picked = await showAppOptionsSheet<T>(context, title: title, options: options, selected: value);
              if (picked != null && picked != value) onChanged(picked);
            },
    );
  }
}

/// "Switch + what it does" line of a form.
class SwitchRow extends StatelessWidget {
  const SwitchRow({super.key, required this.title, required this.description, required this.value, required this.onChanged});

  final String title;
  final String description;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppText.labelLarge.copyWith(color: c.textPrimary)),
              Text(description, style: AppText.bodySmall.copyWith(color: c.textSecondary)),
            ],
          ),
        ),
        const SizedBox(width: Space.md),
        AppSwitch(value: value, semanticLabel: title, onChanged: onChanged),
      ],
    );
  }
}

/// The save button of a form page: only lit when something changed.
class SaveButton extends StatelessWidget {
  const SaveButton({super.key, required this.dirty, required this.busy, required this.onSave, this.label = 'שמירה'});

  final bool dirty;
  final bool busy;
  final VoidCallback onSave;
  final String label;

  @override
  Widget build(BuildContext context) => AppButton(label: busy ? 'שומרים…' : label, expand: true, loading: busy, onPressed: dirty && !busy ? onSave : null);
}
