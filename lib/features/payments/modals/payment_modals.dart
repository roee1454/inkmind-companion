import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/app_links.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../chats/modals/sheet_frame.dart';
import '../data/payment_models.dart';
import '../logic/payment_format.dart';
import '../screens/debt_detail.dart';
import '../widgets/deposit_form.dart';
import '../widgets/min_amount_filter.dart';

/// A project's money in a bottom sheet (phone).
Future<void> showDebtSheet(BuildContext context, DebtRow debt) => showAdaptiveSheet<void>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  constraints: sheetConstraints(context),
  builder: (sheetContext) => ConstrainedBox(
    constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(sheetContext).height * kSheetMaxHeightFactor),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.sm), child: SheetHeader(title: 'כספי הפרויקט')),
        Container(height: 1, color: sheetContext.colors.borderDefault),
        Flexible(child: DebtDetail(debt: debt, onNavigate: () => Navigator.of(sheetContext).pop())),
      ],
    ),
  ),
);

/// Opens the "mark the deposit as received" sheet. Resolves to true when it was marked.
Future<bool?> showDepositSheet(BuildContext context, DepositRow deposit) => showSheet<bool>(context, (_) => DepositSheet(deposit: deposit));

/// Records a deposit that was asked for and has now arrived.
class DepositSheet extends ConsumerStatefulWidget {
  const DepositSheet({super.key, required this.deposit});
  final DepositRow deposit;

  @override
  ConsumerState<DepositSheet> createState() => _DepositSheetState();
}

class _DepositSheetState extends ConsumerState<DepositSheet> with DepositForm<DepositSheet> {
  @override
  DepositRow get deposit => widget.deposit;

  @override
  void onPaid() {
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final d = widget.deposit;
    return SheetFrame(
      title: 'קבלת מקדמה',
      footer: SheetActions(
        primaryLabel: saving ? 'שומר…' : 'סימון המקדמה כשולמה',
        onPrimary: saving ? null : save,
        secondaryLabel: 'ביטול',
        onSecondary: saving ? null : () => Navigator.of(context).pop(),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (failure != null) ...[AppBanner(message: failure!, tone: FeedbackTone.danger), const SizedBox(height: Space.lg)],
          InfoCardLines(
            rows: [
              ('לקוח', d.customerName),
              ('תור', '${appointmentWhen(d.start)} · ${depositKindLabel(d.kind)}'),
              if ((d.staffName ?? '').isNotEmpty) ('אמן', d.staffName!),
              if ((d.style ?? '').isNotEmpty) ('הקעקוע', d.style!),
            ],
          ),
          const SizedBox(height: Space.lg),
          amountField(money),
          if (context.explain(depositNote) case final note?) ...[
            const SizedBox(height: Space.md),
            Text(note, style: context.meta.copyWith(color: c.textSecondary)),
          ],
          if (d.chatId != null) ...[
            const SizedBox(height: Space.lg),
            AppButton(
              label: 'פתיחת השיחה עם הלקוח',
              style: AppButtonStyle.tertiary,
              expand: true,
              onPressed: saving
                  ? null
                  : () => AppLinks.chat(context, d.chatId!, leaveSheet: true),
            ),
          ],
        ],
      ),
    );
  }
}

/// Label and value lines in one rounded card.
class InfoCardLines extends StatelessWidget {
  const InfoCardLines({super.key, required this.rows});
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final flat = context.onPhone && !phoneGroupsRaised;
    return Container(
      padding: flat ? EdgeInsets.zero : const EdgeInsets.symmetric(horizontal: Space.lg),
      decoration: flat ? null : BoxDecoration(color: c.bgSurface, border: Border.all(color: c.borderDefault), borderRadius: Radii.circular(Radii.lg)),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) Container(height: 1, color: c.borderDefault),
            KeyValueRow(label: rows[i].$1, value: rows[i].$2),
          ],
        ],
      ),
    );
  }
}

/// "Show only amounts of at least ₪X". The choice is kept in [paymentsMinAmountProvider]; clearing it shows everything again.
Future<void> showMinAmountSheet(BuildContext context) => showSheet<void>(context, (_) => const MinAmountSheet());

class MinAmountSheet extends ConsumerStatefulWidget {
  const MinAmountSheet({super.key});

  @override
  ConsumerState<MinAmountSheet> createState() => _MinAmountSheetState();
}

class _MinAmountSheetState extends ConsumerState<MinAmountSheet> with MinAmountForm<MinAmountSheet> {
  @override
  void close() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) {
    return SheetFrame(
      title: 'סינון לפי סכום',
      footer: SheetActions(
        primaryLabel: 'הצגת התוצאות',
        onPrimary: () => apply(value),
        secondaryLabel: clears ? 'ניקוי הסינון' : 'ביטול',
        onSecondary: clears ? () => apply(null) : close,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          amountField(),
        ],
      ),
    );
  }
}
