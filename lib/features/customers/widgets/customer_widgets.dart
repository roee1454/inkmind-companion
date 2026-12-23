import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/platform/url_opener.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/customer_models.dart';
import '../logic/customer_format.dart';
import 'blacklist_widgets.dart';
import 'health_answers.dart';

/// Status badge for a customer's lifecycle.
class LifecycleBadge extends StatelessWidget {
  const LifecycleBadge(this.lifecycle, {super.key});
  final Lifecycle lifecycle;

  @override
  Widget build(BuildContext context) => StatusBadge(label: lifecycleLabel(lifecycle), tone: lifecycleTone(lifecycle));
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
    // A computer shows more rows at once: 60 px, and the health form as an icon beside the lifecycle instead of a line of its own.
    final wide = AppMotion.isWide(context);
    final health = AppGlyphIcon(
      customer.healthSigned ? AppIcons.healthSigned : AppIcons.shield,
      size: wide ? 16 : 14,
      color: customer.healthSigned ? c.textSuccess : c.textTertiary,
    );
    final healthText = customer.healthSigned ? 'הצהרה חתומה' : 'אין הצהרה';
    final mark = customer.blacklist;
    final status = mark == null ? LifecycleBadge(customer.lifecycle) : const BlacklistBadge();
    return Pressable(
      onTap: onTap,
      borderRadius: Radii.none,
      semanticLabel: customer.displayName,
      builder: (_, pressed) => Container(
        height: wide ? 60 : 76,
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
                        Text(phoneDisplay(customer.phone), textDirection: TextDirection.ltr, style: AppText.bodySmall.copyWith(color: c.textSecondary)),
                      if (source != null)
                        Flexible(
                          child: Text(
                            customer.hasName ? ' · $source' : source,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.bodySmall.copyWith(color: c.textSecondary),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: Space.md),
            if (wide) ...[
              Tooltip(message: healthText, excludeFromSemantics: true, child: Semantics(label: healthText, child: health)),
              const SizedBox(width: Space.sm),
              status,
            ] else
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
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
}

/// Top of a customer card: big avatar, name, lifecycle and VIP, phone, since when.
class CustomerProfileHeader extends StatelessWidget {
  const CustomerProfileHeader({super.key, required this.customer, this.trailing = const []});
  final Customer customer;

  /// Beside the list on a computer the header is one line: the avatar and the name at the start, these buttons at the end.
  /// Empty, it is the centred phone header.
  final List<Widget> trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final inline = trailing.isNotEmpty;
    final name = Text(
      customer.displayName,
      textAlign: inline ? null : TextAlign.center,
      textDirection: customer.hasName ? null : TextDirection.ltr,
      style: (inline ? AppText.titleSmall : AppText.titleMedium).copyWith(color: c.textPrimary),
    );
    final badges = [
      if (customer.blacklisted) const BlacklistBadge(),
      LifecycleBadge(customer.lifecycle),
      if (customer.isVip) const StatusBadge(label: 'VIP', tone: StatusTone.warning, dot: false),
    ];
    final phone = Text(phoneDisplay(customer.phone), textDirection: TextDirection.ltr, style: AppText.bodyMedium.copyWith(color: c.textSecondary));
    final since = Text('לקוח מאז ${monthYear(customer.createdAt)}', style: AppText.caption.copyWith(color: c.textTertiary));
    if (inline) {
      return Row(
        children: [
          AppAvatar(initials: customer.hasName ? initialsOf(customer.displayName) : null, colorKey: customer.id, size: AvatarSize.large, blackened: customer.blacklisted),
          const SizedBox(width: Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(spacing: Space.sm, runSpacing: Space.xs, crossAxisAlignment: WrapCrossAlignment.center, children: [name, ...badges]),
                const SizedBox(height: Space.xs),
                Wrap(
                  spacing: Space.sm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [if (customer.hasName) phone, since],
                ),
              ],
            ),
          ),
          const SizedBox(width: Space.md),
          Wrap(spacing: Space.sm, runSpacing: Space.sm, children: trailing),
        ],
      );
    }
    return Column(
      children: [
        AppAvatar(initials: customer.hasName ? initialsOf(customer.displayName) : null, colorKey: customer.id, size: AvatarSize.large, blackened: customer.blacklisted),
        const SizedBox(height: Space.md),
        name,
        const SizedBox(height: Space.sm),
        Wrap(spacing: Space.sm, runSpacing: Space.xs, alignment: WrapAlignment.center, children: badges),
        if (customer.hasName) ...[const SizedBox(height: Space.sm), phone],
        since,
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
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, Space.md),
      decoration: BoxDecoration(
        color: c.bgSurface,
        border: Border.all(color: c.borderDefault),
        borderRadius: Radii.circular(Radii.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 32,
            child: Align(alignment: AlignmentDirectional.centerStart, child: Text(title, style: AppText.titleSmall.copyWith(color: c.textPrimary))),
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
          Text(label, style: AppText.bodySmall.copyWith(color: c.textSecondary)),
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
                'הלקוח עוד לא חתם על הצהרת בריאות. אי אפשר לאשר תור סופי לפני כן.',
                style: AppText.bodySmall.copyWith(color: c.textPrimary),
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
        padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.sm),
        decoration: BoxDecoration(color: pressed ? c.bgSubtle : Colors.transparent, border: Border.all(color: c.borderDefault), borderRadius: Radii.circular(Radii.md)),
        child: Row(
          children: [
            const StatusBadge(label: 'חתומה', tone: StatusTone.success),
            const SizedBox(width: Space.md),
            if (customer.healthDate != null) Text(dateText(customer.healthDate!), style: AppText.caption.copyWith(color: c.textTertiary)),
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
        Text(k, style: AppText.caption.copyWith(color: c.textTertiary)),
        const SizedBox(height: 2),
        Text(v == null || v.trim().isEmpty ? 'לא צוינו' : v, style: AppText.bodySmall.copyWith(color: c.textPrimary)),
      ],
    ),
  );
  final (label, tone) = healthState(customer);
  final form = Uri.tryParse(customer.healthUrl ?? '');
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
            if (customer.healthDate != null) Text(dateText(customer.healthDate!), style: AppText.caption.copyWith(color: c.textTertiary)),
          ],
        ),
        const SizedBox(height: Space.sm),
        line('אלרגיות', customer.allergies),
        line('הערות רפואיות', customer.medicalNotes),
        if (customer.healthAnswers.isNotEmpty) ...[
          const SizedBox(height: Space.sm),
          HealthAnswersList(answers: customer.healthAnswers),
        ],
        if (form != null && form.isScheme('https')) ...[
          const SizedBox(height: Space.md),
          Consumer(
            builder: (_, ref, _) => AppButton(
              label: 'הטופס שהלקוח מילא',
              icon: AppIcons.link,
              style: AppButtonStyle.tertiary,
              onPressed: () => ref.read(urlOpenerProvider).open(form),
            ),
          ),
        ],
      ],
    ),
  );
}

/// Four money totals: paid, still due, credit, waiting for verification.
class MoneySummary extends StatelessWidget {
  const MoneySummary({super.key, required this.totals});
  final MoneyTotals totals;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget tile(String label, int value, {bool warn = false}) => Expanded(
      child: Container(
        padding: const EdgeInsets.all(Space.md),
        decoration: BoxDecoration(color: warn ? c.bgWarningSubtle : c.bgSubtle, borderRadius: Radii.circular(Radii.md)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppText.caption.copyWith(color: c.textSecondary)),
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
                if (meta.isNotEmpty) Text(meta, style: AppText.caption.copyWith(color: c.textSecondary)),
                if (quote != null) Text(quote, textDirection: TextDirection.ltr, style: AppText.caption.copyWith(color: c.textTertiary)),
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
                  style: AppText.caption.copyWith(color: c.textSecondary),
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
              const SizedBox(height: 4),
              StatusBadge(label: paymentStatusLabel(payment.status), tone: paymentStatusTone(payment.status), dot: false),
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
