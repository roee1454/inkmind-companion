import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/forms/submit_state.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../team/widgets/team_sheet.dart';
import '../data/settings_models.dart';
import '../logic/closures_logic.dart';
import '../logic/settings_format.dart';
import '../state/settings_state.dart';
import '../widgets/settings_frame.dart';

Future<void> showClosureSheet(BuildContext context, {Closure? closure}) => showTeamSheet<void>(context, (_) => ClosureSheet(closure: closure));

/// Add a closed day, or change one: its date and the reason shown to clients. Whether it repeats every year is chosen when
/// it is added, because the server does not let an existing closure change that.
class ClosureSheet extends ConsumerStatefulWidget {
  const ClosureSheet({super.key, this.closure});

  final Closure? closure;

  @override
  ConsumerState<ClosureSheet> createState() => _ClosureSheetState();
}

class _ClosureSheetState extends ConsumerState<ClosureSheet> {
  late DateTime? _date = widget.closure?.day;
  late bool _recurring = widget.closure?.isRecurring ?? false;
  late final _reason = TextEditingController(text: widget.closure?.reason ?? '');
  SubmitState _submit = const SubmitState();

  bool get _editing => widget.closure != null;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showAppDatePicker(context, initial: _date ?? now, firstYear: now.year, lastYear: now.year + 5, title: 'תאריך הסגירה');
    if (picked != null) setState(() => _date = DateTime(picked.year, picked.month, picked.day));
  }

  Future<void> _save() async {
    final date = _date;
    if (date == null) return setState(() => _submit = const SubmitState(fieldErrors: {'date': 'נא לבחור תאריך'}));
    setState(() => _submit = const SubmitState(submitting: true));
    final section = ref.read(closuresProvider.notifier);
    final reason = _reason.text.trim();
    try {
      if (_editing) {
        final c = widget.closure!;
        await section.edit(c.id, date: isoDate(date) == c.date ? null : isoDate(date), reason: reason == (c.reason ?? '') ? null : reason);
      } else {
        await section.add(date: isoDate(date), reason: reason.isEmpty ? null : reason, recurring: _recurring);
      }
      if (!mounted) return;
      Navigator.of(context).pop();
      AppToast.show(context, _editing ? 'יום הסגירה עודכן' : 'יום הסגירה נוסף');
    } on AppError catch (e) {
      if (mounted) setState(() => _submit = stateAfterFailure(e));
    }
  }

  Future<void> _delete() async {
    final c = widget.closure!;
    final sure = await showAppDialog(
      context,
      title: 'מחיקת יום סגירה',
      body: 'הסטודיו ייפתח שוב לתורים ב${c.isRecurring ? '-${dayMonth(c.day)} בכל שנה' : '־${closureDateLabel(c.day)}'}.',
      confirmLabel: 'מחיקה',
      cancelLabel: 'ביטול',
      destructive: true,
    );
    if (sure != true || !mounted) return;
    setState(() => _submit = const SubmitState(submitting: true));
    try {
      await ref.read(closuresProvider.notifier).remove(c.id);
      if (!mounted) return;
      Navigator.of(context).pop();
      AppToast.show(context, 'יום הסגירה נמחק');
    } on AppError catch (e) {
      if (mounted) setState(() => _submit = stateAfterFailure(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = _submit.submitting;
    return TeamSheetFrame(
      title: _editing ? 'עריכת יום סגירה' : 'יום סגירה חדש',
      onClose: () => Navigator.of(context).pop(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.lg,
        children: [
          if (_submit.error != null) AppBanner(message: _submit.error!.message, tone: FeedbackTone.danger),
          AppSelectField(
            label: 'תאריך',
            hint: 'בחירת תאריך',
            value: _date == null ? null : closureDateLabel(_date!),
            leadingIcon: AppIcons.calendar,
            enabled: !busy,
            errorText: _submit.fieldErrors['date'],
            onTap: _pickDate,
          ),
          AppTextField(
            label: 'סיבה (אפשר להשאיר ריק)',
            hint: 'לדוגמה: חופשה משפחתית',
            helper: 'הסיבה מוצגת ללקוח כשהוא מנסה לקבוע תור ליום הזה.',
            controller: _reason,
            enabled: !busy,
            errorText: _submit.fieldErrors['reason'],
            textInputAction: TextInputAction.done,
          ),
          if (!_editing)
            SwitchRow(
              title: 'חוזר מדי שנה',
              description: 'סגור באותו יום ובאותו חודש בכל שנה (למשל ראש השנה האזרחית).',
              value: _recurring,
              onChanged: busy ? null : (v) => setState(() => _recurring = v),
            )
          else if (widget.closure!.isRecurring)
            const AppBanner(
              message: 'יום הסגירה הזה חוזר מדי שנה. אפשר לשנות את התאריך והסיבה; כדי לבטל את החזרה, מחקו אותו והוסיפו מחדש.',
              tone: FeedbackTone.neutral,
            ),
          if (_editing)
            AppButton(
              label: 'מחיקת יום הסגירה',
              style: AppButtonStyle.danger,
              size: AppButtonSize.small,
              icon: AppIcons.trash,
              expand: true,
              onPressed: busy ? null : _delete,
            ),
        ],
      ),
      footer: SheetActions(
        primaryLabel: busy ? 'שומרים…' : (_editing ? 'שמירה' : 'הוספה'),
        onPrimary: busy ? null : _save,
        secondaryLabel: 'ביטול',
        onSecondary: busy ? null : () => Navigator.of(context).pop(),
      ),
    );
  }
}

Future<void> showHolidaysSheet(BuildContext context) => showTeamSheet<void>(context, (_) => const HolidaysSheet());

/// The Jewish holidays of the next years, to close the studio on in one go. Days that are closures already are left out.
class HolidaysSheet extends ConsumerStatefulWidget {
  const HolidaysSheet({super.key});

  @override
  ConsumerState<HolidaysSheet> createState() => _HolidaysSheetState();
}

class _HolidaysSheetState extends ConsumerState<HolidaysSheet> {
  final _picked = <String>{};
  bool _saving = false;

  Future<void> _add(List<Holiday> all) async {
    final chosen = [
      for (final h in all)
        if (_picked.contains(h.date)) h,
    ];
    setState(() => _saving = true);
    try {
      final added = await ref.read(closuresProvider.notifier).addHolidays(chosen);
      if (!mounted) return;
      Navigator.of(context).pop();
      AppToast.show(context, added == 1 ? 'נוסף יום סגירה אחד' : 'נוספו $added ימי סגירה');
    } on AppError catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        AppToast.show(context, e.message, tone: FeedbackTone.danger);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final holidays = ref.watch(holidaysProvider);
    final closures = ref.watch(closuresProvider).value ?? const <Closure>[];
    final byYear = holidays.hasValue ? newHolidaysByYear(holidays.requireValue, closures) : const <int, List<Holiday>>{};
    final years = byYear.keys.toList()..sort();
    final all = [for (final y in years) ...byYear[y]!];
    return TeamSheetFrame(
      title: 'חגים וימי סגירה',
      subtitle: 'סמנו את הימים שהסטודיו סגור בהם.',
      onClose: () => Navigator.of(context).pop(),
      body: holidays.hasError
          ? AppEmptyState(
              icon: AppIcons.alertCircle,
              title: 'לא הצלחנו לטעון את החגים',
              description: holidays.error is AppError ? (holidays.error! as AppError).message : 'נסו שוב בעוד רגע.',
              actionLabel: 'ניסיון חוזר',
              onAction: () => ref.invalidate(holidaysProvider),
            )
          : !holidays.hasValue
          ? Column(
              spacing: Space.md,
              children: [for (var i = 0; i < 5; i++) const AppSkeleton(height: 44, radius: Radii.md)],
            )
          : all.isEmpty
          ? const AppEmptyState(icon: AppIcons.check, title: 'כל החגים כבר ברשימה', description: 'אין חגים חדשים להוסיף.')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final year in years) ...[
                  SectionHeader(
                    title: '$year',
                    actionLabel: byYear[year]!.every((h) => _picked.contains(h.date)) ? 'ביטול הבחירה' : 'בחירת הכל',
                    onAction: () => setState(() {
                      final dates = [for (final h in byYear[year]!) h.date];
                      byYear[year]!.every((h) => _picked.contains(h.date)) ? _picked.removeAll(dates) : _picked.addAll(dates);
                    }),
                  ),
                  for (final h in byYear[year]!)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() => _picked.contains(h.date) ? _picked.remove(h.date) : _picked.add(h.date)),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: Space.xs),
                        child: Row(
                          children: [
                            AppCheckbox(value: _picked.contains(h.date), onChanged: (v) => setState(() => v ? _picked.add(h.date) : _picked.remove(h.date))),
                            const SizedBox(width: Space.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(h.hebrew, style: AppText.labelLarge.copyWith(color: c.textPrimary)),
                                  Text(closureDateLabel(DateTime.parse(h.date)), style: AppText.bodySmall.copyWith(color: c.textSecondary)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: Space.md),
                ],
                Text('מקור רשימת החגים: Hebcal.com (CC BY).', style: AppText.caption.copyWith(color: c.textTertiary)),
              ],
            ),
      footer: SheetActions(
        primaryLabel: _saving
            ? 'מוסיפים…'
            : (_picked.isEmpty
                  ? 'הוספה'
                  : _picked.length == 1
                  ? 'הוספת יום אחד'
                  : 'הוספת ${_picked.length} ימים'),
        onPrimary: _saving || _picked.isEmpty ? null : () => _add(all),
        secondaryLabel: 'ביטול',
        onSecondary: _saving ? null : () => Navigator.of(context).pop(),
      ),
    );
  }
}
