import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../customers/logic/customer_format.dart';
import '../../projects/data/project_models.dart';
import '../logic/payment_format.dart';

/// A project's money on a computer: what waits to be checked, the figures, and every line of the ledger as a table.
class LedgerPane extends StatelessWidget {
  const LedgerPane({super.key, required this.finance});

  final ProjectFinance finance;

  @override
  Widget build(BuildContext context) {
    final f = finance;
    final waiting = waitingText(f.payments, sum: sumText);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (waiting != null) ...[AppBanner(tone: FeedbackTone.warning, icon: AppIcons.clock, message: waiting), const SizedBox(height: DeskSizes.gap)],
        AppStatRow(
          stats: [
            AppStat('חויב', sumText(f.billed)),
            AppStat('שולם', sumText(f.paid)),
            if (f.refunded > 0) AppStat('הוחזר', sumText(f.refunded)),
            if (f.due > 0)
              AppStat('יתרה לתשלום', sumText(f.due), tone: StatusTone.danger)
            else if (f.credit > 0)
              AppStat('זכות', sumText(f.credit), tone: StatusTone.success)
            else
              const AppStat('יתרה', 'מאוזן'),
          ],
        ),
        const SizedBox(height: 28),
        RecordSection(
          title: 'תנועות',
          child: f.payments.isEmpty
              ? Text('עוד לא נרשמו תשלומים בפרויקט.', style: AppText.bodyMedium.copyWith(color: context.colors.textSecondary))
              : _LedgerTable(payments: f.payments),
        ),
      ],
    );
  }
}

/// [LedgerPane] while the money loads.
class LedgerPaneSkeleton extends StatelessWidget {
  const LedgerPaneSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const AppStatRowSkeleton(),
      const SizedBox(height: 28),
      const AppSkeleton(width: 70, height: 20),
      const SizedBox(height: Space.lg),
      for (var i = 0; i < 3; i++)
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 14),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [AppSkeleton.line(width: 110), AppSkeleton.line(width: 70), AppSkeleton.line(width: 60)]),
        ),
    ],
  );
}

class _LedgerTable extends StatelessWidget {
  const _LedgerTable({required this.payments});
  final List<FinancePayment> payments;

  /// Under this width a payment takes two lines: what and how much, then how, when and its state.
  static const double _columnsFrom = 400;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final c = context.colors;
      final short = box.maxWidth < _columnsFrom;
      bool off(FinancePayment p) => p.status == 'voided' || p.status == 'rejected';
      Widget soft(String s, {int lines = 1}) => Text(s, maxLines: lines, overflow: TextOverflow.ellipsis, style: AppText.bodySmall.copyWith(color: c.textSecondary));
      Widget kind(FinancePayment p) => Text(paymentKindLabel(p.kind), maxLines: 1, style: AppText.labelMedium.copyWith(color: off(p) ? c.textTertiary : c.textPrimary));
      // A payment that counts is the usual thing and says nothing.
      Widget? state(FinancePayment p) => p.status == 'verified' ? null : StatusBadge(label: paymentStatusLabel(p.status), tone: paymentStatusTone(p.status), dot: false);
      Widget amount(FinancePayment p) => FittedBox(
        fit: BoxFit.scaleDown,
        child: AmountDisplay(
          p.amount,
          size: AmountSize.small,
          style: p.kind == 'refund'
              ? AmountStyle.refund
              : off(p)
              ? AmountStyle.voided
              : AmountStyle.normal,
        ),
      );
      final date = [for (final p in payments) p.receivedAt == null ? null : dateText(p.receivedAt!)];
      return AppTable(
        showHeader: !short,
        columns: short
            ? const [AppTableColumn('תנועה', flex: 5), AppTableColumn('סכום', flex: 3, atEnd: true)]
            : const [AppTableColumn('תנועה', flex: 6), AppTableColumn('איך שולם', flex: 5), AppTableColumn('תאריך', flex: 5), AppTableColumn('סכום', flex: 4, atEnd: true)],
        rows: [
          for (final (i, p) in payments.indexed)
            AppTableRow(
              cells: short
                  ? [
                      AppTableStack(kind(p), soft([paymentMethodLabel(p.method), ?date[i]].join(' · '), lines: 2)),
                      state(p) == null ? amount(p) : AppTableStack(amount(p), state(p)!, atEnd: true),
                    ]
                  : [
                      // The state stands beside the kind, and under it in a narrow table.
                      Wrap(spacing: Space.sm, runSpacing: Space.xxs, crossAxisAlignment: WrapCrossAlignment.center, children: [kind(p), ?state(p)]),
                      soft(paymentMethodLabel(p.method)),
                      soft(date[i] ?? ''),
                      amount(p),
                    ],
            ),
        ],
      );
    },
  );
}
