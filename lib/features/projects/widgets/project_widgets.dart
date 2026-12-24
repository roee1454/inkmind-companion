import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../customers/logic/customer_format.dart' show lostReasonLabel, shekels, stageLabel, stageTone;
import '../data/project_models.dart';
import '../logic/project_format.dart';
import '../../customers/state/customers_state.dart' show blacklistOfProvider;
import '../../customers/widgets/blacklist_widgets.dart' show CustomerAvatar;

/// One project of the board, as compact as a list row. Three lines, always: the project (and what is owed on it, the one
/// figure that asks for action, as the only filled shape of the card), who it is for and how far along, and where it stands
/// (the stage, then the single thing that needs attention: the next appointment or why it was lost).
/// The quote, the money and the history live in the project's own page.
///
/// On a computer's card it is a row of the list instead: no frame, the stage as a badge at the end of the name's line, and
/// what is owed at the end of the customer's.
class ProjectCard extends StatelessWidget {
  const ProjectCard({
    super.key,
    required this.project,
    required this.onTap,
    this.onCloseSession,
    this.selected = false,
    this.questionWaiting = false,
  });
  final ProjectRow project;
  final VoidCallback onTap;

  /// The customer asked something the bot parked for staff, still unanswered. It is the card's line of attention unless
  /// an appointment is less than a day away.
  final bool questionWaiting;

  /// Closes the session that is waiting (the band at the foot of the card); null hides the button.
  final VoidCallback? onCloseSession;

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
    final waiting = p.closed ? null : p.awaitingClose;
    final lostNote = p.lostNote?.trim();
    final note = p.stage == 'lost'
        ? Text(
            'סיבה: ${lostReasonLabel(p.lostReason)}${lostNote == null || lostNote.isEmpty ? '' : ' · $lostNote'}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.bodySmall.copyWith(color: c.textSecondary),
          )
        : questionWaiting && !p.closed && !_soon(p.nextAppointmentAt)
        ? _Meta(AppIcons.helpCircle, 'שאלה של הלקוח מחכה לתשובה', c.textWarning)
        : p.nextAppointmentAt != null && !p.closed
        ? _Meta(AppIcons.calendar, whenText(p.nextAppointmentAt!), c.textSecondary)
        : p.closed && p.stageChangedAt != null
        ? Text(agoText(p.stageChangedAt!), style: AppText.bodySmall.copyWith(color: c.textTertiary))
        : null;
    final spoken =
        '${p.title}, ${stageLabel(p.stage)}${balance == null ? '' : ', $balance'}${waiting == null ? '' : ', סשן ממתין לסגירה'}'
        '${questionWaiting && !p.closed ? ', שאלה מחכה לתשובה' : ''}';
    if (context.onCard) return _row(context, spoken: spoken, who: who, progress: progress, balance: balance, note: note, waiting: waiting);
    return Pressable(
      onTap: onTap,
      borderRadius: Radii.lg,
      wash: true,
      semanticLabel: spoken,
      builder: (_, pressed) => Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: pressed ? c.bgSubtle : c.bgSurface,
          borderRadius: Radii.circular(Radii.lg),
          border: Border.all(color: selected ? c.borderFocus : c.borderDefault, width: selected ? Strokes.thick : Strokes.thin),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.md),
              child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomerAvatar(customerId: p.customerId, initials: rowInitials(p.customerName)),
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
            if (waiting != null) _CloseBand(waiting: waiting, onClose: onCloseSession),
          ],
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context, {
    required String spoken,
    required String who,
    required String? progress,
    required String? balance,
    required Widget? note,
    required AwaitingClose? waiting,
  }) {
    final c = context.colors;
    final p = project;
    final quiet = AppText.bodySmall.copyWith(color: c.textSecondary);
    return _DeskRow(
      selected: selected,
      onTap: onTap,
      semanticLabel: spoken,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomerAvatar(customerId: p.customerId, initials: rowInitials(p.customerName)),
          const SizedBox(width: Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(p.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.labelLarge.copyWith(color: c.textPrimary)),
                    ),
                    const SizedBox(width: 10),
                    StatusBadge(label: stageLabel(p.stage), tone: stageTone(p.stage), dot: false),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      // One line of text, so that a long one loses its end and not the middle.
                      child: Text.rich(
                        TextSpan(
                          text: who,
                          children: [
                            WidgetSpan(alignment: PlaceholderAlignment.middle, child: _BlacklistMark(customerId: p.customerId)),
                            if (progress != null) TextSpan(text: ' · $progress'),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: quiet,
                      ),
                    ),
                    if (balance != null) ...[
                      const SizedBox(width: 10),
                      Text(balance, maxLines: 1, style: AppText.labelMedium.copyWith(color: p.due > 0 ? c.textDanger : c.textSuccess)),
                    ],
                  ],
                ),
                ?note,
                if (waiting != null) _CloseBand(waiting: waiting, onClose: onCloseSession),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The frame of a list row on a computer's card: off the card's edges, rounded, tinted while it is the open one, and a
/// hairline under it.
class _DeskRow extends StatelessWidget {
  const _DeskRow({required this.child, this.onTap, this.selected = false, this.semanticLabel});
  final Widget child;
  final VoidCallback? onTap;
  final bool selected;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Pressable(
            onTap: onTap,
            borderRadius: Radii.inner,
            motion: PressMotion.none,
            semanticLabel: semanticLabel,
            builder: (_, pressed) => Container(
              padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: 9),
              decoration: BoxDecoration(
                color: selected ? c.bgAccentSubtle : pressed ? c.bgSubtle : Colors.transparent,
                borderRadius: Radii.circular(Radii.inner),
              ),
              child: child,
            ),
          ),
          Container(height: 1, margin: const EdgeInsets.symmetric(horizontal: Space.sm), color: selected ? Colors.transparent : c.borderHair),
        ],
      ),
    );
  }
}

/// "מושחר" after a customer's name in a row, lower than the badge of a page's head. Nothing for anyone else.
class _BlacklistMark extends ConsumerWidget {
  const _BlacklistMark({required this.customerId});
  final String customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(blacklistOfProvider(customerId)) == null) return const SizedBox.shrink();
    final c = context.colors;
    return Container(
      height: 18,
      margin: const EdgeInsetsDirectional.only(start: 5),
      padding: const EdgeInsets.symmetric(horizontal: Space.sm),
      decoration: BoxDecoration(color: c.bgDangerSubtle, borderRadius: Radii.circular(Radii.full)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: Space.xs,
        children: [
          AppGlyphIcon(AppIcons.warning, size: 12, color: c.textDanger, tintOpacity: 0),
          Text('מושחר', style: AppText.labelSmall.copyWith(color: c.textDanger)),
        ],
      ),
    );
  }
}

/// The foot of a card (a tile in a computer's row) whose session has started and not been closed: which one, and the button that closes it. The one place a
/// card asks for action beyond what is owed, so it is the only tinted band on the list.
class _CloseBand extends StatelessWidget {
  const _CloseBand({required this.waiting, required this.onClose});
  final AwaitingClose waiting;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final what = waiting.kind == 'touch_up' ? 'טאץ׳ אפ' : waiting.sessionNumber == null ? 'סשן' : 'סשן ${waiting.sessionNumber}';
    final desk = context.onCard;
    return Container(
      margin: desk ? const EdgeInsets.only(top: Space.xs) : null,
      padding: desk
          ? const EdgeInsetsDirectional.fromSTEB(Space.md, 6, 6, 6)
          : const EdgeInsetsDirectional.fromSTEB(Space.md, Space.sm, Space.sm, Space.sm),
      decoration: desk
          ? BoxDecoration(color: c.bgWarningSubtle, borderRadius: Radii.circular(Radii.inner))
          : BoxDecoration(color: c.bgWarningSubtle, border: Border(top: BorderSide(color: c.borderDefault))),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$what · ${whenText(waiting.start)}', maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.labelMedium.copyWith(color: c.textWarning)),
                Text('ממתין לסגירה', style: AppText.caption.copyWith(color: c.textWarning)),
              ],
            ),
          ),
          if (onClose != null) ...[
            const SizedBox(width: Space.sm),
            AppButton(label: 'סגירת סשן', size: AppButtonSize.small, style: AppButtonStyle.secondary, onPressed: onClose),
          ],
        ],
      ),
    );
  }
}

/// Where a project stands: a coloured dot and the stage's name, with no fill, so a row of cards does not read as a row of
/// pills.
/// An appointment less than a day away outranks a waiting question on the card.
bool _soon(DateTime? at) => at != null && at.difference(DateTime.now()) < const Duration(hours: 24);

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
  final AppGlyph icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      AppGlyphIcon(icon, size: Sizes.iconSm, color: color),
      const SizedBox(width: Space.xs),
      Flexible(
        child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: (context.onCard ? AppText.bodySmall : AppText.labelSmall).copyWith(color: color)),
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

/// Placeholder shaped like a [ProjectCard] (or its row on a computer) while the board loads.
class ProjectCardSkeleton extends StatelessWidget {
  const ProjectCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (context.onCard) {
      return const _DeskRow(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppSkeleton.circle(size: 40),
            SizedBox(width: Space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Space.sm,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [AppSkeleton.line(width: 140), AppSkeleton(width: 70, height: 22, radius: 11)],
                  ),
                  AppSkeleton.line(width: 110),
                ],
              ),
            ),
          ],
        ),
      );
    }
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
      leading: CustomerAvatar(customerId: lead.customerId, initials: rowInitials(lead.name)),
      trailing: Text(agoText(lead.updatedAt), style: AppText.caption.copyWith(color: c.textTertiary)),
      showChevron: true,
      onTap: onTap,
    );
  }

  String _phone(String p) => customerLabel(null, p);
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
  const ApptTile({super.key, required this.appt, required this.onTap, this.onClose});
  final ProjectAppt appt;

  /// Null when the viewer may not edit the project.
  final VoidCallback? onTap;

  /// Closes a started session; shown on the tile only while [appt] waits for it.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dim = appt.status == 'cancelled' || appt.status == 'no_show';
    final waiting = onClose != null && appt.awaitingClose();
    final tone = switch (appt.status) {
      'confirmed' => StatusTone.success,
      'cancelled' || 'no_show' => StatusTone.danger,
      'completed' => StatusTone.neutral,
      _ => StatusTone.warning,
    };
    return Pressable(
      onTap: onTap,
      borderRadius: Radii.lg,
      wash: true,
      semanticLabel: '${apptLabel(appt)}, ${whenText(appt.start)}',
      builder: (_, pressed) => Container(
        padding: const EdgeInsets.all(Space.lg),
        decoration: BoxDecoration(
          color: pressed ? c.bgSubtle : c.bgSurface,
          borderRadius: Radii.circular(Radii.lg),
          border: Border.all(color: waiting ? c.textWarning : c.borderDefault),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: waiting ? c.bgWarningSubtle : c.bgSubtle, shape: BoxShape.circle),
                  child: AppGlyphIcon(AppIcons.calendar, size: 20, color: waiting ? c.textWarning : c.iconSecondary),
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
                if (waiting) const StatusBadge(label: 'ממתין לסגירה', tone: StatusTone.warning) else StatusBadge(label: apptStatusLabel(appt.status), tone: tone),
              ],
            ),
            if (waiting) ...[
              const SizedBox(height: Space.md),
              AppButton(label: 'סגירת סשן', size: AppButtonSize.small, expand: true, onPressed: onClose),
            ],
          ],
        ),
      ),
    );
  }
}

/// One choice in a sheet (a lost reason, an appointment to attach, a project to move to). In a computer's dialog it is a
/// plain radio row, tinted when chosen.
class OptionTile extends StatelessWidget {
  const OptionTile({super.key, required this.title, required this.selected, required this.onTap, this.subtitle, this.leading});
  final String title;
  final String? subtitle;
  final AppGlyph? leading;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (context.onDesk) return DeskChoiceRow(title: title, subtitle: subtitle, selected: selected, onTap: onTap);
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.sm),
      child: Pressable(
        onTap: onTap,
        borderRadius: Radii.md,
        wash: true,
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
              if (leading != null) ...[AppGlyphIcon(leading!, color: c.iconSecondary), const SizedBox(width: Space.md)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppText.labelMedium.copyWith(color: c.textPrimary)),
                    if (subtitle != null) Text(subtitle!, style: AppText.caption.copyWith(color: c.textSecondary)),
                  ],
                ),
              ),
              if (selected) AppGlyphIcon(AppIcons.check, color: c.textBrand),
            ],
          ),
        ),
      ),
    );
  }
}

/// One of several answers in a computer's dialog: a radio, the words, and a tint under the chosen one instead of a frame.
class DeskChoiceRow extends StatelessWidget {
  const DeskChoiceRow({super.key, required this.title, required this.selected, required this.onTap, this.subtitle, this.trailing});
  final String title;
  final String? subtitle;

  /// A badge at the end of the row.
  final Widget? trailing;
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
        borderRadius: Radii.inner,
        motion: PressMotion.none,
        semanticLabel: subtitle == null ? title : '$title, $subtitle',
        builder: (_, pressed) => Container(
          constraints: const BoxConstraints(minHeight: 50),
          padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? c.bgAccentSubtle : pressed ? c.bgSubtle : Colors.transparent,
            borderRadius: Radii.circular(Radii.inner),
          ),
          child: Row(
            children: [
              AppRadio(selected: selected),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppText.labelLarge.copyWith(color: c.textPrimary)),
                    if (subtitle != null) Text(subtitle!, style: AppText.bodySmall.copyWith(color: c.textSecondary)),
                  ],
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: Space.md), trailing!],
            ],
          ),
        ),
      ),
    );
  }
}
