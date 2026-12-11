import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../customers/logic/customer_format.dart' show lostReasonLabel, shekels, stageLabel, stageTone;
import '../data/project_models.dart';
import '../logic/project_format.dart';

/// One project of the board, as compact as a list row. Three lines, always: the project (and what is owed on it, the one
/// figure that asks for action, as the only filled shape of the card), who it is for and how far along, and where it stands
/// (the stage, then the single thing that needs attention: the next appointment or why it was lost).
/// The quote, the money and the history live in the project's own page.
class ProjectCard extends StatelessWidget {
  const ProjectCard({super.key, required this.project, required this.onTap, this.selected = false});
  final ProjectRow project;
  final VoidCallback onTap;

  /// The open project of the desktop split.
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final p = project;
    final progress = p.closed ? null : progressLabel(p);
    final who = customerLabel(p.customerName, p.customerPhone);
    final owed = p.due > 0;
    final balance = owed
        ? 'חייב ₪${shekels(p.due)}'
        : p.credit > 0
        ? 'זכות ₪${shekels(p.credit)}'
        : null;
    final lostNote = p.lostNote?.trim();
    final note = p.stage == 'lost'
        ? Text(
            'סיבה: ${lostReasonLabel(p.lostReason)}${lostNote == null || lostNote.isEmpty ? '' : ' · $lostNote'}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.bodySmall.copyWith(color: c.textSecondary),
          )
        : p.nextAppointmentAt != null && !p.closed
        ? _Meta(AppIcons.calendar, whenText(p.nextAppointmentAt!), c.textSecondary)
        : p.closed && p.stageChangedAt != null
        ? Text(agoText(p.stageChangedAt!), style: AppText.bodySmall.copyWith(color: c.textTertiary))
        : null;
    return Pressable(
      onTap: onTap,
      borderRadius: Radii.lg,
      semanticLabel: '${p.title}, ${stageLabel(p.stage)}${balance == null ? '' : ', $balance'}',
      builder: (_, pressed) => Container(
        padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.md),
        decoration: BoxDecoration(
          color: pressed ? c.bgSubtle : c.bgSurface,
          borderRadius: Radii.circular(Radii.lg),
          border: Border.all(color: selected ? c.borderFocus : c.borderDefault, width: selected ? Strokes.thick : Strokes.thin),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppAvatar(initials: rowInitials(p.customerName), size: AvatarSize.medium),
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(p.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.labelLarge.copyWith(color: c.textPrimary)),
                      ),
                      if (balance != null) ...[
                        const SizedBox(width: Space.sm),
                        _Pill(owed ? c.bgDangerSubtle : c.bgSuccessSubtle, owed ? c.textDanger : c.textSuccess, balance),
                      ],
                    ],
                  ),
                  Text(
                    progress == null ? who : '$who · $progress',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.bodySmall.copyWith(color: c.textSecondary),
                  ),
                  const SizedBox(height: Space.sm),
                  Wrap(
                    spacing: Space.md,
                    runSpacing: Space.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [_Stage(stageLabel(p.stage), stageTone(p.stage)), ?note],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Where a project stands: a coloured dot and the stage's name, with no fill, so a row of cards does not read as a row of
/// pills.
class _Stage extends StatelessWidget {
  const _Stage(this.label, this.tone);
  final String label;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = switch (tone) {
      StatusTone.neutral => c.textSecondary,
      StatusTone.info => c.textLink,
      StatusTone.success => c.textSuccess,
      StatusTone.warning => c.textWarning,
      StatusTone.danger => c.textDanger,
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: Space.xs + Space.xxs),
        Text(label, style: AppText.labelSmall.copyWith(color: color)),
      ],
    );
  }
}

/// A small icon and a short text, for the one line of a card that needs attention.
class _Meta extends StatelessWidget {
  const _Meta(this.icon, this.text, this.color);
  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: Sizes.iconSm, color: color),
      const SizedBox(width: Space.xs),
      Flexible(
        child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.labelSmall.copyWith(color: color)),
      ),
    ],
  );
}

/// A short text on a tinted pill, for the one figure of a card that asks for action (what is owed).
class _Pill extends StatelessWidget {
  const _Pill(this.bg, this.fg, this.text);
  final Color bg;
  final Color fg;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: Space.sm + Space.xxs, vertical: Space.xxs),
    decoration: BoxDecoration(color: bg, borderRadius: Radii.circular(Radii.full)),
    child: Text(text, maxLines: 1, style: AppText.labelSmall.copyWith(color: fg)),
  );
}

/// Placeholder shaped like a [ProjectCard] while the board loads.
class ProjectCardSkeleton extends StatelessWidget {
  const ProjectCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(color: c.bgSurface, borderRadius: Radii.circular(Radii.lg), border: Border.all(color: c.borderDefault)),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSkeleton.circle(size: 40),
          SizedBox(width: Space.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [AppSkeleton.line(width: 160), SizedBox(height: Space.sm), AppSkeleton.line(width: 110), SizedBox(height: Space.sm), AppSkeleton.line(width: 80)],
          ),
        ],
      ),
    );
  }
}

/// A customer who never asked to book.
class LeadTile extends StatelessWidget {
  const LeadTile({super.key, required this.lead, required this.onTap, required this.sourceText});
  final LeadRow lead;
  final VoidCallback onTap;

  /// The source in Hebrew, or null when unknown.
  final String? sourceText;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final name = customerLabel(lead.name, lead.phone);
    return AppListRow(
      title: name,
      subtitle: [if (lead.name?.trim().isNotEmpty == true) _phone(lead.phone), ?sourceText].join(' · '),
      leading: AppAvatar(initials: rowInitials(lead.name)),
      trailing: Text(agoText(lead.updatedAt), style: AppText.caption.copyWith(color: c.textTertiary)),
      showChevron: true,
      onTap: onTap,
    );
  }

  String _phone(String p) => customerLabel(null, p);
}

/// A titled group of rows on a card, hairlines between the rows.
class InfoCard extends StatelessWidget {
  const InfoCard({super.key, required this.rows});
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Space.lg),
      decoration: BoxDecoration(color: c.bgSurface, border: Border.all(color: c.borderDefault), borderRadius: Radii.circular(Radii.lg)),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[if (i > 0) Container(height: 1, color: c.borderDefault), rows[i]],
        ],
      ),
    );
  }
}

/// A note with an optional action: "waiting for the customer", "this customer has an appointment in another project".
class ActionPanel extends StatelessWidget {
  const ActionPanel({super.key, required this.title, required this.description, this.actionLabel, this.onAction});
  final String title;
  final String description;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(Space.lg),
      decoration: BoxDecoration(color: c.bgAccentSubtle, borderRadius: Radii.circular(Radii.lg)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: AppText.labelLarge.copyWith(color: c.textPrimary)),
          const SizedBox(height: Space.xs),
          Text(description, style: AppText.bodySmall.copyWith(color: c.textSecondary)),
          if (actionLabel != null) ...[
            const SizedBox(height: Space.md),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppButton(label: actionLabel!, size: AppButtonSize.small, onPressed: onAction),
            ),
          ],
        ],
      ),
    );
  }
}

/// An appointment on the project's timeline.
class ApptTile extends StatelessWidget {
  const ApptTile({super.key, required this.appt, required this.onTap});
  final ProjectAppt appt;

  /// Null when the viewer may not edit the project.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dim = appt.status == 'cancelled' || appt.status == 'no_show';
    final tone = switch (appt.status) {
      'confirmed' => StatusTone.success,
      'cancelled' || 'no_show' => StatusTone.danger,
      'completed' => StatusTone.neutral,
      _ => StatusTone.warning,
    };
    return Pressable(
      onTap: onTap,
      borderRadius: Radii.lg,
      semanticLabel: '${apptLabel(appt)}, ${whenText(appt.start)}',
      builder: (_, pressed) => Container(
        padding: const EdgeInsets.all(Space.lg),
        decoration: BoxDecoration(
          color: pressed ? c.bgSubtle : c.bgSurface,
          borderRadius: Radii.circular(Radii.lg),
          border: Border.all(color: c.borderDefault),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: c.bgSubtle, shape: BoxShape.circle),
              child: Icon(AppIcons.calendar, size: 20, color: c.iconSecondary),
            ),
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(apptLabel(appt), style: AppText.labelLarge.copyWith(color: dim ? c.textTertiary : c.textPrimary, height: 1.375)),
                  Text(whenText(appt.start), style: AppText.bodySmall.copyWith(color: c.textSecondary)),
                ],
              ),
            ),
            StatusBadge(label: apptStatusLabel(appt.status), tone: tone),
          ],
        ),
      ),
    );
  }
}

/// One choice in a sheet (a lost reason, an appointment to attach, a project to move to).
class OptionTile extends StatelessWidget {
  const OptionTile({super.key, required this.title, required this.selected, required this.onTap, this.subtitle, this.leading});
  final String title;
  final String? subtitle;
  final IconData? leading;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.sm),
      child: Pressable(
        onTap: onTap,
        borderRadius: Radii.md,
        semanticLabel: title,
        builder: (_, pressed) => Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.sm),
          decoration: BoxDecoration(
            color: selected ? c.bgAccentSubtle : (pressed ? c.bgSubtle : c.bgSurface),
            borderRadius: Radii.circular(Radii.md),
            border: Border.all(color: selected ? c.borderFocus : c.borderDefault, width: selected ? Strokes.thick : Strokes.thin),
          ),
          child: Row(
            children: [
              if (leading != null) ...[Icon(leading, color: c.iconSecondary), const SizedBox(width: Space.md)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppText.labelMedium.copyWith(color: c.textPrimary)),
                    if (subtitle != null) Text(subtitle!, style: AppText.caption.copyWith(color: c.textSecondary)),
                  ],
                ),
              ),
              if (selected) Icon(AppIcons.check, color: c.textBrand),
            ],
          ),
        ),
      ),
    );
  }
}
