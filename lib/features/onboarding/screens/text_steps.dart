import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show TextInputAction, TextInputType;

import '../../../ui/ui.dart';
import '../state/wizard_controller.dart';
import '../widgets/wizard_scaffold.dart';
import 'onboarding_screen.dart';

/// A step that is one text field: the shared shape of the studio name, phone and portfolio steps.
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
      subtitle: widget.subtitle,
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

class StudioNameStep extends StatelessWidget {
  const StudioNameStep({super.key});

  @override
  Widget build(BuildContext context) => _OneFieldStep(
    title: 'שם הסטודיו',
    subtitle: 'כך הסטודיו יופיע ללקוחות ובמסמכים.',
    label: 'שם הסטודיו',
    hint: 'סטודיו דנה',
    field: 'studioName',
    initial: (ref) => ref.read(wizardProvider).studioName,
    onChanged: (ref, v) => ref.read(wizardProvider.notifier).setStudioName(v),
    onSave: (ref) => ref.read(wizardProvider.notifier).saveStudioName(),
    primary: 'המשך',
  );
}

class PhoneStep extends StatelessWidget {
  const PhoneStep({super.key});

  @override
  Widget build(BuildContext context) => _OneFieldStep(
    title: 'מספר הטלפון שלכם',
    subtitle: 'כך נוכל ליצור איתכם קשר. המספר לא יוצג ללקוחות.',
    label: 'טלפון',
    hint: '050-1234567',
    helper: 'המספר שהזנתם בעת יצירת החשבון',
    field: 'phone',
    ltr: true,
    keyboardType: TextInputType.phone,
    initial: (ref) => ref.read(wizardProvider).phone,
    onChanged: (ref, v) => ref.read(wizardProvider.notifier).setPhone(v),
    onSave: (ref) => ref.read(wizardProvider.notifier).savePhone(),
    primary: 'אישור והמשך',
  );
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
