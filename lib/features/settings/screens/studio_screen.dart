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
      fill: true,
      body: SectionView<StudioInfo>(
        value: ref.watch(studioProvider),
        onRetry: ref.read(studioProvider.notifier).retry,
        skeleton: context.onCard ? const _DeskSkeleton() : const FormSkeleton(fields: 2),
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
  /// The logo is on its way out: the progress stands on its own button, not in the save bar.
  bool _removing = false;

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
    setState(() => _removing = true);
    await send(
      const {},
      ref.read(studioProvider.notifier).removeLogo,
      done: 'הלוגו הוסר',
    );
    if (mounted) setState(() => _removing = false);
  }

  static const _addressHelp = 'הבוט כותב אותה ללקוח בהודעת "התור נקבע" וכששואלים איפה אתם.';

  /// The logo, on a computer: one line, and nothing said where there is a logo to see.
  Widget _logoLine() {
    final studio = widget.studio;
    return SettingsLine(
      leading: Padding(
        padding: const EdgeInsetsDirectional.only(end: Space.xs),
        child: AppAvatar(
          size: AvatarSize.large,
          initials: initialsOf(studio.name),
          image: studio.logoUrl == null ? null : NetworkImage(studio.logoUrl!),
        ),
      ),
      title: 'לוגו',
      note: studio.logoUrl == null ? 'עדיין אין לוגו לסטודיו.' : null,
      control: studio.logoUrl != null && widget.canEdit
          ? SettingsLineAction('הסרה', busy: _removing, onPressed: busy ? null : _removeLogo)
          : null,
    );
  }

  /// What the server was set up with, on a computer.
  Widget _fixed() => SettingsGroup(
    title: 'נקבע בהקמת השרת',
    intro: 'אי אפשר לשנות מכאן.',
    margin: EdgeInsets.zero,
    children: [
      SettingsLine(title: 'אזור זמן', state: SettingsLineValue(widget.studio.timezone, strong: true, ltr: true)),
      SettingsLine(title: 'מטבע', state: SettingsLineValue(_currency(widget.studio.currency), strong: true)),
    ],
  );

  /// The page on a computer for whoever may only read it: facts, not dead fields.
  Widget _facts() {
    final address = widget.studio.address ?? '';
    return SettingsForm(
      readOnly: true,
      children: [
        SettingsGroup(
          margin: EdgeInsets.zero,
          children: [
            _logoLine(),
            SettingsLine(title: 'שם הסטודיו', state: SettingsLineValue(widget.studio.name, strong: true)),
            SettingsLine(
              title: 'כתובת הסטודיו',
              note: _addressHelp,
              state: SettingsLineValue(address.isEmpty ? 'לא הוגדר' : address, strong: address.isNotEmpty),
            ),
          ],
        ),
        _fixed(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final studio = widget.studio;
    final card = context.onCard;
    if (card && !widget.canEdit) return _facts();
    return SettingsForm(
      readOnly: !widget.canEdit,
      dirty: _dirty,
      busy: busy && !(card && _removing),
      onSave: widget.canEdit ? _save : null,
      children: [
        ?errorBanner,
        if (card) _logoLine() else Row(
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
                  if (!context.onPhone)
                    Text(
                      studio.logoUrl == null
                          ? 'עדיין אין לוגו לסטודיו.'
                          : 'הלוגו של הסטודיו.',
                      style: context.under.copyWith(color: c.textSecondary),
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
          helper: _addressHelp,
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
        if (card) _fixed() else SettingsGroup(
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

/// The page on a computer while it loads.
class _DeskSkeleton extends StatelessWidget {
  const _DeskSkeleton();

  @override
  Widget build(BuildContext context) => SettingsForm(
    children: [
      const SettingsLineSkeleton(titleWidth: 48, note: 130, mark: AppSkeleton.circle(size: 56), end: null),
      for (final width in const [86.0, 104.0])
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Space.sm,
          children: [AppSkeleton(width: width, height: 14), const AppSkeleton(height: 46, radius: Radii.inner)],
        ),
    ],
  );
}
