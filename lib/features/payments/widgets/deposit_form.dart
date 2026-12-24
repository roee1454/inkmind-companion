import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../ui/ui.dart';
import '../data/payment_models.dart';
import '../state/payments_state.dart';

const depositNote = 'הסימון נרשם בספר התשלומים, והתור מפסיק להופיע כמחכה למקדמה.';

/// Recording a deposit that was asked for and has now arrived, shared by the sheet of a phone and the card of a computer. The
/// amount is editable, since customers sometimes pay a different sum.
mixin DepositForm<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  DepositRow get deposit;

  /// It was recorded, whether or not the form is still on screen.
  void onPaid();

  /// The save failed when the form was already gone.
  void onLeftFailure(String message) {}

  late final _amount = TextEditingController(text: formatAmount(deposit.amount));
  late int? _value = deposit.amount;
  String? _error;

  /// Why the save failed, for the form to show.
  String? failure;
  bool saving = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if ((_value ?? 0) <= 0) {
      setState(() => _error = 'נא להזין סכום מקדמה גדול מאפס');
      return;
    }
    setState(() {
      saving = true;
      _error = null;
      failure = null;
    });
    try {
      await ref.read(paymentsProvider.notifier).markDepositPaid(deposit, amount: _value);
      onPaid();
    } on AppError catch (e) {
      if (!mounted) return onLeftFailure(e.message);
      setState(() {
        saving = false;
        failure = e.message;
      });
    }
  }

  /// [sum] writes the amount that was asked for the way the page around writes sums.
  Widget amountField(String Function(int amount) sum) => AppTextField.currency(
    label: 'סכום שהתקבל',
    helper: 'התבקשו ${sum(deposit.amount)}. אפשר לתקן אם שולם סכום אחר.',
    controller: _amount,
    errorText: _error,
    enabled: !saving,
    onAmountChanged: (v) => setState(() {
      _value = v;
      _error = null;
    }),
  );
}
