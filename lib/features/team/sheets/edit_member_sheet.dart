import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/forms/field_rules.dart';
import '../../../core/forms/submit_state.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/team_models.dart';
import '../state/team_state.dart';
import '../widgets/team_sheet.dart';

Future<bool?> showEditMemberSheet(BuildContext context, TeamMember member) =>
    showTeamSheet<bool>(context, (_) => EditMemberSheet(member: member));

/// The details a member keeps about themselves (admins may edit anyone): name, phone, portfolio link and a short bio.
/// E-mail is the sign-in identity, so it is not offered; role and status are changed from the details sheet.
class EditMemberSheet extends ConsumerStatefulWidget {
  const EditMemberSheet({super.key, required this.member});

  final TeamMember member;

  @override
  ConsumerState<EditMemberSheet> createState() => _EditMemberSheetState();
}

class _EditMemberSheetState extends ConsumerState<EditMemberSheet> {
  late final _name = TextEditingController(text: widget.member.name);
  late final _phone = TextEditingController(text: widget.member.phone ?? '');
  late final _portfolio = TextEditingController(text: widget.member.portfolioUrl ?? '');
  late final _bio = TextEditingController(text: widget.member.bio ?? '');
  SubmitState _submit = const SubmitState();

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _portfolio.dispose();
    _bio.dispose();
    super.dispose();
  }

  /// Only real changes are sent; a cleared field is left out, because the server keeps a name, phone and portfolio link once set.
  String? _changed(TextEditingController c, String? before) {
    final now = c.text.trim();
    return now.isEmpty || now == (before ?? '') ? null : now;
  }

  Future<void> _save() async {
    final checks = failedChecks({
      'name': FieldRules.name(_name.text),
      'phone': _phone.text.trim().isEmpty ? null : FieldRules.phone(_phone.text),
      'portfolioUrl': _portfolio.text.trim().isEmpty || _portfolio.text.trim().length >= 3 ? null : 'קישור לתיק עבודות או אינסטגרם',
    });
    if (checks.isNotEmpty) return setState(() => _submit = SubmitState(fieldErrors: checks));
    final m = widget.member;
    final name = _changed(_name, m.name);
    final phone = _changed(_phone, m.phone);
    final portfolio = _changed(_portfolio, m.portfolioUrl);
    // The bio is the one field that may be emptied: an empty text clears it on the server.
    final bio = _bio.text.trim() == (m.bio ?? '') ? null : _bio.text.trim();
    if (name == null && phone == null && portfolio == null && bio == null) return Navigator.of(context).pop(false);
    setState(() => _submit = const SubmitState(submitting: true));
    try {
      await ref.read(teamListProvider.notifier).save(m.id, name: name, phone: phone, portfolioUrl: portfolio, bio: bio);
      if (!mounted) return;
      Navigator.of(context).pop(true);
      AppToast.show(context, 'הפרטים נשמרו');
    } on AppError catch (e) {
      if (mounted) setState(() => _submit = stateAfterFailure(e));
    }
  }

  void _clear(String field) {
    if (_submit.fieldErrors.containsKey(field)) setState(() => _submit = SubmitState(fieldErrors: {..._submit.fieldErrors}..remove(field)));
  }

  @override
  Widget build(BuildContext context) {
    final busy = _submit.submitting;
    return TeamSheetFrame(
      title: 'עריכת פרטים',
      subtitle: widget.member.email,
      onClose: () => Navigator.of(context).pop(false),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.lg,
        children: [
          if (_submit.error != null) AppBanner(message: _submit.error!.message, tone: FeedbackTone.danger),
          AppTextField(
            label: 'שם מלא',
            controller: _name,
            enabled: !busy,
            errorText: _submit.fieldErrors['name'],
            textInputAction: TextInputAction.next,
            onChanged: (_) => _clear('name'),
          ),
          AppTextField(
            label: 'טלפון',
            hint: '050-1234567',
            controller: _phone,
            enabled: !busy,
            ltr: true,
            keyboardType: TextInputType.phone,
            errorText: _submit.fieldErrors['phone'],
            textInputAction: TextInputAction.next,
            onChanged: (_) => _clear('phone'),
          ),
          AppTextField(
            label: 'תיק עבודות',
            hint: 'instagram.com/yourname',
            helper: 'אפשר להחליף את הקישור, אבל לא למחוק אותו.',
            controller: _portfolio,
            enabled: !busy,
            ltr: true,
            keyboardType: TextInputType.url,
            errorText: _submit.fieldErrors['portfolioUrl'],
            textInputAction: TextInputAction.next,
            onChanged: (_) => _clear('portfolioUrl'),
          ),
          AppTextArea(label: 'אודות', hint: 'כמה מילים על הסגנון והניסיון', controller: _bio, enabled: !busy),
        ],
      ),
      footer: SheetActions(
        primaryLabel: busy ? 'שומרים…' : 'שמירה',
        onPrimary: busy ? null : _save,
        secondaryLabel: 'ביטול',
        onSecondary: busy ? null : () => Navigator.of(context).pop(false),
      ),
    );
  }
}
