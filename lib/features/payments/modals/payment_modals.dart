import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/routing/route_guard.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../chats/modals/sheet_frame.dart';
import '../data/payment_models.dart';
import '../logic/payment_format.dart';
import '../screens/debt_detail.dart';
import '../state/payments_state.dart';

/// A project's money in a bottom sheet (phone).
Future<void> showDebtSheet(BuildContext context, DebtRow debt) => showModalBottomSheet<void>(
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

/// Records a deposit that was asked for and has now arrived. The amount is editable, since customers sometimes pay a different sum.
class DepositSheet extends ConsumerStatefulWidget {
  const DepositSheet({super.key, required this.deposit});
  final DepositRow deposit;

  @override
  ConsumerState<DepositSheet> createState() => _DepositSheetState();
}

class _DepositSheetState extends ConsumerState<DepositSheet> {
  late final _amount = TextEditingController(text: formatAmount(widget.deposit.amount));
  late int? _value = widget.deposit.amount;
  String? _error;
  String? _banner;
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if ((_value ?? 0) <= 0) {
      setState(() => _error = 'נא להזין סכום מקדמה גדול מאפס');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
      _banner = null;
    });
    try {
      await ref.read(paymentsProvider.notifier).markDepositPaid(widget.deposit, amount: _value);
      if (mounted) Navigator.of(context).pop(true);
    } on AppError catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _banner = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final d = widget.deposit;
    return SheetFrame(
      title: 'קבלת מקדמה',
      footer: SheetActions(
        primaryLabel: _saving ? 'שומר…' : 'סימון המקדמה כשולמה',
        onPrimary: _saving ? null : _save,
        secondaryLabel: 'ביטול',
        onSecondary: _saving ? null : () => Navigator.of(context).pop(),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_banner != null) ...[AppBanner(message: _banner!, tone: FeedbackTone.danger), const SizedBox(height: Space.lg)],
          InfoCardLines(
            rows: [
              ('לקוח', d.customerName),
              ('תור', '${appointmentWhen(d.start)} · ${depositKindLabel(d.kind)}'),
              if ((d.staffName ?? '').isNotEmpty) ('אמן', d.staffName!),
              if ((d.style ?? '').isNotEmpty) ('הקעקוע', d.style!),
            ],
          ),
          const SizedBox(height: Space.lg),
          AppTextField.currency(
            label: 'סכום שהתקבל',
            helper: 'התבקשו ${money(d.amount)}. אפשר לתקן אם שולם סכום אחר.',
            controller: _amount,
            errorText: _error,
            enabled: !_saving,
            onAmountChanged: (v) => setState(() {
              _value = v;
              _error = null;
            }),
          ),
          const SizedBox(height: Space.md),
          Text('הסימון נרשם בספר התשלומים, והתור מפסיק להופיע כמחכה למקדמה.', style: AppText.caption.copyWith(color: c.textSecondary)),
          if (d.chatId != null) ...[
            const SizedBox(height: Space.lg),
            AppButton(
              label: 'פתיחת השיחה עם הלקוח',
              style: AppButtonStyle.tertiary,
              expand: true,
              onPressed: _saving
                  ? null
                  : () {
                      Navigator.of(context).pop();
                      context.push('${Paths.chats}/${d.chatId}');
                    },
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Space.lg),
      decoration: BoxDecoration(color: c.bgSurface, border: Border.all(color: c.borderDefault), borderRadius: Radii.circular(Radii.lg)),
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

class _MinAmountSheetState extends ConsumerState<MinAmountSheet> {
  late final int? _saved = ref.read(paymentsMinAmountProvider);
  late final _controller = TextEditingController(text: _saved == null ? '' : formatAmount(_saved));
  late int? _value = _saved;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _apply(int? v) {
    ref.read(paymentsMinAmountProvider.notifier).set(v);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return SheetFrame(
      title: 'סינון לפי סכום',
      footer: SheetActions(
        primaryLabel: 'הצגת התוצאות',
        onPrimary: () => _apply(_value),
        secondaryLabel: _saved == null && _value == null ? 'ביטול' : 'ניקוי הסינון',
        onSecondary: _saved == null && _value == null ? () => Navigator.of(context).pop() : () => _apply(null),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField.currency(
            label: 'סכום מינימלי',
            helper: 'חובות ומקדמות מתחת לסכום הזה יוסתרו.',
            controller: _controller,
            onAmountChanged: (v) => setState(() => _value = v),
          ),
        ],
      ),
    );
  }
}
