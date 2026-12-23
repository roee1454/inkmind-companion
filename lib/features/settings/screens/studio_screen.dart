import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/forms/field_rules.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../team/logic/team_format.dart' show initialsOf;
import '../data/settings_models.dart';
import '../state/settings_state.dart';
import '../widgets/settings_frame.dart';
import '../widgets/submit_mixin.dart';

/// The studio's name, address and logo. The time zone and currency are fixed when the server is set up, so they are shown, not offered.
class StudioScreen extends ConsumerWidget {
  const StudioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final admin = ref.watch(settingsViewerProvider).isAdmin;
    return SettingsPageFrame(
      title: 'פרטי הסטודיו',
      body: SectionView<StudioInfo>(
        value: ref.watch(studioProvider),
        onRetry: ref.read(studioProvider.notifier).retry,
        skeleton: const FormSkeleton(fields: 2),
        builder: (context, studio) =>
            StudioForm(studio: studio, canEdit: admin),
      ),
    );
  }
}

/// The form without any loading of its own (the same widget fills the tests and the catalog).
class StudioForm extends ConsumerStatefulWidget {
  const StudioForm({super.key, required this.studio, required this.canEdit});

  final StudioInfo studio;
  final bool canEdit;

  @override
  ConsumerState<StudioForm> createState() => _StudioFormState();
}

class _StudioFormState extends ConsumerState<StudioForm> with SubmitMixin {
  late final _name = TextEditingController(text: widget.studio.name);
  late final _address = TextEditingController(text: _savedAddress);

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    super.dispose();
  }

  String get _savedAddress => widget.studio.address ?? '';
  bool get _addressChanged => _address.text.trim() != _savedAddress;
  bool get _dirty => _name.text.trim() != widget.studio.name || _addressChanged;

  String? _checkName() {
    final text = _name.text.trim();
    if (FieldRules.studioName(text) != null) return FieldRules.studioName(text);
    return text.length < 2 ? 'נא להזין שם סטודיו תקין (לפחות 2 תווים)' : null;
  }

  String? _checkAddress() => _address.text.trim().length > 200
      ? 'הכתובת ארוכה מדי (עד 200 תווים)'
      : null;

  Future<void> _save() => send(
    {'studioName': _checkName(), 'address': _checkAddress()},
    () => ref
        .read(studioProvider.notifier)
        .save(
          name: _name.text.trim(),
          address: _addressChanged ? _address.text.trim() : null,
        ),
    done: 'פרטי הסטודיו נשמרו',
  );

  Future<void> _removeLogo() async {
    final sure = await showAppDialog(
      context,
      title: 'הסרת הלוגו',
      body: 'הלוגו יימחק מהסטודיו. אפשר להעלות אחר אחר כך.',
      confirmLabel: 'הסרה',
      cancelLabel: 'ביטול',
      destructive: true,
    );
    if (sure != true) return;
    await send(
      const {},
      ref.read(studioProvider.notifier).removeLogo,
      done: 'הלוגו הוסר',
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final studio = widget.studio;
    return SettingsForm(
      readOnly: !widget.canEdit,
      dirty: _dirty,
      busy: busy,
      onSave: widget.canEdit ? _save : null,
      children: [
        ?errorBanner,
        Row(
          children: [
            AppAvatar(
              size: AvatarSize.large,
              initials: initialsOf(studio.name),
              image: studio.logoUrl == null
                  ? null
                  : NetworkImage(studio.logoUrl!),
            ),
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'לוגו',
                    style: AppText.labelLarge.copyWith(color: c.textPrimary),
                  ),
                  Text(
                    studio.logoUrl == null
                        ? 'עדיין אין לוגו לסטודיו.'
                        : 'הלוגו של הסטודיו.',
                    style: AppText.bodySmall.copyWith(color: c.textSecondary),
                  ),
                ],
              ),
            ),
            if (studio.logoUrl != null && widget.canEdit)
              AppButton(
                label: 'הסרה',
                style: AppButtonStyle.tertiary,
                size: AppButtonSize.small,
                onPressed: busy ? null : _removeLogo,
              ),
          ],
        ),
        AppTextField(
          label: 'שם הסטודיו',
          controller: _name,
          enabled: widget.canEdit && !busy,
          errorText: fieldError('studioName'),
          textInputAction: TextInputAction.next,
          onChanged: (_) {
            clearError('studioName');
            setState(() {});
          },
        ),
        AppTextField(
          label: 'כתובת הסטודיו',
          hint: 'רחוב, מספר, קומה ועיר',
          helper: 'הבוט כותב אותה ללקוח בהודעת "התור נקבע" וכששואלים איפה אתם.',
          controller: _address,
          enabled: widget.canEdit && !busy,
          errorText: fieldError('address'),
          textInputAction: TextInputAction.done,
          onChanged: (_) {
            clearError('address');
            setState(() {});
          },
          onSubmitted: (_) => _dirty ? _save() : null,
        ),
        SettingsGroup(
          margin: EdgeInsets.zero,
          inset: true,
          footer:
              'אזור הזמן והמטבע נקבעים בהקמת השרת ואי אפשר לשנות אותם מכאן.',
          children: [
            KeyValueRow(
              label: 'אזור זמן',
              valueWidget: LtrText(studio.timezone),
            ),
            KeyValueRow(label: 'מטבע', value: _currency(studio.currency)),
          ],
        ),
      ],
    );
  }

  static String _currency(String code) => switch (code) {
    'ILS' => 'שקל חדש (₪)',
    'USD' => 'דולר (\$)',
    'EUR' => 'אירו (€)',
    _ => code,
  };
}
