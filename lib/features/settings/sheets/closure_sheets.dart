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

Future<void> showClosureSheet(BuildContext context, {Closure? closure}) =>
    showTeamSheet<void>(context, (_) => ClosureSheet(closure: closure));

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
  late final _reason = TextEditingController(
    text: widget.closure?.reason ?? '',
  );
  SubmitState _submit = const SubmitState();

  /// Which of the two is running, so that on a computer its own button says so.
  bool _deleting = false;

  bool get _editing => widget.closure != null;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final date = _date;
    if (date == null)
      return setState(
        () => _submit = const SubmitState(
          fieldErrors: {'date': 'נא לבחור תאריך'},
        ),
      );
    setState(() => _submit = const SubmitState(submitting: true));
    final section = ref.read(closuresProvider.notifier);
    final reason = _reason.text.trim();
    try {
      if (_editing) {
        final c = widget.closure!;
        await section.edit(
          c.id,
          date: isoDate(date) == c.date ? null : isoDate(date),
          reason: reason == (c.reason ?? '') ? null : reason,
        );
      } else {
        await section.add(
          date: isoDate(date),
          reason: reason.isEmpty ? null : reason,
          recurring: _recurring,
        );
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
      body:
          'הסטודיו ייפתח שוב לתורים ב${c.isRecurring ? '־${dayMonth(c.day)} בכל שנה' : context.onDesk ? closureDay(c.day) : closureDateLabel(c.day)}.',
      confirmLabel: 'מחיקה',
      cancelLabel: 'ביטול',
      destructive: true,
    );
    if (sure != true || !mounted) return;
    setState(() {
      _submit = const SubmitState(submitting: true);
      _deleting = true;
    });
    try {
      await ref.read(closuresProvider.notifier).remove(c.id);
      if (!mounted) return;
      Navigator.of(context).pop();
      AppToast.show(context, 'יום הסגירה נמחק');
    } on AppError catch (e) {
      if (!mounted) return;
      setState(() {
        _submit = stateAfterFailure(e);
        _deleting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = _submit.submitting;
    final desk = context.onDesk;
    final deleting = desk && _deleting;
    return TeamSheetFrame(
      title: _editing ? 'עריכת יום סגירה' : 'יום סגירה חדש',
      onClose: () => Navigator.of(context).pop(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.lg,
        children: [
          if (_submit.error != null)
            AppBanner(
              message: _submit.error!.message,
              tone: FeedbackTone.danger,
            ),
          AppDateField(
            label: 'תאריך',
            value: _date,
            text: desk ? closureDay : closureDateLabel,
            title: 'תאריך הסגירה',
            firstYear: DateTime.now().year,
            lastYear: DateTime.now().year + 5,
            enabled: !busy,
            errorText: _submit.fieldErrors['date'],
            onChanged: (d) => setState(() => _date = d),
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
              description:
                  'סגור באותו יום ובאותו חודש בכל שנה (למשל ראש השנה האזרחית).',
              value: _recurring,
              onChanged: busy ? null : (v) => setState(() => _recurring = v),
            )
          else if (widget.closure!.isRecurring && desk)
            const AppBanner(
              title: 'יום הסגירה הזה חוזר מדי שנה',
              message: 'אפשר לשנות את התאריך והסיבה. כדי לבטל את החזרה, מחקו אותו והוסיפו מחדש.',
            )
          else if (widget.closure!.isRecurring)
            const AppBanner(
              message: 'יום הסגירה הזה חוזר מדי שנה. אפשר לשנות את התאריך והסיבה; כדי לבטל את החזרה, מחקו אותו והוסיפו מחדש.',
              tone: FeedbackTone.neutral,
            ),
          if (_editing && !desk)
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
        primaryLabel: busy && !deleting ? 'שומרים…' : (_editing ? 'שמירה' : 'הוספה'),
        onPrimary: busy ? null : _save,
        secondaryLabel: 'ביטול',
        onSecondary: busy ? null : () => Navigator.of(context).pop(),
        loading: busy && desk && !deleting,
        end: _editing
            ? AppButton(
                label: deleting ? 'מוחקים…' : 'מחיקת יום הסגירה',
                icon: AppIcons.trash,
                style: AppButtonStyle.dangerSubtle,
                loading: deleting,
                onPressed: busy ? null : _delete,
              )
            : null,
      ),
    );
  }
}

Future<void> showHolidaysSheet(BuildContext context) =>
    showTeamSheet<void>(context, (_) => const HolidaysSheet());

/// The Jewish holidays, each once whatever the year. Switching one on closes the studio on every day of it, in every year;
/// switching it off opens the studio again. The change is made as the switch is flipped.
class HolidaysSheet extends ConsumerStatefulWidget {
  const HolidaysSheet({super.key});

  @override
  ConsumerState<HolidaysSheet> createState() => _HolidaysSheetState();
}

class _HolidaysSheetState extends ConsumerState<HolidaysSheet> {
  bool _minor = false;

  /// What the switches show after a change, until the list is read again; the holidays being changed.
  final _closed = <String, bool>{};
  final _busy = <String>{};

  /// The list that was on show, which a computer keeps while the switch of the minor holidays brings the other one.
  List<Holiday>? _shown;

  Future<void> _toggle(Holiday h, bool close) async {
    setState(() => _busy.add(h.key));
    final section = ref.read(closuresProvider.notifier);
    try {
      if (close) {
        await section.closeHoliday(h.key);
      } else {
        await section.openHoliday(h.key);
      }
      if (!mounted) return;
      setState(() => _closed[h.key] = close);
      AppToast.show(
        context,
        close
            ? 'הסטודיו יהיה סגור ב${h.hebrew} בכל שנה'
            : 'הסטודיו ייפתח שוב ב${h.hebrew}',
      );
    } on AppError catch (e) {
      if (mounted) AppToast.show(context, e.message, tone: FeedbackTone.danger);
    } finally {
      if (mounted) setState(() => _busy.remove(h.key));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final holidays = ref.watch(holidaysProvider(_minor));
    if (holidays.hasValue) _shown = holidays.requireValue;
    final desk = context.onDesk;
    return TeamSheetFrame(
      title: 'חגים',
      subtitle: context.explain('חג שמסמנים סוגר את הסטודיו בכל ימי החג, בכל שנה.'),
      onClose: () => Navigator.of(context).pop(),
      body: desk
          ? _desk(context, holidays)
          : holidays.hasError
          ? AppEmptyState(
              icon: AppIcons.alertCircle,
              title: 'לא הצלחנו לטעון את החגים',
              description: holidays.error is AppError
                  ? (holidays.error! as AppError).message
                  : 'נסו שוב בעוד רגע.',
              actionLabel: 'ניסיון חוזר',
              onAction: () => ref.invalidate(holidaysProvider(_minor)),
            )
          : !holidays.hasValue
          ? Column(
              spacing: Space.md,
              children: [
                for (var i = 0; i < 5; i++)
                  const AppSkeleton(height: 44, radius: Radii.md),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Space.lg,
              children: [
                for (final h in holidays.requireValue)
                  SwitchRow(
                    title: h.hebrew,
                    detail:
                        '${closureDateLabel(h.day)}${h.days > 1 ? ' · ${h.days} ימים' : ''}',
                    value: _closed[h.key] ?? h.closed,
                    onChanged: _busy.contains(h.key)
                        ? null
                        : (v) => _toggle(h, v),
                  ),
                SwitchRow(
                  title: 'הצגת חגים קטנים וצומות',
                  description: context.explain('ט״ו בשבט, ל״ג בעומר, פורים קטן ועוד.'),
                  value: _minor,
                  onChanged: (v) => setState(() => _minor = v),
                ),
                Text(
                  'מקור רשימת החגים: Hebcal.com (CC BY).',
                  style: context.meta.copyWith(color: c.textTertiary),
                ),
              ],
            ),
      footer: SheetActions(
        primaryLabel: 'סיום',
        onPrimary: () => Navigator.of(context).pop(),
      ),
    );
  }

  Widget _desk(BuildContext context, AsyncValue<List<Holiday>> holidays) {
    final failed = holidays.hasError;
    final list = holidays.value ?? _shown;
    final credit = Text('מקור רשימת החגים: Hebcal.com (CC BY).', style: context.meta.copyWith(color: context.colors.textSecondary));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (failed)
          AppEmptyState(
            icon: AppIcons.alertCircle,
            title: 'לא הצלחנו לטעון את החגים',
            description: holidays.error is AppError ? (holidays.error! as AppError).message : 'נסו שוב בעוד רגע.',
            actionLabel: 'ניסיון חוזר',
            onAction: () => ref.invalidate(holidaysProvider(_minor)),
          )
        else
          SettingsGroup(
            margin: EdgeInsets.zero,
            children: [
              if (list == null)
                for (var i = 0; i < 5; i++)
                  SettingsLineSkeleton(titleWidth: 70 + i * 29 % 50, note: 170, end: const AppSkeleton(width: 46, height: 28, radius: 14))
              else
                for (final h in list)
                  SwitchRow(
                    title: h.hebrew,
                    description: '${closureDay(h.day)}${h.days > 1 ? ' · ${h.days} ימים' : ''}',
                    value: _closed[h.key] ?? h.closed,
                    onChanged: _busy.contains(h.key) ? null : (v) => _toggle(h, v),
                  ),
            ],
          ),
        // The switch that asked for a list that failed is also the way back from it.
        if (_minor || (!failed && list != null)) ...[
          Container(height: 1, color: context.colors.borderDefault),
          SwitchRow(
            title: 'הצגת חגים קטנים וצומות',
            description: context.explain('ט״ו בשבט, ל״ג בעומר, פורים קטן ועוד.'),
            value: _minor,
            onChanged: (v) => setState(() => _minor = v),
          ),
        ],
        if (!failed && list != null) Padding(padding: const EdgeInsets.only(top: Space.sm), child: credit),
      ],
    );
  }
}

Future<void> showHolidayClosureSheet(
  BuildContext context,
  HolidayClosure holiday,
) => showTeamSheet<void>(context, (_) => HolidayClosureSheet(holiday: holiday), dialogWidth: kSmallDialogWidth);

/// A holiday the studio is closed for every year: when it is next, and how to stop closing for it.
class HolidayClosureSheet extends ConsumerStatefulWidget {
  const HolidayClosureSheet({super.key, required this.holiday});

  final HolidayClosure holiday;

  @override
  ConsumerState<HolidayClosureSheet> createState() =>
      _HolidayClosureSheetState();
}

class _HolidayClosureSheetState extends ConsumerState<HolidayClosureSheet> {
  bool _busy = false;

  Future<void> _open() async {
    final h = widget.holiday;
    final sure = await showAppDialog(
      context,
      title: 'פתיחת הסטודיו ב${h.name}',
      body: 'הסטודיו ייפתח שוב לתורים ב${h.name} בכל השנים.',
      confirmLabel: 'הפסקת הסגירה',
      cancelLabel: 'ביטול',
      destructive: true,
    );
    if (sure != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(closuresProvider.notifier).openHoliday(h.key);
      if (!mounted) return;
      Navigator.of(context).pop();
      AppToast.show(context, 'הסטודיו ייפתח שוב ב${h.name}');
    } on AppError catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        AppToast.show(context, e.message, tone: FeedbackTone.danger);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.holiday;
    return TeamSheetFrame(
      title: h.name,
      subtitle: context.explain('הסטודיו סגור בחג הזה בכל שנה.'),
      onClose: () => Navigator.of(context).pop(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.lg,
        children: [
          KeyValueRow(label: 'הפעם הבאה', value: context.onDesk ? closureDay(h.next) : closureDateLabel(h.next)),
          if (h.days > 1) KeyValueRow(label: 'ימים ברצף', value: '${h.days}'),
          if (!context.onDesk)
            AppButton(
            label: 'הפסקת הסגירה בחג',
            style: AppButtonStyle.danger,
            size: AppButtonSize.small,
            icon: AppIcons.trash,
            expand: true,
            onPressed: _busy ? null : _open,
          ),
        ],
      ),
      footer: context.onDesk
          ? Row(
              children: [
                AppButton(label: 'הפסקת הסגירה בחג', icon: AppIcons.trash, style: AppButtonStyle.dangerSubtle, loading: _busy, onPressed: _open),
                const SizedBox(width: Space.sm),
                AppButton(label: 'סגירה', style: AppButtonStyle.tertiary, onPressed: () => Navigator.of(context).pop()),
              ],
            )
          : SheetActions(primaryLabel: 'סגירה', onPrimary: () => Navigator.of(context).pop()),
    );
  }
}
