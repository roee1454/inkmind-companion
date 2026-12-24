import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/platform/url_opener.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../calendar/logic/calendar_format.dart' show ltrRange;
import '../data/customer_models.dart';
import '../logic/customer_format.dart';
import 'blacklist_widgets.dart';
import 'health_answers.dart';

/// Status badge for a customer's lifecycle.
class LifecycleBadge extends StatelessWidget {
  const LifecycleBadge(this.lifecycle, {super.key, this.dot = true});
  final Lifecycle lifecycle;
  final bool dot;

  @override
  Widget build(BuildContext context) => StatusBadge(label: lifecycleLabel(lifecycle), tone: lifecycleTone(lifecycle), dot: dot);
}

/// One row of the customers list: avatar, name (+VIP star), phone and source, lifecycle badge and health status.
/// A blacklisted customer has the inked avatar and the "מושחר" badge in place of the lifecycle.
class CustomerRow extends StatelessWidget {
  const CustomerRow({super.key, required this.customer, required this.onTap, this.selected = false});
  final Customer customer;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final source = sourceLabel(customer.source);
    final healthText = customer.healthSigned ? 'הצהרה חתומה' : 'אין הצהרה';
    final mark = customer.blacklist;
    if (context.onCard) return _desk(context, source: source, healthText: healthText);
    final health = AppGlyphIcon(
      customer.healthSigned ? AppIcons.healthSigned : AppIcons.shield,
      size: 14,
      color: customer.healthSigned ? c.textSuccess : c.textTertiary,
    );
    final status = mark == null ? LifecycleBadge(customer.lifecycle) : const BlacklistBadge();
    return Pressable(
      onTap: onTap,
      borderRadius: Radii.none,
      semanticLabel: customer.displayName,
      builder: (_, pressed) => Container(
        height: 76,
        padding: const EdgeInsets.symmetric(horizontal: Space.lg),
        decoration: BoxDecoration(
          color: selected ? c.bgAccentSubtle : (pressed ? c.bgSubtle : c.bgSurface),
          border: Border(top: BorderSide(color: c.borderDefault)),
        ),
        child: Row(
          children: [
            AppAvatar(initials: customer.hasName ? initialsOf(customer.displayName) : null, colorKey: customer.id, blackened: mark != null),
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          customer.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textDirection: customer.hasName ? null : TextDirection.ltr,
                          style: AppText.labelLarge.copyWith(color: c.textPrimary),
                        ),
                      ),
                      if (customer.isVip) ...[
                        const SizedBox(width: Space.xs),
                        AppGlyphIcon(AppIcons.star, size: 16, color: c.textWarning, semanticLabel: 'VIP'),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      if (customer.hasName)
                        Text(phoneDisplay(customer.phone), textDirection: TextDirection.ltr, style: context.under.copyWith(color: c.textSecondary)),
                      if (source != null && !(context.onPhone && customer.hasName))
                        Flexible(
                          child: Text(
                            customer.hasName ? ' · $source' : source,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.under.copyWith(color: c.textSecondary),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: Space.md),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              // On a phone a mark says that the declaration is signed, and nothing says that it is not: most are not yet.
              children: context.onPhone
                  ? [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (customer.healthSigned) ...[
                            AppGlyphIcon(AppIcons.healthSigned, size: 18, color: c.textSuccess, semanticLabel: healthText),
                            const SizedBox(width: Space.sm),
                          ],
                          status,
                        ],
                      ),
                    ]
                  : [
                status,
                const SizedBox(height: 6),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    health,
                    const SizedBox(width: 4),
                    Text(healthText, style: AppText.caption.copyWith(color: customer.healthSigned ? c.textSuccess : c.textTertiary)),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _desk(BuildContext context, {required String? source, required String healthText}) {
    final c = context.colors;
    final p = customer;
    final phone = ltrRange(phoneDisplay(p.phone));
    // In the narrow list of a small window the source beside the phone needs the room: the check mark says "signed".
    final shortHealth = p.healthSigned && MediaQuery.sizeOf(context).width < Breakpoints.wide;
    return AppListRow(
      leading: AppAvatar(initials: p.hasName ? initialsOf(p.displayName) : null, colorKey: p.id, blackened: p.blacklisted),
      title: p.hasName ? p.displayName : phone,
      titleTrailing: p.isVip ? AppGlyphIcon(AppIcons.star, size: 16, color: c.textWarning, semanticLabel: 'VIP') : null,
      subtitle: p.hasName ? [phone, ?source].join(' · ') : source,
      selected: selected,
      onTap: onTap,
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: Space.xxs,
        children: [
          if (p.blacklisted) const BlacklistBadge() else LifecycleBadge(p.lifecycle, dot: false),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: Space.xs,
            children: [
              if (p.healthSigned) AppGlyphIcon(AppIcons.check, size: 14, color: c.textSuccess),
              Text(shortHealth ? 'הצהרה' : healthText, semanticsLabel: healthText, style: context.meta.copyWith(color: c.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Top of a customer card: big avatar, name, lifecycle and VIP, phone, since when.
class CustomerProfileHeader extends StatelessWidget {
  const CustomerProfileHeader({super.key, required this.customer});
  final Customer customer;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      children: [
        AppAvatar(initials: customer.hasName ? initialsOf(customer.displayName) : null, colorKey: customer.id, size: AvatarSize.large, blackened: customer.blacklisted),
        const SizedBox(height: Space.md),
        Text(
          customer.displayName,
          textAlign: TextAlign.center,
          textDirection: customer.hasName ? null : TextDirection.ltr,
          style: AppText.titleMedium.copyWith(color: c.textPrimary),
        ),
        const SizedBox(height: Space.sm),
        Wrap(
          spacing: Space.sm,
          runSpacing: Space.xs,
          alignment: WrapAlignment.center,
          children: [
            if (customer.blacklisted) const BlacklistBadge(),
            LifecycleBadge(customer.lifecycle),
            if (customer.isVip) const StatusBadge(label: 'VIP', tone: StatusTone.warning, dot: false),
          ],
        ),
        // On a phone the number is the first line of the details under it.
        if (customer.hasName && !context.onPhone) ...[
          const SizedBox(height: Space.sm),
          Text(phoneDisplay(customer.phone), textDirection: TextDirection.ltr, style: AppText.bodyMedium.copyWith(color: c.textSecondary)),
        ],
        if (!context.onPhone) Text('לקוח מאז ${monthYear(customer.createdAt)}', style: context.meta.copyWith(color: c.textTertiary)),
      ],
    );
  }
}

/// Boxed group on a card (details, health declaration, projects, money).
class CardBlock extends StatelessWidget {
  const CardBlock({super.key, required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: context.onPhone && !phoneGroupsRaised ? const EdgeInsets.only(top: Space.sm) : const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, Space.md),
      decoration: groupFrame(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 32,
            child: Align(alignment: AlignmentDirectional.centerStart, child: Text(title, style: AppText.titleSmall.copyWith(color: context.onPhone ? c.textBrand : c.textPrimary))),
          ),
          child,
        ],
      ),
    );
  }
}

/// "Label ........ value" line of the details block. [ltr] keeps phones and emails in reading order.
class DetailRow extends StatelessWidget {
  const DetailRow(this.label, this.value, {super.key, this.ltr = false, this.muted = false});
  final String label;
  final String value;
  final bool ltr;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          Text(label, style: context.under.copyWith(color: c.textSecondary)),
          const SizedBox(width: Space.md),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textDirection: ltr ? TextDirection.ltr : null,
                style: AppText.labelMedium.copyWith(color: muted ? c.textTertiary : c.textPrimary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// What a declaration nobody filled in stops.
const healthMissing = 'הלקוח עוד לא חתם על הצהרת בריאות. אי אפשר לאשר תור סופי לפני כן.';

/// Health declaration status with what the customer wrote.
class HealthCard extends StatelessWidget {
  const HealthCard({super.key, required this.customer});
  final Customer customer;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (!customer.healthSigned) {
      return Container(
        padding: const EdgeInsets.all(Space.md),
        decoration: BoxDecoration(color: c.bgWarningSubtle, borderRadius: Radii.circular(Radii.md)),
        child: Row(
          children: [
            AppGlyphIcon(AppIcons.shield, size: Sizes.iconMd, color: c.textWarning),
            const SizedBox(width: Space.md),
            Expanded(
              child: Text(
                context.onPhone ? 'הלקוח עוד לא חתם על הצהרת בריאות.' : healthMissing,
                style: (context.onPhone ? AppText.under : AppText.bodySmall).copyWith(color: c.textPrimary),
              ),
            ),
          ],
        ),
      );
    }
    return Pressable(
      onTap: () => showHealthDeclarationSheet(context, customer),
      semanticLabel: 'הצהרת בריאות, פתח',
      builder: (context, pressed) => Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: EdgeInsets.symmetric(horizontal: context.onPhone ? 0 : Space.md, vertical: Space.sm),
        decoration: BoxDecoration(color: pressed ? c.bgSubtle : Colors.transparent, border: context.onPhone ? null : Border.all(color: c.borderDefault), borderRadius: Radii.circular(Radii.md)),
        child: Row(
          children: [
            const StatusBadge(label: 'חתומה', tone: StatusTone.success),
            const SizedBox(width: Space.md),
            if (customer.healthDate != null) Text(dateText(customer.healthDate!), style: context.meta.copyWith(color: c.textTertiary)),
            const Spacer(),
            Text('הצג', style: AppText.labelMedium.copyWith(color: c.textSecondary)),
            const SizedBox(width: Space.xs),
            AppGlyphIcon(AppIcons.forward, size: Sizes.iconMd, color: c.textTertiary),
          ],
        ),
      ),
    );
  }
}

/// The full health declaration: its state, what the customer must be careful with, every question with its answer and
/// the form itself.
Future<void> showHealthDeclarationSheet(BuildContext context, Customer customer) {
  final c = context.colors;
  Widget line(String k, String? v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: Space.sm),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(k, style: context.meta.copyWith(color: c.textTertiary)),
        const SizedBox(height: 2),
        Text(v == null || v.trim().isEmpty ? 'לא צוינו' : v, style: AppText.bodySmall.copyWith(color: c.textPrimary)),
      ],
    ),
  );
  final (label, tone) = healthState(customer);
  final form = Uri.tryParse(customer.healthUrl ?? '');
  final hasForm = form != null && form.isScheme('https');
  Widget openForm(AppButtonStyle style) => Consumer(
    builder: (_, ref, _) => AppButton(label: 'הטופס שהלקוח מילא', icon: AppIcons.link, style: style, onPressed: () => ref.read(urlOpenerProvider).open(form!)),
  );
  if (context.onDesk) {
    return showAppSheet<void>(
      context,
      title: 'הצהרת בריאות',
      subtitle: customer.displayName,
      body: _HealthDeclaration(customer: customer),
      footer: hasForm ? Align(alignment: AlignmentDirectional.centerStart, heightFactor: 1, child: openForm(AppButtonStyle.secondary)) : null,
    );
  }
  return showAppSheet<void>(
    context,
    title: 'הצהרת בריאות',
    subtitle: customer.displayName,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            StatusBadge(label: label, tone: tone),
            const Spacer(),
            if (customer.healthDate != null) Text(dateText(customer.healthDate!), style: context.meta.copyWith(color: c.textTertiary)),
          ],
        ),
        const SizedBox(height: Space.sm),
        line('אלרגיות', customer.allergies),
        line('הערות רפואיות', customer.medicalNotes),
        if (customer.healthAnswers.isNotEmpty) ...[
          const SizedBox(height: Space.sm),
          HealthAnswersList(answers: customer.healthAnswers),
        ],
        if (hasForm) ...[const SizedBox(height: Space.md), openForm(AppButtonStyle.tertiary)],
      ],
    ),
  );
}

/// The declaration in a computer's dialog: its state, and every fact on a line of its own.
class _HealthDeclaration extends StatelessWidget {
  const _HealthDeclaration({required this.customer});
  final Customer customer;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (label, tone) = healthState(customer);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          spacing: Space.md,
          children: [
            StatusBadge(label: label, tone: tone, dot: false),
            if (customer.healthDate != null) Text(dateText(customer.healthDate!), style: context.under.copyWith(color: c.textSecondary)),
          ],
        ),
        const SizedBox(height: Space.sm),
        HealthLine('אלרגיות', customer.allergies, first: true),
        HealthLine('הערות רפואיות', customer.medicalNotes),
        if (customer.healthAnswers.isNotEmpty) ...[
          const SizedBox(height: Space.lg),
          Text('מה הלקוח ענה', style: AppText.titleSmall.copyWith(color: c.textBrand)),
          const SizedBox(height: Space.xs),
          for (final (i, a) in customer.healthAnswers.indexed)
            HealthLine(a.question, a.answer, alert: a.alert, first: i == 0 || a.alert || customer.healthAnswers[i - 1].alert),
        ],
      ],
    );
  }
}

/// Four money totals: paid, still due, credit, waiting for verification.
class MoneySummary extends StatelessWidget {
  const MoneySummary({super.key, required this.totals});
  final MoneyTotals totals;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // On a phone: lines like the rest of the card, and only the sums that are not zero, after what was paid.
    if (context.onPhone) {
      final rows = [
        ('שולם', totals.paid, StatusTone.neutral),
        if (totals.due > 0) ('יתרה לתשלום', totals.due, StatusTone.danger),
        if (totals.credit > 0) ('זיכוי', totals.credit, StatusTone.success),
        if (totals.awaitingVerification > 0) ('ממתין לאימות', totals.awaitingVerification, StatusTone.warning),
      ];
      return InfoCard(
        rows: [
          for (final (label, value, tone) in rows)
            KeyValueRow(
              label: label,
              valueWidget: tone == StatusTone.neutral ? AmountDisplay(value, size: AmountSize.small) : StatusBadge(label: '₪${shekels(value)}', tone: tone, dot: false),
            ),
        ],
      );
    }
    Widget tile(String label, int value, {bool warn = false}) => Expanded(
      child: Container(
        padding: const EdgeInsets.all(Space.md),
        decoration: BoxDecoration(color: warn ? c.bgWarningSubtle : c.bgSubtle, borderRadius: Radii.circular(Radii.md)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: context.meta.copyWith(color: c.textSecondary)),
            const SizedBox(height: 2),
            Row(
              children: [
                Text('₪', style: AppText.caption.copyWith(color: warn ? c.textWarning : c.textSecondary)),
                const SizedBox(width: 2),
                Text(shekels(value), textDirection: TextDirection.ltr, style: AppText.titleSmall.copyWith(color: warn ? c.textWarning : c.textPrimary)),
              ],
            ),
          ],
        ),
      ),
    );
    return Column(
      children: [
        Row(children: [tile('שולם', totals.paid), const SizedBox(width: Space.sm), tile('יתרה לתשלום', totals.due, warn: totals.due > 0)]),
        const SizedBox(height: Space.sm),
        Row(children: [tile('זיכוי', totals.credit), const SizedBox(width: Space.sm), tile('ממתין לאימות', totals.awaitingVerification)]),
      ],
    );
  }
}

/// A project on the customer card.
class CustomerProjectRow extends StatelessWidget {
  const CustomerProjectRow({super.key, required this.project});
  final CustomerProject project;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final meta = projectMeta(project);
    final quote = quoteText(project.quoteMin, project.quoteMax);
    return Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.symmetric(vertical: Space.md),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: c.borderDefault))),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(project.title, style: AppText.labelMedium.copyWith(color: c.textPrimary)),
                if (meta.isNotEmpty) Text(meta, style: context.meta.copyWith(color: c.textSecondary)),
                if (quote != null) Text(quote, textDirection: TextDirection.ltr, style: context.meta.copyWith(color: c.textTertiary)),
              ],
            ),
          ),
          const SizedBox(width: Space.md),
          StatusBadge(label: stageLabel(project.stage), tone: stageTone(project.stage)),
        ],
      ),
    );
  }
}

/// A payment on the customer card.
class CustomerPaymentRow extends StatelessWidget {
  const CustomerPaymentRow({super.key, required this.payment});
  final CustomerPayment payment;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final refund = payment.kind == 'refund';
    final dead = payment.status == 'voided' || payment.status == 'rejected';
    final color = refund ? c.textDanger : (dead ? c.textTertiary : c.textPrimary);
    final when = payment.receivedAt ?? payment.createdAt;
    return Container(
      constraints: const BoxConstraints(minHeight: 60),
      padding: const EdgeInsets.symmetric(vertical: Space.md),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: c.borderDefault))),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${paymentKindLabel(payment.kind)} · ${paymentMethodLabel(payment.method)}', style: AppText.labelMedium.copyWith(color: c.textPrimary)),
                Text(
                  '${payment.projectTitle} · ${dayMonth(when)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.meta.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: Space.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('₪', style: AppText.caption.copyWith(color: color)),
                  const SizedBox(width: 2),
                  Text(
                    refund ? '−${shekels(payment.amount)}' : shekels(payment.amount),
                    textDirection: TextDirection.ltr,
                    style: AppText.labelMedium.copyWith(color: color, decoration: dead ? TextDecoration.lineThrough : null),
                  ),
                ],
              ),
              // Money that came in needs no badge on a phone: only what did not, or waits, has one.
              if (!context.onPhone || payment.status != 'verified') ...[
                const SizedBox(height: 4),
                StatusBadge(label: paymentStatusLabel(payment.status), tone: paymentStatusTone(payment.status), dot: false),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Footer of the paged list: a spinner while the next page loads, a retry when it failed.
class LoadMoreFooter extends StatefulWidget {
  const LoadMoreFooter({super.key, required this.failed, required this.onLoad});
  final bool failed;
  final VoidCallback onLoad;

  @override
  State<LoadMoreFooter> createState() => _LoadMoreFooterState();
}

class _LoadMoreFooterState extends State<LoadMoreFooter> {
  @override
  void initState() {
    super.initState();
    // The footer is built when the last row scrolls into view: that is the moment to ask for the next page.
    if (!widget.failed) WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? widget.onLoad() : null);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      height: 64,
      child: Center(
        child: widget.failed
            ? Pressable(
                onTap: widget.onLoad,
                borderRadius: Radii.sm,
                builder: (_, _) => Padding(
                  padding: const EdgeInsets.all(Space.sm),
                  child: Text('לא הצלחנו לטעון עוד. ניסיון חוזר', style: AppText.labelMedium.copyWith(color: c.textLink)),
                ),
              )
            : const AppSpinner(),
      ),
    );
  }
}
