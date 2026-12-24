import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../notifications/state/notifications_state.dart';
import '../../team/data/team_models.dart';
import '../../team/state/team_state.dart';
import '../logic/notification_choice_words.dart';
import 'settings_frame.dart';

/// One member's notification choice: whether anything is pushed to their devices, and which notifications reach them.
/// A tap shows at once and saves at once; when the server refuses, the mark goes back and the reason is said.
class NotificationChoicePanel extends ConsumerStatefulWidget {
  const NotificationChoicePanel({super.key, required this.member, required this.self});

  final TeamMember member;

  /// The member chooses for themselves, so the words say "mine". False where an owner or admin chooses for them.
  final bool self;

  @override
  ConsumerState<NotificationChoicePanel> createState() => _NotificationChoicePanelState();
}

class _NotificationChoicePanelState extends ConsumerState<NotificationChoicePanel> {
  /// What was tapped and is still on its way to the server, shown instead of the saved value.
  bool? _enabled;
  NotificationLevel? _level;

  /// Counts the saves of each control, so an earlier answer does not undo the mark of a later tap.
  int _enabledSaves = 0;
  int _levelSaves = 0;

  Future<void> _setEnabled(bool enabled) async {
    final save = ++_enabledSaves;
    setState(() => _enabled = enabled);
    await _send(() => ref.read(teamListProvider.notifier).save(widget.member.id, notificationsEnabled: enabled));
    if (mounted && save == _enabledSaves) setState(() => _enabled = null);
  }

  Future<void> _setLevel(NotificationLevel level) async {
    final save = ++_levelSaves;
    setState(() => _level = level);
    final saved = await _send(() => ref.read(teamListProvider.notifier).save(widget.member.id, notificationLevel: level));
    if (!mounted) return;
    if (save == _levelSaves) setState(() => _level = null);
    // The level decides what the member's own list holds.
    if (saved && widget.self) {
      ref.invalidate(notificationListProvider);
      ref.invalidate(unreadCountsProvider);
    }
  }

  Future<bool> _send(Future<void> Function() save) async {
    try {
      await save();
      return true;
    } on AppError catch (e) {
      if (mounted) AppToast.show(context, e.message, tone: FeedbackTone.danger);
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final member = widget.member;
    final enabled = _enabled ?? member.notificationsEnabled;
    final level = _level ?? member.notificationLevel;
    final other = widget.self ? null : firstNameOf(member.name);
    final manager = member.role != StaffRole.staff;
    if (context.onCard) {
      final master = SwitchRow(
        title: 'לקבל התראות',
        description: switchText(enabled: enabled, other: other),
        value: enabled,
        onChanged: _setEnabled,
      );
      final levels = [
        for (final option in NotificationLevel.values)
          _LevelLine(
            title: levelTitle(option, other: other),
            description: levelDescription(option, manager: manager, other: other),
            selected: option == level,
            onTap: option == level ? null : () => _setLevel(option),
          ),
      ];
      if (!widget.self) return SettingsGroup(margin: EdgeInsets.zero, children: [master, ...levels]);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 20,
        children: [
          master,
          SettingsGroup(title: 'מה מגיע אליי', intro: notificationChoiceRule, margin: EdgeInsets.zero, children: levels),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.lg,
      children: [
        _framed(
          SettingsGroup(
            margin: EdgeInsets.zero,
            children: [
              AppListRow(
                title: 'לקבל התראות',
                subtitle: context.explain(switchText(enabled: enabled, other: other)),
                subtitleMaxLines: 2,
                showDivider: false,
                onTap: () => _setEnabled(!enabled),
                leading: widget.self && !context.onPhone
                    ? Container(
                        width: Sizes.controlSm,
                        height: Sizes.controlSm,
                        decoration: BoxDecoration(color: c.bgSubtle, shape: BoxShape.circle),
                        child: AppGlyphIcon(AppIcons.bell, size: 20, color: c.iconSecondary),
                      )
                    : null,
                trailing: AppSwitch(value: enabled, semanticLabel: 'לקבל התראות', onChanged: _setEnabled),
              ),
            ],
          ),
        ),
        _framed(
          SettingsGroup(
            title: widget.self ? 'מה מגיע אליי' : null,
            margin: EdgeInsets.zero,
            footer: widget.self ? notificationChoiceRule : null,
            children: [
              for (final option in NotificationLevel.values)
                _LevelRow(
                  title: levelTitle(option, other: other),
                  description: levelDescription(option, manager: manager, other: other),
                  selected: option == level,
                  onTap: option == level ? null : () => _setLevel(option),
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// In the sheet the panels are white on white and their rows cover the panel's own hairline, so it is drawn over them.
  Widget _framed(SettingsGroup group) => widget.self || (context.onPhone && !phoneGroupsRaised)
      ? group
      : DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: Radii.circular(Radii.lg),
            border: Border.all(color: context.colors.borderDefault),
          ),
          child: group,
        );
}

/// One level: its mark, its name and what it brings.
class _LevelRow extends StatelessWidget {
  const _LevelRow({required this.title, required this.description, required this.selected, required this.onTap});

  final String title;
  final String description;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: Pressable(
        onTap: onTap,
        borderRadius: Radii.none,
        motion: PressMotion.none,
        semanticLabel: title,
        builder: (_, pressed) => Container(
          color: pressed ? c.bgSubtle : c.bgSurface,
          padding: EdgeInsets.symmetric(horizontal: context.groupInset, vertical: Space.lg),
          child: Row(
            crossAxisAlignment: context.onPhone ? CrossAxisAlignment.center : CrossAxisAlignment.start,
            children: [
              AppRadio(selected: selected),
              const SizedBox(width: Space.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: Space.xxs,
                  children: [
                    Text(title, style: AppText.labelLarge.copyWith(color: c.textPrimary)),
                    if (context.explain(description) case final text?) Text(text, style: context.under.copyWith(color: c.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One level on a computer: a line of the page that lights up under the mouse.
class _LevelLine extends StatelessWidget {
  const _LevelLine({required this.title, required this.description, required this.selected, required this.onTap});

  final String title;
  final String description;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: HoverLit(
        enabled: onTap != null,
        builder: (context, lit) => Pressable(
          onTap: onTap,
          borderRadius: Radii.sm,
          motion: PressMotion.none,
          hoverTint: false,
          semanticLabel: title,
          builder: (_, _) => Padding(
            padding: const EdgeInsets.symmetric(vertical: Space.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppRadio(selected: selected),
                const SizedBox(width: Space.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppText.labelLarge.copyWith(color: lit ? c.textLink : c.textPrimary, height: 1.375)),
                      Text(description, style: context.under.copyWith(color: c.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
