import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../projects/data/project_models.dart' show ProjectDetail;
import '../../projects/state/projects_state.dart' show projectActionsProvider, projectDetailProvider;
import '../data/calendar_models.dart';
import '../logic/artist_move.dart';
import '../logic/calendar_format.dart';
import '../logic/calendar_slots.dart';
import '../state/calendar_state.dart';
import '../widgets/calendar_widgets.dart';
import 'calendar_sheet_frame.dart';
import 'calendar_sheets.dart' show ConflictNotice, SlotPicker, TellCustomerRow;

/// Hands an appointment to another artist (`POST /appointments/:id/artist`): who takes it, whether the time changes too,
/// whether the project goes along and whether the customer is told. Nothing moves before the button.
class MoveToArtistSheet extends ConsumerStatefulWidget {
  const MoveToArtistSheet({super.key, required this.id, this.staffId, this.day, this.minutes});
  final String id;

  /// Dropped in this artist's column on the computer's grid: the sheet opens with them chosen.
  final String? staffId;

  /// Where it was dropped, when that is not the appointment's own time.
  final DateTime? day;
  final int? minutes;

  @override
  ConsumerState<MoveToArtistSheet> createState() => _MoveToArtistState();
}

class _MoveToArtistState extends ConsumerState<MoveToArtistSheet> {
  late String? _staffId = widget.staffId;
  DateTime? _day;
  int? _minutes;
  bool _newTime = false;
  bool _allow = false, _notify = true, _busy = false;

  /// Null until the project is read: the switch then starts from what fits it.
  bool? _moveProject;

  /// The server's own "not free" (it also sees the artist's personal Google events, which the app does not).
  String? _refused;
  String? _problem;
  bool _seeded = false;

  void _pickArtist(String? id) => setState(() {
    _staffId = id;
    _allow = false;
    _refused = null;
    _problem = null;
  });

  @override
  Widget build(BuildContext context) {
    final found = ref.watch(anyAppointmentProvider(widget.id));
    final a = found.value;
    if (a == null) return CalSheetFrame(title: 'העברה למקעקע אחר', body: found.isLoading ? const AppLoading.part(height: 200) : const Text('התור לא נמצא.'));
    final data = ref.watch(calendarDataProvider).value;
    final others = [for (final s in data?.staff ?? const <CalStaff>[]) if (s.id != a.staffId) s];
    if (!_seeded && data != null) {
      _seeded = true;
      if (_staffId == null && others.length == 1) _staffId = others.first.id;
      final dropped = widget.day != null && widget.minutes != null;
      if (dropped && (!sameDay(widget.day!, a.day) || widget.minutes != a.startMinutes)) {
        _newTime = true;
        _day = dateOnly(widget.day!);
        _minutes = widget.minutes;
      }
    }
    final artist = data?.staffById(_staffId);
    final now = ref.read(calendarClockProvider)();
    final day = _newTime ? (_day ?? a.day) : a.day;
    final minutes = _newTime ? _minutes : a.startMinutes;
    // The server asks about the new artist's calendar only for a time still ahead that is not already an exception.
    final asked = _newTime || (!a.isException && a.start.isAfter(now));
    final conflict = data == null || artist == null || minutes == null || !asked ? null : conflictReason(data, day, artist.id, minutes, a.minutes, ignoreId: a.id);
    final blocked = (conflict != null || _refused != null) && !_allow;

    final project = a.projectId == null ? null : ref.watch(projectDetailProvider(a.projectId!)).value;
    final offerProject = project != null && artist != null && project.canManage && !project.closed && project.primaryStaffId != artist.id;
    final moveProject = offerProject && (_moveProject ?? _aloneInProject(project, a.id));

    final desk = context.onDesk;

    Future<void> submit() async {
      setState(() {
        _busy = true;
        _problem = null;
      });
      try {
        final r = await ref.read(calendarDataProvider.notifier).moveToArtist(
          a,
          staffId: artist!.id,
          start: _newTime ? DateTime(day.year, day.month, day.day, minutes! ~/ 60, minutes % 60) : null,
          allowException: (conflict != null || _refused != null) && _allow,
          moveProject: moveProject,
          notifyCustomer: _notify && a.chatId != null,
        );
        if (r.projectMoved) ref.read(projectActionsProvider).artistChanged();
        if (!context.mounted) return;
        final done = r.projectMoved ? 'התור והפרויקט הועברו ל${artist.firstName}' : 'התור הועבר ל${artist.firstName}';
        AppToast.show(context, movedMessage(done, r.told), tone: r.told.missed ? FeedbackTone.warning : FeedbackTone.success);
        Navigator.pop(context);
      } on AppError catch (e) {
        if (!mounted) return;
        setState(() {
          if (e.code == 'artist_not_available') {
            _refused = e.message;
            _allow = false;
          } else {
            _problem = e.message;
          }
        });
      } finally {
        if (mounted) setState(() => _busy = false);
      }
    }

    return CalSheetFrame(
      title: 'העברה למקעקע אחר',
      subtitle: desk ? [a.forWhom, '${shortDate(a.day)}, ${a.startText}', if (a.staffName == null) a.artist else 'כרגע אצל ${a.artist}'].join(' · ') : null,
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (!desk) ...[
          CalKeyValueCard(rows: [
            KeyValueRow(label: 'לקוח', value: a.forWhom),
            KeyValueRow(label: 'מועד', value: '${shortDate(a.day)}, ${a.startText}'),
            KeyValueRow(label: 'כרגע אצל', value: a.artist),
          ]),
          const SizedBox(height: Space.lg),
        ],
        AppSelectField(
          label: 'עובר אל',
          hint: 'בחירת מקעקע/ת',
          value: artist?.name,
          leadingIcon: AppIcons.team,
          onTap: others.isEmpty
              ? null
              : () async {
                  final id = await showAppOptionsSheet<String>(context, title: 'עובר אל', options: [for (final s in others) AppOption(s.id, s.name)], selected: _staffId);
                  if (id != null && mounted) _pickArtist(id);
                },
        ),
        if (artist != null) ...[
          const SizedBox(height: Space.lg),
          CalSwitchRow(
            title: 'לשנות גם את המועד',
            subtitle: _newTime ? null : 'התור נשאר ביום ${shortDate(a.day)}, ${a.startText}',
            value: _newTime,
            onChanged: (v) => setState(() {
              _newTime = v;
              _allow = false;
              _refused = null;
            }),
          ),
          if (_newTime) ...[
            const SizedBox(height: Space.lg),
            AppDateField(
              label: 'תאריך',
              value: day,
              text: longDate,
              onChanged: (d) => setState(() {
                _day = d;
                _refused = null;
              }),
            ),
            const SizedBox(height: Space.lg),
            CalFieldLabel('שעות פנויות אצל ${artist.firstName}'),
            SlotPicker(
              day: day,
              staffId: artist.id,
              minutes: a.minutes,
              ignoreId: a.id,
              selected: _minutes,
              onChanged: (m) => setState(() {
                _minutes = m;
                _refused = null;
              }),
            ),
          ],
          if (conflict != null)
            ConflictNotice(reason: conflict, allow: _allow, onAllow: (v) => setState(() => _allow = v))
          else if (_refused != null) ...[
            const SizedBox(height: Space.lg),
            AppBanner(message: _refused!, tone: FeedbackTone.warning),
            const SizedBox(height: Space.md),
            CalSwitchRow(title: 'לאשר חריגה', subtitle: 'התור יסומן כחריגה ביומן', value: _allow, onChanged: (v) => setState(() => _allow = v)),
          ],
          if (offerProject) ...[
            const SizedBox(height: Space.lg),
            CalSwitchRow(
              title: 'להעביר גם את הפרויקט',
              detail: context.onPhone ? project.title : null,
              subtitle: '${project.title} · התורים הבאים ייקבעו אצל ${artist.firstName}',
              value: moveProject,
              onChanged: (v) => setState(() => _moveProject = v),
            ),
          ],
          // A first artist for an appointment that had none is no news to the customer; a new time always is.
          if (a.staffId != null || _newTime) ...[
            const SizedBox(height: Space.lg),
            TellCustomerRow(
              chatId: a.chatId,
              subtitle: a.staffId == null ? 'הודעה בוואטסאפ עם המועד החדש' : 'הודעה בוואטסאפ על המעבר ל${artist.firstName}, עם שאלה אם זה בסדר',
              value: _notify,
              onChanged: (v) => setState(() => _notify = v),
            ),
          ],
        ],
        if (_problem != null) ...[const SizedBox(height: Space.md), AppBanner(message: _problem!, tone: FeedbackTone.danger)],
      ]),
      footer: SheetActions(
        primaryLabel: artist == null
            ? 'העברה'
            : (conflict != null || _refused != null)
            ? 'העברה ל${artist.firstName} כחריגה'
            : 'העברה ל${artist.firstName}',
        onPrimary: _busy || artist == null || minutes == null || blocked ? null : submit,
        secondaryLabel: 'ביטול',
        onSecondary: () => Navigator.pop(context),
      ),
    );
  }
}

/// The project has no other appointment that happened or is planned: whoever takes this one takes the customer's piece.
bool _aloneInProject(ProjectDetail project, String appointmentId) => project.timeline.every((x) => x.id == appointmentId || x.status == 'cancelled' || x.status == 'no_show');
