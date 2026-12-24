import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import 'settings_frame.dart';

/// One row of the permissions page: what it is, in a line what it means right now, and on the far side its state. Every
/// permission (notifications, biometrics, and whatever comes next) is one of these, so the page reads like the settings list.
///
/// A state that is in order is quiet text; only what is left to do (off, blocked) is a badge. What can be done goes under the
/// text as buttons, and long help text hides behind [help] instead of filling the page.
class PermissionRow extends StatefulWidget {
  const PermissionRow({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
    this.phoneText,
    this.state,
    this.trailing,
    this.help,
    this.helpLabel = 'איך משנים?',
    this.children = const [],
  });

  final AppGlyph icon;
  final String title;

  /// What it means right now, one or two lines.
  final String text;

  /// The same on a phone, only where there is something to do about it; without it the name and the state say it all.
  final String? phoneText;

  /// The state, only when there is one to say.
  final ({String label, StatusTone tone})? state;

  /// Replaces the state on the far side, for a row that is itself a control (a switch).
  final Widget? trailing;

  /// Longer instructions, closed until asked for.
  final String? help;
  final String helpLabel;

  /// What can be done: buttons, and for biometrics the devices that have it.
  final List<Widget> children;

  @override
  State<PermissionRow> createState() => _PermissionRowState();
}

class _PermissionRowState extends State<PermissionRow> {
  bool _helpOpen = false;

  Widget? _state() {
    final state = widget.state;
    if (state == null) return null;
    final loud = state.tone == StatusTone.warning || state.tone == StatusTone.danger;
    return loud
        ? StatusBadge(label: state.label, tone: state.tone, dot: false)
        : SettingsStateText(state.label);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final trailing = widget.trailing ?? _state();
    final help = widget.help;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.groupInset, vertical: context.onPhone ? Space.md : Space.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.md,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (context.onPhone)
                SizedBox(width: 32, height: Sizes.controlSm, child: AppGlyphIcon(widget.icon, size: 26, color: c.textBrand))
              else
                Container(
                  width: Sizes.controlSm,
                  height: Sizes.controlSm,
                  decoration: BoxDecoration(color: c.bgSubtle, shape: BoxShape.circle),
                  child: AppGlyphIcon(widget.icon, size: 20, color: c.iconSecondary),
                ),
              const SizedBox(width: Space.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: Sizes.controlSm),
                      child: Row(
                        children: [
                          Expanded(child: Text(widget.title, style: AppText.labelLarge.copyWith(color: c.textPrimary))),
                          if (trailing != null) ...[const SizedBox(width: Space.md), trailing],
                        ],
                      ),
                    ),
                    if (context.onPhone ? widget.phoneText : widget.text case final text?)
                      Text(text, style: context.under.copyWith(color: c.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
          ...widget.children,
          if (help != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
            Pressable(
              onTap: () => setState(() => _helpOpen = !_helpOpen),
              borderRadius: Radii.sm,
              semanticLabel: widget.helpLabel,
              builder: (_, _) => Padding(
                padding: const EdgeInsets.symmetric(vertical: Space.xs),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: Space.xs,
                  children: [
                    Text(widget.helpLabel, style: AppText.labelMedium.copyWith(color: c.textLink)),
                    AnimatedRotation(
                      turns: _helpOpen ? 0.5 : 0,
                      duration: const Duration(milliseconds: 180),
                      child: AppGlyphIcon(AppIcons.chevronDown, size: 18, color: c.textLink),
                    ),
                  ],
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: _helpOpen
                  ? Text(help, style: context.under.copyWith(color: c.textSecondary))
                  : const SizedBox(width: double.infinity),
            ),
              ],
            ),
        ],
      ),
    );
  }
}
