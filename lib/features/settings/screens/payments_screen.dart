import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/ui.dart';
import '../data/settings_models.dart';
import '../state/settings_state.dart';
import '../widgets/settings_frame.dart';
import '../widgets/submit_mixin.dart';

/// How clients pay: the text the bot sends them, and whether (and how much) deposit is asked to lock in an appointment.
class PaymentsScreen extends ConsumerWidget {
  const PaymentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final admin = ref.watch(settingsViewerProvider).isAdmin;
    return SettingsPageFrame(
      title: 'תשלום ומקדמה',
      body: SectionView<StudioPolicy>(
        value: ref.watch(policyProvider),
        onRetry: ref.read(policyProvider.notifier).retry,
        skeleton: const FormSkeleton(fields: 3),
        builder: (context, policy) =>
            PaymentsForm(policy: policy, canEdit: admin),
      ),
    );
  }
}

class PaymentsForm extends ConsumerStatefulWidget {
  const PaymentsForm({super.key, required this.policy, required this.canEdit});

  final StudioPolicy policy;
  final bool canEdit;

  @override
  ConsumerState<PaymentsForm> createState() => _PaymentsFormState();
}

class _PaymentsFormState extends ConsumerState<PaymentsForm> with SubmitMixin {
  late final _instructions = TextEditingController(
    text: widget.policy.paymentInstructions ?? '',
  );
  late bool _required = widget.policy.depositRequired;
  late int? _amount = widget.policy.depositAmount;

  @override
  void dispose() {
    _instructions.dispose();
    super.dispose();
  }

  StudioPolicy get _saved => widget.policy;

  bool get _textChanged =>
      _instructions.text.trim() != (_saved.paymentInstructions ?? '').trim();
  bool get _dirty =>
      _textChanged ||
      _required != _saved.depositRequired ||
      (_required && _amount != _saved.depositAmount);

  Future<void> _save() => send(
    {
      'depositAmount': _required && (_amount ?? 0) <= 0
          ? 'נא להזין סכום מקדמה גדול מאפס'
          : null,
    },
    () => ref
        .read(policyProvider.notifier)
        .save(
          // An empty text clears the instructions on the server.
          paymentInstructions: _textChanged ? _instructions.text.trim() : null,
          depositRequired: _required != _saved.depositRequired
              ? _required
              : null,
          depositAmount: _required && _amount != _saved.depositAmount
              ? _amount
              : null,
        ),
    done: 'הגדרות התשלום נשמרו',
    codeFields: const {'deposit_amount_required': 'depositAmount'},
  );

  @override
  Widget build(BuildContext context) {
    final enabled = widget.canEdit && !busy;
    return SettingsForm(
      readOnly: !widget.canEdit,
      dirty: _dirty,
      busy: busy,
      onSave: widget.canEdit ? _save : null,
      children: [
        ?errorBanner,
        AppTextArea(
          label: 'הוראות תשלום ללקוחות',
          hint: 'לדוגמה: ביט או העברה בנקאית ל-050-1234567',
          helper: 'הטקסט הזה נשלח ללקוחות כשצריך לשלם מקדמה.',
          controller: _instructions,
          maxLength: 2000,
          minLines: 4,
          maxLines: 8,
          enabled: enabled,
          errorText: fieldError('paymentInstructions'),
          onChanged: (_) {
            clearError('paymentInstructions');
            setState(() {});
          },
        ),
        SwitchRow(
          title: 'דורשים מקדמה',
          description: 'התור נסגר רק אחרי שהלקוח משלם מקדמה.',
          value: _required,
          onChanged: enabled
              ? (v) => setState(() {
                  _required = v;
                  clearError('depositAmount');
                })
              : null,
        ),
        if (_required)
          AppAmountField(
            label: 'גובה המקדמה',
            helper: 'סכום קבוע בשקלים שלמים.',
            value: _amount,
            enabled: enabled,
            errorText: fieldError('depositAmount'),
            onChanged: (v) => setState(() {
              _amount = v;
              clearError('depositAmount');
            }),
          ),
      ],
    );
  }
}
