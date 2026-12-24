import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../customers/logic/customer_format.dart';
import '../../customers/state/customers_state.dart' show blacklistOfProvider;
import '../../projects/data/project_models.dart';
import '../../projects/logic/project_format.dart' show customerLabel, rowInitials;
import '../data/payment_models.dart';
import '../logic/payment_format.dart';
import '../../customers/widgets/blacklist_widgets.dart' show BlacklistBadge, CustomerAvatar;

/// The total of the open list at the top of a phone's page (a computer has `TotalsSwitch`).
class PaymentsSummary extends StatelessWidget {
  const PaymentsSummary({super.key, required this.overview, required this.tab});

  final PaymentsOverview overview;

  /// 0 for debts, 1 for missing deposits: the total of the open tab, which the top bar switches.
  final int tab;

  @override
  Widget build(BuildContext context) {
    final debts = tab == 0;
    final count = debts ? overview.debts.length : overview.deposits.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, Space.md),
      child: SummaryTile(
        label: debts ? 'חוב פתוח' : 'מקדמות שחסרות',
        amount: debts ? overview.totalDue : overview.totalDeposits,
        caption: count == 0
            ? (debts ? 'אין חובות' : 'הכל שולם')
            : debts
            ? '$count ${count == 1 ? 'פרויקט' : 'פרויקטים'}'
            : '$count ${count == 1 ? 'תור' : 'תורים'}',
      ),
    );
  }
}

class SummaryTile extends StatelessWidget {
  const SummaryTile({super.key, required this.label, required this.amount, required this.caption});

  final String label;
  final int amount;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: '$label ${money(amount)}',
      child: Container(
        width: double.infinity,
        padding: context.onPhone && !phoneGroupsRaised ? const EdgeInsets.symmetric(vertical: Space.sm) : const EdgeInsets.all(Space.md),
        decoration: groupFrame(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppText.labelMedium.copyWith(color: c.textSecondary)),
            const SizedBox(height: Space.xs),
            AmountDisplay(amount),
            // The tab counts the same on a phone.
            if (!context.onPhone) ...[const SizedBox(height: Space.xxs), Text(caption, style: context.meta.copyWith(color: c.textSecondary))],
          ],
        ),
      ),
    );
  }
}

/// A project that owes money. On a computer's card the sum is in red words instead of a badge.
class DebtTile extends ConsumerWidget {
  const DebtTile({super.key, required this.debt, required this.onTap, this.selected = false, this.now});

  final DebtRow debt;
  final VoidCallback onTap;
  final bool selected;
  final DateTime? now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final card = context.onCard;
    final when = debtWhen(debt, now: now);
    return AppListRow(
      selected: selected,
      leading: CustomerAvatar(customerId: debt.customerId, initials: card ? rowInitials(debt.customerName) : initialsOf(debt.displayName)),
      title: card ? customerLabel(debt.customerName, debt.customerPhone) : debt.displayName,
      titleTrailing: card && ref.watch(blacklistOfProvider(debt.customerId)) != null ? const BlacklistBadge() : null,
      subtitle: debtSubtitle(debt),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (card)
            Text(sumText(debt.due), style: AppText.labelLarge.copyWith(color: c.textDanger))
          else
            StatusBadge(label: money(debt.due), tone: StatusTone.danger, dot: false),
          if (when != null) ...[const SizedBox(height: Space.xxs), Text(when, style: context.meta.copyWith(color: c.textSecondary))],
        ],
      ),
      onTap: onTap,
    );
  }
}

/// Where the appointment of a missing deposit stands.
class DepositBadge extends StatelessWidget {
  const DepositBadge({super.key, required this.deposit, this.now});

  final DepositRow deposit;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final overdue = depositOverdue(deposit, now: now);
    return StatusBadge(
      label: overdue ? 'התור עבר' : (deposit.confirmed ? 'אושר' : 'ממתין'),
      tone: overdue
          ? StatusTone.danger
          : deposit.confirmed && context.onCard
          ? StatusTone.success
          : StatusTone.warning,
      dot: false,
    );
  }
}

/// An appointment that still waits for its deposit.
class DepositTile extends ConsumerWidget {
  const DepositTile({super.key, required this.deposit, required this.onTap, this.selected = false, this.now});

  final DepositRow deposit;
  final VoidCallback onTap;
  final bool selected;
  final DateTime? now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = deposit;
    final card = context.onCard;
    return AppListRow(
      selected: selected,
      leading: CustomerAvatar(customerId: d.customerId, initials: card ? rowInitials(d.customerName) : initialsOf(d.customerName)),
      title: card ? customerLabel(d.customerName, d.customerPhone ?? '') : d.customerName,
      titleTrailing: card && ref.watch(blacklistOfProvider(d.customerId)) != null ? const BlacklistBadge() : null,
      subtitle: card ? deskDepositSubtitle(d, now: now) : depositSubtitle(d, now: now),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (card) Text(sumText(d.amount), style: AppText.labelLarge.copyWith(color: context.colors.textPrimary)) else AmountDisplay(d.amount, size: AmountSize.small),
          const SizedBox(height: Space.xxs),
          DepositBadge(deposit: d, now: now),
        ],
      ),
      onTap: onTap,
    );
  }
}

/// A project's money from `GET /projects/:id/finance`: the balance, then every line of the ledger.
class LedgerView extends StatelessWidget {
  const LedgerView({super.key, required this.finance});
  final ProjectFinance finance;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final f = finance;
    Widget amount(int v) => AmountDisplay(v, size: AmountSize.small);
    final waiting = waitingText(f.payments);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (waiting != null) ...[
          AppBanner(tone: FeedbackTone.warning, message: waiting),
          const SizedBox(height: Space.md),
        ],
        InfoCard(
          rows: [
            KeyValueRow(label: 'חויב', valueWidget: amount(f.billed)),
            KeyValueRow(label: 'שולם', valueWidget: amount(f.paid)),
            if (f.refunded > 0) KeyValueRow(label: 'הוחזר', valueWidget: amount(f.refunded)),
            if (f.due > 0)
              KeyValueRow(label: 'יתרה לתשלום', valueWidget: StatusBadge(label: money(f.due), tone: StatusTone.danger, dot: false))
            else if (f.credit > 0)
              KeyValueRow(label: 'זכות', valueWidget: StatusBadge(label: money(f.credit), tone: StatusTone.success, dot: false))
            else
              const KeyValueRow(label: 'יתרה', valueWidget: StatusBadge(label: 'מאוזן', dot: false)),
          ],
        ),
        const SizedBox(height: Space.lg),
        const SectionHeader(title: 'תנועות'),
        const SizedBox(height: Space.sm),
        if (f.payments.isEmpty)
          Text('עוד לא נרשמו תשלומים בפרויקט.', style: context.under.copyWith(color: c.textSecondary))
        else
          InfoCard(rows: [for (final p in f.payments) LedgerRow(payment: p)]),
      ],
    );
  }
}

class LedgerRow extends StatelessWidget {
  const LedgerRow({super.key, required this.payment});
  final FinancePayment payment;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final p = payment;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.md),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${paymentKindLabel(p.kind)} · ${paymentMethodLabel(p.method)}', style: AppText.labelMedium.copyWith(color: c.textPrimary)),
                if (p.receivedAt != null) Text(dateText(p.receivedAt!), style: context.meta.copyWith(color: c.textSecondary)),
              ],
            ),
          ),
          if (p.status != 'verified') ...[StatusBadge(label: paymentStatusLabel(p.status), tone: paymentStatusTone(p.status)), const SizedBox(width: Space.sm)],
          AmountDisplay(
            p.amount,
            size: AmountSize.small,
            style: p.kind == 'refund'
                ? AmountStyle.refund
                : (p.status == 'voided' || p.status == 'rejected')
                ? AmountStyle.voided
                : AmountStyle.normal,
          ),
        ],
      ),
    );
  }
}
