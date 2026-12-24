import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../ui/ui.dart';
import '../data/onboarding_models.dart';
import '../state/wizard_controller.dart';
import '../state/wizard_state.dart';
import '../widgets/wizard_scaffold.dart';
import 'onboarding_screen.dart';

/// Inviting the first team member: a form, then the link to share (shown once).
class InviteStep extends ConsumerStatefulWidget {
  const InviteStep({super.key});

  @override
  ConsumerState<InviteStep> createState() => _InviteStepState();
}

class _InviteStepState extends ConsumerState<InviteStep> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _link = TextEditingController();
  InviteRole _role = InviteRole.staff;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _link.dispose();
    super.dispose();
  }

  static String _roleLabel(InviteRole r) => r == InviteRole.admin ? 'מנהל' : 'צוות';

  Future<void> _pickRole() async {
    final picked = await showAppOptionsSheet<InviteRole>(
      context,
      title: 'תפקיד',
      selected: _role,
      options: [for (final r in InviteRole.values) AppOption(r, _roleLabel(r))],
    );
    if (picked != null) setState(() => _role = picked);
  }

  Future<void> _send() async {
    final ok = await ref.read(wizardProvider.notifier).inviteMember(name: _name.text, email: _email.text, role: _role);
    if (ok) {
      _name.clear();
      _email.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final wizard = ref.watch(wizardProvider);
    final notifier = ref.read(wizardProvider.notifier);
    final invite = wizard.invite;
    final busy = wizard.submit.submitting;
    if (invite != null) return _sent(context, wizard, notifier);

    return WizardScaffold(
      title: 'הזמנת צוות',
      subtitle: context.explain('שלחו הזמנה לאמנים ולעובדים. הם יקבלו קישור להגדרת סיסמה.') ?? '',
      number: wizard.number,
      total: wizard.total,
      onBack: notifier.back,
      fields: [
        ?errorBanner(wizard.submit.error),
        AppTextField(
          label: 'שם מלא',
          hint: 'ליאור לוי',
          controller: _name,
          enabled: !busy,
          errorText: wizard.submit.fieldErrors['name'],
          textInputAction: TextInputAction.next,
          onChanged: (_) => notifier.clearField('name'),
        ),
        AppTextField(
          label: 'אימייל',
          hint: 'name@studio.com',
          controller: _email,
          enabled: !busy,
          ltr: true,
          keyboardType: TextInputType.emailAddress,
          errorText: wizard.submit.fieldErrors['email'],
          textInputAction: TextInputAction.done,
          onChanged: (_) => notifier.clearField('email'),
          onSubmitted: (_) => _send(),
        ),
        AppSelectField(label: 'תפקיד', value: _roleLabel(_role), enabled: !busy, onTap: _pickRole),
      ],
      actions: [
        AppButton(label: 'שליחת הזמנה', expand: true, loading: busy, onPressed: busy ? null : _send),
        AppButton(label: 'דלגו לבינתיים', expand: true, style: AppButtonStyle.tertiary, onPressed: busy ? null : notifier.continueFromInvite),
      ],
    );
  }

  Widget _sent(BuildContext context, WizardState wizard, WizardController notifier) {
    final invite = wizard.invite!;
    _link.text = invite.inviteUrl;
    return WizardScaffold(
      title: 'ההזמנה נשלחה',
      subtitle: context.explain('שלחנו אימייל ל${wizard.invitedName}. אפשר גם לשלוח לו את הקישור בעצמכם.') ?? '',
      number: wizard.number,
      total: wizard.total,
      onBack: notifier.back,
      fields: [
        if (invite.emailSent)
          AppBanner(message: 'האימייל נשלח אל ${wizard.invitedEmail}')
        else
          const AppBanner(message: 'לא הצלחנו לשלוח אימייל. שלחו את הקישור בעצמכם.', tone: FeedbackTone.warning),
        AppTextField(label: 'קישור הזמנה', controller: _link, enabled: false, ltr: true),
        AppButton(
          label: 'העתקת קישור',
          style: AppButtonStyle.secondary,
          size: AppButtonSize.small,
          icon: AppIcons.copy,
          expand: true,
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: invite.inviteUrl));
            if (context.mounted) AppToast.show(context, 'הקישור הועתק');
          },
        ),
        const AppBanner(message: 'הקישור מוצג פעם אחת בלבד. שמרו אותו לפני שתמשיכו.', tone: FeedbackTone.danger),
      ],
      actions: [
        AppButton(label: 'המשך', expand: true, onPressed: notifier.continueFromInvite),
        AppButton(label: 'הזמנת עוד חבר צוות', expand: true, style: AppButtonStyle.tertiary, onPressed: notifier.inviteAnother),
      ],
    );
  }
}
