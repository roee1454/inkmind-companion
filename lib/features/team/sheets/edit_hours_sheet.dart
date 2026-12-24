import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../onboarding/state/wizard_state.dart' show DayHours, dayNames, defaultHours;
import '../data/team_models.dart';
import '../state/team_state.dart';
import '../widgets/team_sheet.dart';

Future<bool?> showEditHoursSheet(BuildContext context, TeamMember member) =>
    showTeamSheet<bool>(context, (_) => EditHoursSheet(member: member));

/// The week as the editor shows it: one window per day, as the server keeps it.
List<DayHours> editableWeek(List<WorkWindow> windows) {
  final fallback = defaultHours();
  return [
    for (var d = 0; d < 7; d++)
      () {
        final w = windows.where((w) => w.dayOfWeek == d).firstOrNull;
        return w == null ? fallback[d].copyWith(active: false) : DayHours(active: true, from: w.start, to: w.end);
      }(),
  ];
}

int _minutes(TimeOfDay t) => t.hour * 60 + t.minute;

/// Why [week] cannot be saved, or null.
String? hoursProblem(List<DayHours> week) {
  final active = week.where((d) => d.active).toList();
  if (active.isEmpty) return 'חובה להגדיר לפחות יום עבודה אחד פעיל';
  if (active.any((d) => _minutes(d.from) >= _minutes(d.to))) return 'שעת הסיום חייבת להיות אחרי שעת ההתחלה';
  return null;
}

/// Working days and hours of one member, with the same rows as first-run setup. Saves the whole week.
class EditHoursSheet extends ConsumerStatefulWidget {
  const EditHoursSheet({super.key, required this.member});

  final TeamMember member;

  @override
  ConsumerState<EditHoursSheet> createState() => _EditHoursSheetState();
}

class _EditHoursSheetState extends ConsumerState<EditHoursSheet> {
  late final List<DayHours> _initial = editableWeek(widget.member.workHours);
  late List<DayHours> _week = _initial;
  String? _problem;
  bool _saving = false;

  void _set(int d, {bool? active, TimeOfDay? from, TimeOfDay? to}) => setState(() {
    _week = [..._week]..[d] = _week[d].copyWith(active: active, from: from, to: to);
    _problem = null;
  });

  bool _changed(int d) {
    final a = _week[d], b = _initial[d];
    return a.active != b.active || (a.active && (_minutes(a.from) != _minutes(b.from) || _minutes(a.to) != _minutes(b.to)));
  }

  bool get _dirty => [for (var d = 0; d < 7; d++) d].any(_changed);

  Future<void> _save() async {
    if (!_dirty) return Navigator.of(context).pop(false);
    final problem = hoursProblem(_week);
    if (problem != null) return setState(() => _problem = problem);
    setState(() {
      _saving = true;
      _problem = null;
    });
    try {
      await ref.read(teamListProvider.notifier).save(
        widget.member.id,
        workHours: [
          for (var d = 0; d < 7; d++)
            if (_week[d].active)
              // A day that was not touched keeps every shift it has; the editor shows only the first.
              if (_changed(d)) WorkWindow(dayOfWeek: d, start: _week[d].from, end: _week[d].to) else ...widget.member.workHours.where((w) => w.dayOfWeek == d),
        ],
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
      AppToast.show(context, 'שעות העבודה נשמרו');
    } on AppError catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _problem = e.message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final desk = context.onDesk;
    return TeamSheetFrame(
      title: 'שעות עבודה',
      subtitle: widget.member.name,
      onClose: _saving ? null : () => Navigator.of(context).pop(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_problem != null) ...[AppBanner(message: _problem!, tone: FeedbackTone.danger), const SizedBox(height: Space.md)],
          for (var d = 0; d < 7; d++) ...[
            if (desk && d > 0) Container(height: 1, color: context.colors.borderHair),
            DayHoursRow(
              day: dayNames[d],
              active: _week[d].active,
              onToggle: _saving ? (_) {} : (v) => _set(d, active: v),
              from: _week[d].from,
              to: _week[d].to,
              onRangeChanged: (f, t) => _set(d, from: f, to: t),
              enabled: !desk || !_saving,
            ),
          ],
        ],
      ),
      footer: SheetActions(
        primaryLabel: desk && _saving ? 'שומרים…' : 'שמירה',
        loading: desk && _saving,
        onPrimary: _saving ? null : _save,
        secondaryLabel: 'ביטול',
        onSecondary: _saving ? null : () => Navigator.of(context).pop(),
      ),
    );
  }
}
