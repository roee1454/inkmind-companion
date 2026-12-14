import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/ui.dart';
import '../data/settings_models.dart';
import '../logic/settings_format.dart';
import '../state/settings_state.dart';
import '../widgets/settings_frame.dart';
import '../widgets/submit_mixin.dart';

/// What happens when a client cancels, and the health declaration they sign before a tattoo. Plus the review link
/// the studio hands out afterwards.
class PolicyScreen extends ConsumerWidget {
  const PolicyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final admin = ref.watch(settingsViewerProvider).isAdmin;
    return SettingsPageFrame(
      title: 'ביטולים והצהרת בריאות',
      body: SectionView<StudioPolicy>(
        value: ref.watch(policyProvider),
        onRetry: ref.read(policyProvider.notifier).retry,
        skeleton: const FormSkeleton(fields: 4),
        builder: (context, policy) =>
            PolicyForm(policy: policy, canEdit: admin),
      ),
    );
  }
}

/// Hours before the visit that the client can still cancel for free.
const cancellationChoices = [0, 12, 24, 48, 72, 168];

/// How long a signed declaration stays valid, in months (-1 never, 0 every visit).
const validityChoices = [-1, 0, 6, 12, 24];

String cancellationChoiceLabel(int hours) => switch (hours) {
  0 => 'בכל שלב, בלי חיוב',
  12 => 'עד 12 שעות לפני',
  24 => 'עד יום לפני',
  48 => 'עד יומיים לפני',
  72 => 'עד 3 ימים לפני',
  168 => 'עד שבוע לפני',
  _ => 'עד $hours שעות לפני',
};

/// A link is empty (clears it) or starts with http:// or https://, as the server's check does.
String? linkCheck(String text) {
  final t = text.trim();
  if (t.isEmpty) return null;
  final uri = Uri.tryParse(t);
  return uri != null &&
          (uri.scheme == 'http' || uri.scheme == 'https') &&
          uri.host.contains('.')
      ? null
      : 'נא להזין קישור תקין (מתחיל ב-https://)';
}

class PolicyForm extends ConsumerStatefulWidget {
  const PolicyForm({super.key, required this.policy, required this.canEdit});

  final StudioPolicy policy;
  final bool canEdit;

  @override
  ConsumerState<PolicyForm> createState() => _PolicyFormState();
}

class _PolicyFormState extends ConsumerState<PolicyForm> with SubmitMixin {
  late int _cutoff = widget.policy.cancellationCutoffHours;
  late int _validity = widget.policy.healthDeclarationValidityMonths;
  late final _form = TextEditingController(
    text: widget.policy.healthDeclarationFormUrl ?? '',
  );
  late final _review = TextEditingController(
    text: widget.policy.reviewLink ?? '',
  );

  @override
  void dispose() {
    _form.dispose();
    _review.dispose();
    super.dispose();
  }

  StudioPolicy get _saved => widget.policy;

  bool get _formChanged =>
      _form.text.trim() != (_saved.healthDeclarationFormUrl ?? '');
  bool get _reviewChanged => _review.text.trim() != (_saved.reviewLink ?? '');
  bool get _dirty =>
      _cutoff != _saved.cancellationCutoffHours ||
      _validity != _saved.healthDeclarationValidityMonths ||
      _formChanged ||
      _reviewChanged;

  Future<void> _save() => send(
    {
      'healthDeclarationFormUrl': linkCheck(_form.text),
      'reviewLink': linkCheck(_review.text),
    },
    () => ref
        .read(policyProvider.notifier)
        .save(
          cancellationCutoffHours: _cutoff != _saved.cancellationCutoffHours
              ? _cutoff
              : null,
          healthDeclarationValidityMonths:
              _validity != _saved.healthDeclarationValidityMonths
              ? _validity
              : null,
          // An empty link clears it on the server.
          healthDeclarationFormUrl: _formChanged ? _form.text.trim() : null,
          reviewLink: _reviewChanged ? _review.text.trim() : null,
        ),
    done: 'המדיניות נשמרה',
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
        FormSection(
          title: 'ביטולים',
          children: [
            ChoiceField<int>(
              label: 'ביטול ללא חיוב',
              title: 'עד מתי אפשר לבטל בחינם',
              helper: 'אחרי המועד הזה, ביטול עולה ללקוח את המקדמה.',
              enabled: enabled,
              value: _cutoff,
              options: [
                for (final h in {
                  ...cancellationChoices,
                  _cutoff,
                }.toList()..sort())
                  AppOption(h, cancellationChoiceLabel(h)),
              ],
              onChanged: (v) => setState(() => _cutoff = v),
            ),
          ],
        ),
        FormSection(
          title: 'הצהרת בריאות',
          children: [
            AppTextField(
              label: 'קישור לטופס הצהרת בריאות',
              hint: 'https://',
              helper: 'הלקוח מקבל את הקישור לפני התור. השאירו ריק אם אין טופס.',
              controller: _form,
              enabled: enabled,
              ltr: true,
              keyboardType: TextInputType.url,
              errorText: fieldError('healthDeclarationFormUrl'),
              onChanged: (_) {
                clearError('healthDeclarationFormUrl');
                setState(() {});
              },
            ),
            ChoiceField<int>(
              label: 'תוקף הצהרת הבריאות',
              title: 'כמה זמן ההצהרה בתוקף',
              helper: 'אחרי שהתוקף עובר, הלקוח ימלא את הטופס מחדש.',
              enabled: enabled,
              value: _validity,
              options: [
                for (final m in {
                  ...validityChoices,
                  _validity,
                }.toList()..sort())
                  AppOption(m, validityLabel(m)),
              ],
              onChanged: (v) => setState(() => _validity = v),
            ),
          ],
        ),
        FormSection(
          title: 'אחרי הטיפול',
          children: [
            AppTextField(
              label: 'קישור לביקורת בגוגל',
              hint: 'https://g.page/r/…',
              helper: 'נשלח ללקוחות אחרי שהקעקוע הסתיים.',
              controller: _review,
              enabled: enabled,
              ltr: true,
              keyboardType: TextInputType.url,
              errorText: fieldError('reviewLink'),
              onChanged: (_) {
                clearError('reviewLink');
                setState(() {});
              },
            ),
          ],
        ),
      ],
    );
  }
}
