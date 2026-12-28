import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/row_actions.dart' show providersOf;
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../calendar/modals/calendar_sheet_frame.dart' show showCalSheet;
import '../../calendar/modals/calendar_sheets.dart' show CloseSessionSheet;
import '../../chats/modals/sheet_frame.dart';
import '../../customers/logic/customer_format.dart' show lostReasonLabel, stageLabel;
import '../data/project_models.dart';
import '../logic/project_format.dart';
import '../state/projects_state.dart';
import '../widgets/project_widgets.dart';
import 'project_artist_sheet.dart';
import 'project_estimate_sheet.dart';

// Sheets and dialogs of the project panel. Each one is one server action: PATCH /projects/:id (edit), POST /lost,
// /complete and /reopen, PUT /projects/:id/appointments/:id (attach) and POST /projects/from-appointment/:id (split).
// POST /projects/:id/artist (another artist) is `project_artist_sheet.dart`, POST /projects/:id/estimate `project_estimate_sheet.dart`.

/// Closes a started session: the calendar's close sheet, opened from the projects screen. It refreshes the board on success.
Future<void> showCloseSession(BuildContext context, String appointmentId) => showCalSheet<void>(context, CloseSessionSheet(id: appointmentId));

/// What the ⋮ menu of a project can do.
enum ProjectAction { estimate, edit, attach, moveArtist, complete, lost, reopen }

/// ⋮ menu: which rows show depends on the stage and on what the customer has elsewhere. A sheet on a phone
/// ([showProjectActionsSheet]), a menu under the button on a computer. [estimate]: one can be sent from here ([canSendEstimate]).
List<AppMenuEntry> projectMenu(ProjectDetail detail, ValueChanged<ProjectAction> onAction, {bool estimate = false}) => [
  if (estimate) AppMenuEntry(label: detail.stage == 'quoted' ? 'שליחת הערכה חדשה' : sendEstimateLabel, icon: AppIcons.send, onSelected: () => onAction(ProjectAction.estimate)),
  if (!detail.closed) AppMenuEntry(label: 'עריכת פרטים', icon: AppIcons.edit, onSelected: () => onAction(ProjectAction.edit)),
  if (!detail.closed && detail.attachable.isNotEmpty) AppMenuEntry(label: 'שיוך תור קיים לפרויקט', icon: AppIcons.link, onSelected: () => onAction(ProjectAction.attach)),
  if (!detail.closed) AppMenuEntry(label: 'העברה למקעקע אחר', icon: AppIcons.team, onSelected: () => onAction(ProjectAction.moveArtist)),
  if (!detail.closed) AppMenuEntry(label: 'סימון כהושלם', icon: AppIcons.check, onSelected: () => onAction(ProjectAction.complete)),
  if (!detail.closed) AppMenuEntry(label: 'סימון כאבוד', icon: AppIcons.close, danger: true, onSelected: () => onAction(ProjectAction.lost)),
  if (detail.closed) AppMenuEntry(label: 'פתיחה מחדש', icon: AppIcons.refresh, onSelected: () => onAction(ProjectAction.reopen)),
];

Future<void> showProjectActionsSheet(BuildContext context, ProjectDetail detail, ValueChanged<ProjectAction> onAction, {bool estimate = false}) =>
    showAppActionSheet(context, entries: projectMenu(detail, onAction, estimate: estimate));

/// Runs [action] for [detail]: opens its sheet or confirmation, calls the server and tells the user how it went.
Future<void> runProjectAction(BuildContext context, ProjectDetail detail, ProjectAction action) async {
  final actions = providersOf(context).read(projectActionsProvider);
  switch (action) {
    case ProjectAction.estimate:
      await showProjectEstimate(context, detail);
    case ProjectAction.edit:
      final saved = await showSheet<bool>(context, (_) => EditProjectSheet(detail: detail));
      if (saved == true && context.mounted) AppToast.show(context, 'הפרויקט עודכן');
    case ProjectAction.attach:
      final done = await showSheet<bool>(context, (_) => AttachAppointmentSheet(detail: detail));
      if (done == true && context.mounted) AppToast.show(context, 'התור שויך לפרויקט');
    case ProjectAction.moveArtist:
      // The sheet says how it went itself: the words depend on what moved and on whether the customer heard.
      await showSheet<bool>(context, (_) => ProjectArtistSheet(detail: detail));
    case ProjectAction.lost:
      final done = await showSheet<bool>(context, (_) => MarkLostSheet(detail: detail));
      if (done == true && context.mounted) AppToast.show(context, 'הפרויקט סומן כאבוד');
    case ProjectAction.complete:
      final yes = await showAppDialog(
        context,
        title: 'סימון כהושלם',
        subtitle: detail.title,
        body: 'בדרך כלל הפרויקט מושלם לבד כשסוגרים את הסשן האחרון. סימון ידני מתאים לחריגים. אפשר לפתוח אותו מחדש בכל שלב.',
        confirmLabel: 'סימון כהושלם',
        cancelLabel: 'ביטול',
      );
      if (yes == true && context.mounted) await _guarded(context, () => actions.complete(detail.id), 'הפרויקט סומן כהושלם');
    case ProjectAction.reopen:
      final lost = detail.stage == 'lost';
      final yes = await showAppDialog(
        context,
        title: 'פתיחה מחדש',
        subtitle: detail.title,
        body: lost ? 'הסימון "אבוד" יוסר, והשלב יחושב מחדש לפי התורים של הפרויקט.' : 'הסימון "הושלם" יוסר, והשלב יחושב מחדש לפי התורים של הפרויקט.',
        confirmLabel: 'פתיחה מחדש',
        cancelLabel: 'ביטול',
      );
      if (yes == true && context.mounted) await _guarded(context, () => actions.reopen(detail.id), 'הפרויקט נפתח מחדש');
  }
}

/// Runs a server call from a confirmation; a failure shows the server's Hebrew message.
Future<void> _guarded(BuildContext context, Future<void> Function() run, String done) async {
  try {
    await run();
    if (context.mounted) AppToast.show(context, done);
  } on AppError catch (e) {
    if (context.mounted) AppToast.show(context, e.message, tone: FeedbackTone.danger);
  }
}

int? _int(String s) => int.tryParse(s.replaceAll(RegExp(r'\D'), ''));

/// PATCH /projects/:id: name, price range and session estimate. The stage stays.
class EditProjectSheet extends ConsumerStatefulWidget {
  const EditProjectSheet({super.key, required this.detail});
  final ProjectDetail detail;

  @override
  ConsumerState<EditProjectSheet> createState() => _EditProjectSheetState();
}

class _EditProjectSheetState extends ConsumerState<EditProjectSheet> {
  late final _title = TextEditingController(text: widget.detail.title);
  late final _min = TextEditingController(text: widget.detail.quoteMin?.toString() ?? '');
  late final _max = TextEditingController(text: widget.detail.quoteMax?.toString() ?? '');
  late final _sessions = TextEditingController(text: widget.detail.estimatedSessions?.toString() ?? '');
  String? _titleError;
  String? _rangeError;
  String? _sessionsError;
  String? _banner;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _min.dispose();
    _max.dispose();
    _sessions.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _title.text.trim();
    final min = _int(_min.text);
    final max = _int(_max.text);
    final sessions = _int(_sessions.text);
    final titleError = title.isEmpty ? 'יש לתת לפרויקט שם.' : null;
    final rangeError = min != null && max != null && min > max ? 'המחיר המינימלי גבוה מהמקסימלי.' : null;
    final sessionsError = _sessions.text.trim().isNotEmpty && (sessions == null || sessions < 1 || sessions > 50) ? 'מספר בין 1 ל־50.' : null;
    if (titleError != null || rangeError != null || sessionsError != null) {
      setState(() {
        _titleError = titleError;
        _rangeError = rangeError;
        _sessionsError = sessionsError;
      });
      return;
    }
    setState(() {
      _saving = true;
      _banner = null;
      _titleError = _rangeError = _sessionsError = null;
    });
    try {
      // The generated client leaves out empty fields, so a blank amount keeps what the server has.
      await ref.read(projectActionsProvider).edit(widget.detail.id, ProjectEdit(title: title, quoteMin: min, quoteMax: max, estimatedSessions: sessions));
      if (mounted) Navigator.of(context).pop(true);
    } on AppError catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        if (e.code == 'quote_range_invalid') {
          _rangeError = e.message;
        } else {
          _banner = e.message;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // On a computer each price has its name over it; a phone's one label stands over both.
    final desk = context.onDesk;
    return SheetFrame(
      title: 'עריכת פרויקט',
      footer: SheetActions(
        primaryLabel: _saving ? (desk ? 'שומרים…' : 'שומר…') : 'שמירה',
        onPrimary: _saving ? null : _save,
        secondaryLabel: 'ביטול',
        onSecondary: _saving ? null : () => Navigator.of(context).pop(),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_banner != null) ...[AppBanner(message: _banner!, tone: FeedbackTone.danger), const SizedBox(height: Space.lg)],
          AppTextField(label: 'שם הפרויקט', hint: 'למשל: שרוול יפני · זרוע ימין', controller: _title, errorText: _titleError, enabled: !_saving, textInputAction: TextInputAction.next),
          const SizedBox(height: Space.lg),
          if (!desk) const SheetLabel('טווח מחירים (₪)'),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: AppTextField(label: desk ? 'מחיר מינימלי (₪)' : null, hint: desk ? null : 'מינימום', controller: _min, keyboardType: TextInputType.number, ltr: true, enabled: !_saving)),
              SizedBox(width: desk ? Space.md : Space.sm),
              Expanded(child: AppTextField(label: desk ? 'מחיר מקסימלי (₪)' : null, hint: desk ? null : 'מקסימום', controller: _max, keyboardType: TextInputType.number, ltr: true, errorText: _rangeError, enabled: !_saving)),
            ],
          ),
          if (context.explain('עריכת המחיר לא שולחת הצעה ללקוח ולא משנה את שלב הפרויקט.') case final note?) ...[
            const SizedBox(height: Space.sm),
            Text(note, style: context.meta.copyWith(color: c.textSecondary)),
          ],
          const SizedBox(height: Space.lg),
          AppTextField(
            label: 'מספר סשנים משוער',
            hint: 'לא ידוע עדיין',
            helper: 'בין 1 ל־50. אפשר להשאיר ריק.',
            controller: _sessions,
            keyboardType: TextInputType.number,
            ltr: true,
            errorText: _sessionsError,
            enabled: !_saving,
          ),
        ],
      ),
    );
  }
}

/// POST /projects/:id/lost: a reason (required) and a note. A future active appointment blocks it, as on the server.
class MarkLostSheet extends ConsumerStatefulWidget {
  const MarkLostSheet({super.key, required this.detail});
  final ProjectDetail detail;

  @override
  ConsumerState<MarkLostSheet> createState() => _MarkLostSheetState();
}

class _MarkLostSheetState extends ConsumerState<MarkLostSheet> {
  String _reason = 'price';
  final _note = TextEditingController();
  String? _banner;
  bool _saving = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _banner = null;
    });
    final note = _note.text.trim();
    try {
      await ref.read(projectActionsProvider).markLost(widget.detail.id, reason: _reason, note: note.isEmpty ? null : note);
      if (mounted) Navigator.of(context).pop(true);
    } on AppError catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _banner = e.message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => SheetFrame(
    title: 'סימון הפרויקט כאבוד',
    subtitle: context.onDesk ? widget.detail.title : null,
    footer: SheetActions(
      primaryLabel: _saving ? (context.onDesk ? 'שומרים…' : 'שומר…') : 'סימון כאבוד',
      onPrimary: _saving ? null : _save,
      secondaryLabel: 'ביטול',
      onSecondary: _saving ? null : () => Navigator.of(context).pop(),
      destructive: true,
    ),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_banner != null) ...[AppBanner(message: _banner!, tone: FeedbackTone.danger), const SizedBox(height: Space.lg)],
        const SheetLabel('מה הסיבה?'),
        for (final r in lostReasons) OptionTile(title: lostReasonLabel(r), selected: r == _reason, onTap: _saving ? null : () => setState(() => _reason = r)),
        const SizedBox(height: Space.sm),
        AppTextArea(label: 'הערה (לא חובה)', hint: 'מה כדאי לזכור על הפרויקט?', controller: _note, maxLength: 1000, minLines: 2, maxLines: 4, enabled: !_saving),
      ],
    ),
  );
}

/// PUT /projects/:id/appointments/:appointmentId: the customer's appointments that sit in another project.
class AttachAppointmentSheet extends ConsumerStatefulWidget {
  const AttachAppointmentSheet({super.key, required this.detail});
  final ProjectDetail detail;

  @override
  ConsumerState<AttachAppointmentSheet> createState() => _AttachAppointmentSheetState();
}

class _AttachAppointmentSheetState extends ConsumerState<AttachAppointmentSheet> {
  int _selected = 0;
  String? _banner;
  bool _saving = false;

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _banner = null;
    });
    try {
      await ref.read(projectActionsProvider).attach(widget.detail.id, widget.detail.attachable[_selected].id);
      if (mounted) Navigator.of(context).pop(true);
    } on AppError catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _banner = e.message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final items = widget.detail.attachable;
    return SheetFrame(
      title: 'שיוך תור לפרויקט',
      subtitle: context.onDesk ? widget.detail.title : null,
      footer: items.isEmpty
          ? SheetActions(primaryLabel: 'סגירה', onPrimary: () => Navigator.of(context).pop())
          : SheetActions(
              primaryLabel: _saving ? (context.onDesk ? 'משייכים…' : 'משייך…') : 'שיוך לפרויקט',
              onPrimary: _saving ? null : _save,
              secondaryLabel: 'ביטול',
              onSecondary: _saving ? null : () => Navigator.of(context).pop(),
            ),
      body: items.isEmpty
          ? const AppEmptyState(icon: AppIcons.calendar, title: 'אין תורים לשיוך', description: 'כל התורים של הלקוח כבר שייכים לפרויקט הזה.')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_banner != null) ...[AppBanner(message: _banner!, tone: FeedbackTone.danger), const SizedBox(height: Space.lg)],
                if (context.onDesk)
                  const SheetLabel('התורים של הלקוח שמשויכים היום לפרויקט אחר')
                else ...[
                  Text('התורים של הלקוח שמשויכים היום לפרויקט אחר:', style: context.under.copyWith(color: c.textSecondary)),
                  const SizedBox(height: Space.md),
                ],
                for (var i = 0; i < items.length; i++)
                  OptionTile(
                    title: '${kindLabel(items[i].kind)} · ${whenText(items[i].start)}',
                    subtitle: 'כרגע בפרויקט: ${items[i].projectTitle}',
                    leading: AppIcons.calendar,
                    selected: i == _selected,
                    onTap: _saving ? null : () => setState(() => _selected = i),
                  ),
              ],
            ),
    );
  }
}

/// Moves one appointment to another project of the same customer, or splits it into a project of its own.
class MoveAppointmentSheet extends ConsumerStatefulWidget {
  const MoveAppointmentSheet({super.key, required this.detail, required this.appointment});
  final ProjectDetail detail;
  final ProjectAppt appointment;

  @override
  ConsumerState<MoveAppointmentSheet> createState() => _MoveAppointmentSheetState();
}

class _MoveAppointmentSheetState extends ConsumerState<MoveAppointmentSheet> {
  /// Index into the customer's other projects; -1 is "a new project".
  late int _selected = widget.detail.otherProjects.isEmpty ? -1 : 0;
  String? _banner;
  bool _saving = false;

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _banner = null;
    });
    final actions = ref.read(projectActionsProvider);
    try {
      if (_selected < 0) {
        await actions.split(widget.appointment.id);
      } else {
        await actions.attach(widget.detail.otherProjects[_selected].id, widget.appointment.id);
      }
      if (mounted) Navigator.of(context).pop(true);
    } on AppError catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _banner = e.message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final others = widget.detail.otherProjects;
    final desk = context.onDesk;
    final what = '${apptLabel(widget.appointment)} · ${whenText(widget.appointment.start)}';
    final rule = Text('אפשר להעביר רק לפרויקט של אותו לקוח.', style: context.under.copyWith(color: c.textSecondary));
    return SheetFrame(
      title: 'העברת תור',
      subtitle: desk ? what : null,
      footer: SheetActions(
        primaryLabel: _saving ? (desk ? 'מעבירים…' : 'מעביר…') : (_selected < 0 ? 'הפרדה לפרויקט חדש' : 'העברה'),
        onPrimary: _saving ? null : _save,
        secondaryLabel: 'ביטול',
        onSecondary: _saving ? null : () => Navigator.of(context).pop(),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_banner != null) ...[AppBanner(message: _banner!, tone: FeedbackTone.danger), const SizedBox(height: Space.lg)],
          if (!desk) ...[
            Text(what, style: AppText.labelMedium.copyWith(color: c.textPrimary)),
            const SizedBox(height: Space.xs),
            rule,
            const SizedBox(height: Space.lg),
          ],
          if (others.isNotEmpty) const SheetLabel('הפרויקטים של הלקוח'),
          for (var i = 0; i < others.length; i++)
            OptionTile(
              title: others[i].title,
              subtitle: stageLabel(others[i].stage),
              leading: AppIcons.folder,
              selected: i == _selected,
              onTap: _saving ? null : () => setState(() => _selected = i),
            ),
          OptionTile(
            title: 'פרויקט חדש לתור הזה',
            subtitle: context.explain('הפרדה: התור יעבור לפרויקט משלו'),
            leading: AppIcons.plus,
            selected: _selected < 0,
            onTap: _saving ? null : () => setState(() => _selected = -1),
          ),
          if (desk) ...[const SizedBox(height: Space.md), rule],
        ],
      ),
    );
  }
}
