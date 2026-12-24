import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show AutofillHints, TextInputAction, TextInputType;

import '../../../ui/ui.dart';
import '../state/wizard_controller.dart';
import '../widgets/wizard_scaffold.dart';
import 'onboarding_screen.dart';

/// A step that is one text field: the portfolio step.
class _OneFieldStep extends ConsumerStatefulWidget {
  const _OneFieldStep({
    required this.title,
    required this.subtitle,
    required this.label,
    required this.hint,
    this.helper,
    required this.field,
    required this.initial,
    required this.onChanged,
    required this.onSave,
    required this.primary,
    this.ltr = false,
    this.keyboardType,
  });

  final String title;
  final String subtitle;
  final String label;
  final String hint;
  final String? helper;
  final String field;
  final String Function(WidgetRef ref) initial;
  final void Function(WidgetRef ref, String value) onChanged;
  final Future<bool> Function(WidgetRef ref) onSave;
  final String primary;
  final bool ltr;
  final TextInputType? keyboardType;

  @override
  ConsumerState<_OneFieldStep> createState() => _OneFieldStepState();
}

class _OneFieldStepState extends ConsumerState<_OneFieldStep> {
  late final TextEditingController _controller = TextEditingController(text: widget.initial(ref));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wizard = ref.watch(wizardProvider);
    final notifier = ref.read(wizardProvider.notifier);
    final busy = wizard.submit.submitting;
    final banner = errorBanner(wizard.submit.error);
    return WizardScaffold(
      title: widget.title,
      subtitle: context.explain(widget.subtitle) ?? '',
      number: wizard.number,
      total: wizard.total,
      onBack: notifier.back,
      fields: [
        ?banner,
        AppTextField(
          label: widget.label,
          hint: widget.hint,
          helper: widget.helper,
          controller: _controller,
          enabled: !busy,
          ltr: widget.ltr,
          keyboardType: widget.keyboardType,
          errorText: wizard.submit.fieldErrors[widget.field],
          textInputAction: TextInputAction.done,
          onChanged: (v) {
            widget.onChanged(ref, v);
            notifier.clearField(widget.field);
          },
          onSubmitted: (_) => widget.onSave(ref),
        ),
      ],
      actions: [
        AppButton(label: widget.primary, expand: true, loading: busy, onPressed: busy ? null : () => widget.onSave(ref)),
      ],
    );
  }
}

/// The member's full name and phone, both required. An invitee sees the name the admin typed; nothing comes from Google.
class DetailsStep extends ConsumerStatefulWidget {
  const DetailsStep({super.key});

  @override
  ConsumerState<DetailsStep> createState() => _DetailsStepState();
}

class _DetailsStepState extends ConsumerState<DetailsStep> {
  late final _name = TextEditingController(text: ref.read(wizardProvider).name);
  late final _phone = TextEditingController(text: ref.read(wizardProvider).phone);

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wizard = ref.watch(wizardProvider);
    final notifier = ref.read(wizardProvider.notifier);
    final busy = wizard.submit.submitting;
    final banner = errorBanner(wizard.submit.error);
    return WizardScaffold(
      title: 'הפרטים שלכם',
      subtitle: context.explain('השם והטלפון מוצגים לצוות, כדי שיוכלו ליצור קשר. הטלפון לא יוצג ללקוחות.') ?? '',
      number: wizard.number,
      total: wizard.total,
      onBack: notifier.back,
      fields: [
        ?banner,
        AppTextField(
          label: 'שם מלא',
          hint: 'דנה כהן',
          controller: _name,
          enabled: !busy,
          errorText: wizard.submit.fieldErrors['name'],
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.name],
          onChanged: (v) {
            notifier.setName(v);
            notifier.clearField('name');
          },
        ),
        AppTextField(
          label: context.onPhone ? 'טלפון (רק הצוות רואה)' : 'טלפון',
          hint: '050-1234567',
          controller: _phone,
          enabled: !busy,
          ltr: true,
          keyboardType: TextInputType.phone,
          errorText: wizard.submit.fieldErrors['phone'],
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.telephoneNumber],
          onChanged: (v) {
            notifier.setPhone(v);
            notifier.clearField('phone');
          },
          onSubmitted: (_) => busy ? null : notifier.saveDetails(),
        ),
      ],
      actions: [AppButton(label: 'אישור והמשך', expand: true, loading: busy, onPressed: busy ? null : notifier.saveDetails)],
    );
  }
}

class PortfolioStep extends StatelessWidget {
  const PortfolioStep({super.key});

  @override
  Widget build(BuildContext context) => _OneFieldStep(
    title: 'איפה רואים את העבודות שלכם?',
    subtitle: 'קישור לתיק עבודות או לאינסטגרם. הוא נשלח ללקוחות שמבקשים לראות דוגמאות.',
    label: 'קישור לתיק עבודות או לאינסטגרם',
    hint: 'instagram.com/yourstudio',
    helper: 'אפשר להדביק כתובת מלאה',
    field: 'portfolio',
    ltr: true,
    keyboardType: TextInputType.url,
    initial: (ref) => ref.read(wizardProvider).portfolio,
    onChanged: (ref, v) => ref.read(wizardProvider.notifier).setPortfolio(v),
    onSave: (ref) => ref.read(wizardProvider.notifier).savePortfolio(),
    primary: 'המשך',
  );
}
