import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/forms/field_rules.dart';
import '../../../core/forms/submit_state.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/team_models.dart';
import '../logic/team_format.dart';
import '../state/team_state.dart';
import '../widgets/role_field.dart';
import '../widgets/team_sheet.dart';

/// Inviting a member: a form, then the link to share (shown once).
Future<void> showInviteSheet(BuildContext context) => showTeamSheet<void>(context, (_) => const InviteMemberSheet());

/// The new link for a member who had not accepted yet.
Future<void> showInviteLinkSheet(BuildContext context, {required String name, required MemberInvite invite}) =>
    showTeamSheet<void>(context, (_) => InviteLinkSheet(name: name, invite: invite));

class InviteMemberSheet extends ConsumerStatefulWidget {
  const InviteMemberSheet({super.key});

  @override
  ConsumerState<InviteMemberSheet> createState() => _InviteMemberSheetState();
}

class _InviteMemberSheetState extends ConsumerState<InviteMemberSheet> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  StaffRole _role = StaffRole.staff;
  SubmitState _submit = const SubmitState();
  MemberInvite? _sent;
  String _sentName = '';
  String _sentEmail = '';

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  static const _roles = [StaffRole.staff, StaffRole.admin];

  Future<void> _pickRole() async {
    final picked = await showAppOptionsSheet<StaffRole>(
      context,
      title: 'תפקיד',
      selected: _role,
      options: [for (final r in _roles) AppOption(r, roleLabel(r))],
    );
    if (picked != null) setState(() => _role = picked);
  }

  Future<void> _send() async {
    final checks = failedChecks({'name': FieldRules.name(_name.text), 'email': FieldRules.email(_email.text)});
    if (checks.isNotEmpty) return setState(() => _submit = SubmitState(fieldErrors: checks));
    setState(() => _submit = const SubmitState(submitting: true));
    try {
      final invite = await ref.read(teamListProvider.notifier).invite(name: _name.text.trim(), email: _email.text.trim(), role: _role);
      if (!mounted) return;
      setState(() {
        _sent = invite;
        _sentName = _name.text.trim();
        _sentEmail = _email.text.trim();
        _submit = const SubmitState();
      });
    } on AppError catch (e) {
      if (mounted) setState(() => _submit = stateAfterFailure(e));
    }
  }

  void _another() => setState(() {
    _sent = null;
    _name.clear();
    _email.clear();
    _role = StaffRole.staff;
  });

  @override
  Widget build(BuildContext context) {
    final sent = _sent;
    if (sent != null) {
      return TeamSheetFrame(
        title: 'ההזמנה נשלחה',
        subtitle: _sentName,
        body: InviteLinkBody(invite: sent, email: _sentEmail),
        footer: SheetActions(
          primaryLabel: 'סיום',
          onPrimary: () => Navigator.of(context).pop(),
          secondaryLabel: 'הזמנת עוד חבר צוות',
          onSecondary: _another,
        ),
      );
    }
    final busy = _submit.submitting;
    return TeamSheetFrame(
      title: 'הזמנת איש צוות',
      subtitle: context.explain('ההזמנה נשלחת באימייל עם קישור להצטרפות.'),
      onClose: () => Navigator.of(context).pop(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.lg,
        children: [
          if (_submit.error != null) AppBanner(message: _submit.error!.message, tone: FeedbackTone.danger),
          AppTextField(
            label: 'שם מלא',
            hint: 'ליאור לוי',
            controller: _name,
            autofocus: context.onDesk,
            enabled: !busy,
            errorText: _submit.fieldErrors['name'],
            textInputAction: TextInputAction.next,
            onChanged: (_) => _clear('name'),
          ),
          AppTextField(
            label: 'אימייל',
            hint: 'name@studio.com',
            controller: _email,
            enabled: !busy,
            ltr: true,
            keyboardType: TextInputType.emailAddress,
            errorText: _submit.fieldErrors['email'],
            textInputAction: TextInputAction.done,
            onChanged: (_) => _clear('email'),
            onSubmitted: (_) => _send(),
          ),
          if (context.onDesk)
            // What the role may do stands outside the field, so that the menu opens right under it.
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Space.xs,
              children: [
                RoleField(label: 'תפקיד', value: _role, roles: _roles, onChanged: busy ? null : (r) => setState(() => _role = r)),
                Text(roleHint(_role), style: context.meta.copyWith(color: context.colors.textSecondary)),
              ],
            )
          else
            AppSelectField(label: 'תפקיד', value: roleLabel(_role), helper: roleHint(_role), enabled: !busy, onTap: _pickRole),
        ],
      ),
      footer: SheetActions(
        primaryLabel: busy ? 'שולחים…' : 'שליחת הזמנה',
        loading: context.onDesk && busy,
        onPrimary: busy ? null : _send,
        secondaryLabel: 'ביטול',
        onSecondary: busy ? null : () => Navigator.of(context).pop(),
      ),
    );
  }

  void _clear(String field) {
    if (_submit.fieldErrors.containsKey(field) || _submit.error != null) {
      setState(() => _submit = SubmitState(fieldErrors: {..._submit.fieldErrors}..remove(field)));
    }
  }
}

/// A fresh link for a pending member.
class InviteLinkSheet extends StatelessWidget {
  const InviteLinkSheet({super.key, required this.name, required this.invite});

  final String name;
  final MemberInvite invite;

  @override
  Widget build(BuildContext context) => TeamSheetFrame(
    title: 'הזמנה חדשה נשלחה',
    subtitle: name,
    body: InviteLinkBody(invite: invite),
    footer: SheetActions(primaryLabel: 'סיום', onPrimary: () => Navigator.of(context).pop()),
  );
}

/// The result of an invite: was the mail sent, the link to copy, and the warning that it is shown once.
class InviteLinkBody extends StatefulWidget {
  const InviteLinkBody({super.key, required this.invite, this.email});

  final MemberInvite invite;
  final String? email;

  @override
  State<InviteLinkBody> createState() => _InviteLinkBodyState();
}

class _InviteLinkBodyState extends State<InviteLinkBody> {
  late final _link = TextEditingController(text: widget.invite.inviteUrl);

  @override
  void dispose() {
    _link.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final invite = widget.invite;
    final desk = context.onDesk;
    final copy = AppButton(
      label: 'העתקת קישור',
      style: AppButtonStyle.secondary,
      size: AppButtonSize.small,
      icon: AppIcons.copy,
      expand: !desk,
      onPressed: () async {
        await Clipboard.setData(ClipboardData(text: invite.inviteUrl));
        if (context.mounted) AppToast.show(context, 'הקישור הועתק');
      },
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.lg,
      children: [
        if (invite.emailSent)
          AppBanner(icon: desk ? AppIcons.mail : null, message: widget.email == null ? 'שלחנו להם אימייל עם הקישור.' : 'האימייל נשלח אל ${widget.email}')
        else
          const AppBanner(message: 'לא הצלחנו לשלוח אימייל. שלחו להם את הקישור בעצמכם.', tone: FeedbackTone.warning),
        AppTextField(label: 'קישור הזמנה', controller: _link, enabled: false, ltr: true, trailing: desk ? copy : null),
        if (!desk) copy,
        const AppBanner(message: 'הקישור מוצג פעם אחת בלבד. שמרו אותו לפני שתסגרו.', tone: FeedbackTone.danger),
      ],
    );
  }
}
