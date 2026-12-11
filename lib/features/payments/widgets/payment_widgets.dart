import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../customers/logic/customer_format.dart';
import '../../projects/data/project_models.dart';
import '../../projects/widgets/project_widgets.dart' show InfoCard;
import '../data/payment_models.dart';
import '../logic/payment_format.dart';

/// The two totals at the top: what customers owe and what deposits are missing. Each one opens its list.
class PaymentsSummary extends StatelessWidget {
  const PaymentsSummary({super.key, required this.overview, required this.tab, required this.onTab});

  final PaymentsOverview overview;
  final int tab;
  final ValueChanged<int> onTab;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.md),
      child: Row(
        children: [
          Expanded(
            child: SummaryTile(
              label: 'חוב פתוח',
              amount: overview.totalDue,
              caption: overview.debts.isEmpty ? 'אין חובות' : '${overview.debts.length} ${overview.debts.length == 1 ? 'פרויקט' : 'פרויקטים'}',
              selected: tab == 0,
              onTap: () => onTab(0),
            ),
          ),
          const SizedBox(width: Space.md),
          Expanded(
            child: SummaryTile(
              label: 'מקדמות שחסרות',
              amount: overview.totalDeposits,
              caption: overview.deposits.isEmpty ? 'הכל שולם' : '${overview.deposits.length} ${overview.deposits.length == 1 ? 'תור' : 'תורים'}',
              selected: tab == 1,
              onTap: () => onTab(1),
            ),
          ),
        ],
      ),
    );
  }
}

class SummaryTile extends StatelessWidget {
  const SummaryTile({super.key, required this.label, required this.amount, required this.caption, required this.selected, required this.onTap});

  final String label;
  final int amount;
  final String caption;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: onTap,
      borderRadius: Radii.lg,
      semanticLabel: '$label ${money(amount)}',
      builder: (_, _) => AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.all(Space.md),
        decoration: BoxDecoration(
          color: selected ? c.bgAccentSubtle : c.bgSurface,
          border: Border.all(color: selected ? c.borderFocus : c.borderDefault),
          borderRadius: Radii.circular(Radii.lg),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppText.labelMedium.copyWith(color: c.textSecondary)),
            const SizedBox(height: Space.xs),
            AmountDisplay(amount),
            const SizedBox(height: Space.xxs),
            Text(caption, style: AppText.caption.copyWith(color: c.textSecondary)),
          ],
        ),
      ),
    );
  }
}

/// A project that owes money.
class DebtTile extends StatelessWidget {
  const DebtTile({super.key, required this.debt, required this.onTap, this.selected = false, this.now});

  final DebtRow debt;
  final VoidCallback onTap;
  final bool selected;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final when = debtWhen(debt, now: now);
    return Container(
      color: selected ? c.bgAccentSubtle : null,
      child: AppListRow(
        leading: AppAvatar(initials: initialsOf(debt.displayName)),
        title: debt.displayName,
        subtitle: debtSubtitle(debt),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            StatusBadge(label: money(debt.due), tone: StatusTone.danger, dot: false),
            if (when != null) ...[const SizedBox(height: Space.xxs), Text(when, style: AppText.caption.copyWith(color: c.textSecondary))],
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}

/// An appointment that still waits for its deposit.
class DepositTile extends StatelessWidget {
  const DepositTile({super.key, required this.deposit, required this.onTap, this.now});

  final DepositRow deposit;
  final VoidCallback onTap;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final overdue = depositOverdue(deposit, now: now);
    return AppListRow(
      leading: AppAvatar(initials: initialsOf(deposit.customerName)),
      title: deposit.customerName,
      subtitle: depositSubtitle(deposit, now: now),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          AmountDisplay(deposit.amount, size: AmountSize.small),
          const SizedBox(height: Space.xxs),
          StatusBadge(label: overdue ? 'התור עבר' : (deposit.confirmed ? 'אושר' : 'ממתין'), tone: overdue ? StatusTone.danger : StatusTone.warning, dot: false),
        ],
      ),
      onTap: onTap,
    );
  }
}

/// The last refresh failed; what is shown was kept from before.
class PaymentsOfflineBanner extends StatelessWidget {
  const PaymentsOfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: double.infinity,
      color: c.bgWarningSubtle,
      padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: 10),
      child: Row(
        children: [
          Icon(AppIcons.alertCircle, size: 18, color: c.textWarning),
          const SizedBox(width: Space.md),
          Text('אין חיבור. מציגים תשלומים שמורים.', style: AppText.labelMedium.copyWith(color: c.textWarning)),
        ],
      ),
    );
  }
}

/// The page while it loads for the first time: two summary tiles and a few rows.
class PaymentsSkeleton extends StatelessWidget {
  const PaymentsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.md),
          child: Row(
            children: [
              Expanded(child: AppSkeleton(height: 104, radius: 14)),
              SizedBox(width: Space.md),
              Expanded(child: AppSkeleton(height: 104, radius: 14)),
            ],
          ),
        ),
        for (var i = 0; i < 6; i++) const ListRowSkeleton(),
      ],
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
    final waiting = f.payments.where((p) => p.status == 'pending_verification').toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (waiting.isNotEmpty) ...[
          AppBanner(
            tone: FeedbackTone.warning,
            message: waiting.length == 1
                ? 'תשלום של ${money(waiting.first.amount)} מחכה לאימות ועדיין לא נספר ביתרה.'
                : '${waiting.length} תשלומים (${money(waiting.fold(0, (s, p) => s + p.amount))}) מחכים לאימות ועדיין לא נספרים ביתרה.',
          ),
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
          Text('עוד לא נרשמו תשלומים בפרויקט.', style: AppText.bodySmall.copyWith(color: c.textSecondary))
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
                if (p.receivedAt != null) Text(dateText(p.receivedAt!), style: AppText.caption.copyWith(color: c.textSecondary)),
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
