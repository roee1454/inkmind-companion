import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/calendar_models.dart';
import '../logic/calendar_format.dart';
import '../logic/calendar_slots.dart';
import '../state/calendar_state.dart';
import 'calendar_sheet_frame.dart';
import 'calendar_sheets.dart' show ConflictNotice;

/// What the job itself is: how long it takes, what it costs and what the customer asked for. The artist's answer when a
/// customer changes the size, the place or the sketch of a tattoo that is already booked. The day and the hour stay.
class EditAppointmentSheet extends ConsumerStatefulWidget {
  const EditAppointmentSheet({super.key, required this.appointment});
  final Appointment appointment;

  @override
  ConsumerState<EditAppointmentSheet> createState() => _EditState();
}

class _EditState extends ConsumerState<EditAppointmentSheet> {
  static const _lengths = [30, 60, 90, 120, 180, 240, 300, 360, 480];

  Appointment get a => widget.appointment;
  late int _length = a.minutes;
  late final _from = TextEditingController(text: a.priceMin == null ? '' : formatAmount(a.priceMin!));
  late final _to = TextEditingController(text: a.priceMax == null ? '' : formatAmount(a.priceMax!));
  late final _style = TextEditingController(text: a.style ?? '');
  bool _allow = false, _busy = false;
  String? _problem;

  @override
  void dispose() {
    _from.dispose();
    _to.dispose();
    _style.dispose();
    super.dispose();
  }

  int? get _min => AppTextField.parseAmount(_from.text);
  int? get _max => AppTextField.parseAmount(_to.text);
  bool get _pricesWrong => (_min == null && _max != null) || (_min != null && _max != null && _max! < _min!);

  /// Only what changed; a price that was emptied goes out as null.
  Map<String, Object?> get _changes => {
    if (_length != a.minutes) 'durationMinutes': _length,
    if (_min != a.priceMin) 'priceMin': _min,
    if ((_max ?? _min) != a.priceMax) 'priceMax': _max ?? _min,
    if (_style.text.trim() != (a.style ?? '').trim()) 'tattooDescription': _style.text.trim(),
  };

  Future<void> _save({required bool allowException}) async {
    final changes = _changes;
    if (changes.isEmpty) return Navigator.pop(context);
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      await ref.read(calendarDataProvider.notifier).edit(a, {...changes, if (allowException) 'allowException': true});
      if (!mounted) return;
      AppToast.show(context, 'פרטי התור עודכנו');
      Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _problem = e is AppError ? e.message : AppError.unexpected.message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(calendarDataProvider).value;
    final staffId = a.staffId;
    // Only a longer appointment can run into something it did not before.
    final longer = _length > a.minutes;
    final conflict = !longer || data == null || staffId == null ? null : conflictReason(data, a.day, staffId, a.startMinutes, _length, ignoreId: a.id);
    final end = a.start.add(Duration(minutes: _length));
    return CalSheetFrame(
      title: 'עריכת פרטי התור',
      subtitle: '${a.forWhom} · ${shortDate(a.day)}, ${a.startText}',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CalFieldLabel('משך'),
          AppChoice<int>(
            options: [for (final m in {..._lengths, a.minutes}.toList()..sort()) (duration(m), m)],
            value: _length,
            onChanged: _busy ? null : (m) => setState(() => _length = m ?? _length),
          ),
          const SizedBox(height: Space.sm),
          Text('התור מסתיים ב-${hhmm(end)}.', style: context.under.copyWith(color: context.colors.textSecondary)),
          ConflictNotice(reason: conflict, allow: _allow, onAllow: (v) => setState(() => _allow = v)),
          const SizedBox(height: Space.lg),
          if (a.kind.billable) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Space.md,
              children: [
                Expanded(child: AppTextField.currency(label: 'מחיר מ-', controller: _from, enabled: !_busy, onAmountChanged: (_) => setState(() {}))),
                Expanded(
                  child: AppTextField.currency(
                    label: 'עד',
                    controller: _to,
                    enabled: !_busy,
                    errorText: _pricesWrong ? 'צריך להיות לפחות כמו המינימום' : null,
                    onAmountChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Space.lg),
          ],
          AppTextArea(label: 'מה הלקוח ביקש', hint: 'הרעיון, הגודל והמיקום', controller: _style, maxLength: 2000, maxLines: 8, enabled: !_busy),
          const SizedBox(height: Space.sm),
          Text('הלקוח לא מקבל הודעה על השינוי.', style: context.under.copyWith(color: context.colors.textSecondary)),
          if (_problem != null) ...[const SizedBox(height: Space.md), AppBanner(message: _problem!, tone: FeedbackTone.danger)],
        ],
      ),
      footer: SheetActions(
        primaryLabel: _busy ? 'שומרים…' : 'שמירה',
        onPrimary: _busy || _pricesWrong || (conflict != null && !_allow) ? null : () => _save(allowException: conflict != null),
        secondaryLabel: 'ביטול',
        onSecondary: _busy ? null : () => Navigator.pop(context),
      ),
    );
  }
}
