import 'package:material_ui/material_ui.dart';

import '../../../core/routing/app_links.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/calendar_models.dart';
import '../logic/calendar_format.dart';

/// One line of an [AppointmentTable]. The pages that list appointments get them from different answers of the server (a
/// project's history, the calendar's list), so the table takes only what it draws.
class AppointmentLine {
  const AppointmentLine({
    required this.id,
    required this.what,
    required this.start,
    required this.status,
    required this.waiting,
    this.staffId,
    this.staffName,
    this.customerId,
    this.customerName,
    this.projectId,
    this.projectTitle,
    this.price,
  });

  factory AppointmentLine.of(Appointment a, {required DateTime now, String? projectTitle}) => AppointmentLine(
    id: a.id,
    what: a.what,
    start: a.start,
    status: a.status,
    waiting: a.awaitingClose(now),
    staffId: a.staffId,
    staffName: a.staffName,
    customerId: a.customerId,
    customerName: a.forWhom,
    projectId: a.projectId,
    projectTitle: projectTitle,
  );

  final String id;

  /// `סשן 2 מתוך 3`, `ייעוץ`.
  final String what;
  final DateTime start;
  final ApptStatus status;

  /// It started and waits for its final price.
  final bool waiting;
  final String? staffId;
  final String? staffName;
  final String? customerId;
  final String? customerName;
  final String? projectId;
  final String? projectTitle;

  /// What it cost, in words: a sum, "not set yet", "no charge".
  final String? price;
}

enum AppointmentColumn {
  what('תור', 5),

  /// What it is, with the project it belongs to under it: for a page with no room for a column of projects.
  session('תור', 7),
  when('מועד', 7),
  customer('לקוח', 5),
  project('פרויקט', 7),
  artist('מקעקע', 5),
  status('סטטוס', 5),
  price('מחיר', 5);

  const AppointmentColumn(this.label, this.flex);
  final String label;
  final int flex;
}

/// The appointments of a project, a customer or an artist on a computer. A row opens the appointment; the customer, the
/// project and the artist in it are links of their own. A session that waits to be closed is tinted and, for whoever may
/// close it, carries the button. Where there is no room for the columns every appointment takes two lines: what and when,
/// and at the end its state and price.
class AppointmentTable extends StatefulWidget {
  const AppointmentTable({super.key, required this.lines, required this.columns, this.limit, this.onClose, this.menuOf, this.now});

  final List<AppointmentLine> lines;
  final List<AppointmentColumn> columns;

  /// How many show before "more"; null shows them all.
  final int? limit;

  /// Null when the viewer may not close sessions here.
  final ValueChanged<String>? onClose;

  /// More entries for a row's ⋮ menu.
  final List<AppMenuEntry> Function(AppointmentLine line)? menuOf;
  final DateTime? now;

  @override
  State<AppointmentTable> createState() => _AppointmentTableState();
}

class _AppointmentTableState extends State<AppointmentTable> {
  bool _all = false;

  static const double _columnsFrom = 540;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) => _table(context, short: box.maxWidth < _columnsFrom));

  Widget _table(BuildContext context, {required bool short}) {
    final c = context.colors;
    final limit = widget.limit;
    // "One more" under the table would take the line that appointment needs.
    final cut = !_all && limit != null && widget.lines.length > limit + 1;
    final shown = cut ? widget.lines.take(limit).toList() : widget.lines;
    final hidden = widget.lines.length - shown.length;
    return AppTable(
      arrows: true,
      showHeader: !short,
      columns: short ? const [AppTableColumn('תור', flex: 3), AppTableColumn('סטטוס', flex: 2)] : [for (final col in widget.columns) AppTableColumn(col.label, flex: col.flex)],
      rows: [
        for (final l in shown)
          AppTableRow(
            warning: l.waiting,
            semanticLabel: '${l.what}, ${_when(l.start)}',
            onTap: () => AppLinks.appointment(context, l.id),
            menu: [
              AppMenuEntry(label: 'פרטי התור', icon: AppIcons.calendar, onSelected: () => AppLinks.appointment(context, l.id)),
              AppMenuEntry(label: 'הצגה ביומן', icon: AppIcons.clock, onSelected: () => AppLinks.calendarDay(context, l.start)),
              ...?widget.menuOf?.call(l),
            ],
            cells: short ? _short(context, c, l) : [for (final col in widget.columns) _cell(context, c, col, l)],
          ),
      ],
      footer: hidden == 0
          ? null
          : AppLinkText('עוד $hidden תורים', semanticLabel: 'הצגת עוד $hidden תורים', onTap: () => setState(() => _all = true)),
    );
  }

  /// The same cells in pairs. Who it is for, or with, joins the first pair when the table has them.
  List<Widget> _short(BuildContext context, AppColors c, AppointmentLine l) {
    Widget cell(AppointmentColumn col, {bool atEnd = false}) => _cell(context, c, col, l, atEnd: atEnd);
    final columns = widget.columns;
    // One without a project or an artist leaves the line out: a dash alone says nothing here, with no column name over it.
    bool named(AppointmentColumn col) => switch (col) {
      AppointmentColumn.customer => l.customerName != null,
      AppointmentColumn.project || AppointmentColumn.session => l.projectTitle != null,
      AppointmentColumn.artist => l.staffName != null,
      _ => false,
    };
    final people = [for (final col in columns) if (named(col)) cell(col == AppointmentColumn.session ? AppointmentColumn.project : col)];
    final start = AppTableStack(cell(AppointmentColumn.what), cell(AppointmentColumn.when));
    return [
      people.isEmpty ? start : Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: Space.xs, children: [start, ...people]),
      columns.contains(AppointmentColumn.price)
          ? AppTableStack(cell(AppointmentColumn.status, atEnd: true), cell(AppointmentColumn.price, atEnd: true), atEnd: true)
          : cell(AppointmentColumn.status, atEnd: true),
    ];
  }

  Widget _cell(BuildContext context, AppColors c, AppointmentColumn col, AppointmentLine l, {bool atEnd = false}) {
    final side = atEnd ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart;
    final off = l.status == ApptStatus.cancelled || l.status == ApptStatus.noShow;
    Widget text(String? s, {bool strong = false}) => Text(
      s ?? '—',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: (strong ? AppText.labelMedium : AppText.bodySmall).copyWith(color: off || s == null ? c.textTertiary : strong ? c.textPrimary : c.textSecondary),
    );
    Widget link(String? s, String? id, void Function(BuildContext, String) open) => s == null
        ? text(null)
        : id == null
        ? text(s)
        : Align(
            alignment: side,
            child: AppLinkText(s, onTap: () => open(context, id)),
          );
    return switch (col) {
      AppointmentColumn.what => text(l.what, strong: true),
      AppointmentColumn.session => l.projectTitle == null
          ? text(l.what, strong: true)
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [text(l.what, strong: true), link(l.projectTitle, l.projectId, AppLinks.project)],
            ),
      AppointmentColumn.when => text(_when(l.start), strong: l.waiting),
      AppointmentColumn.customer => link(l.customerName, l.customerId, AppLinks.customer),
      AppointmentColumn.project => link(l.projectTitle, l.projectId, AppLinks.project),
      AppointmentColumn.artist => link(l.staffName, l.staffId, AppLinks.member),
      AppointmentColumn.status => Align(
        alignment: side,
        // The button already says the session waits; without it the badge does.
        child: l.waiting && widget.onClose != null && !widget.columns.contains(AppointmentColumn.price)
            ? _closeButton(l)
            : l.waiting
            ? const StatusBadge(label: 'ממתין לסגירה', tone: StatusTone.warning, dot: false)
            : StatusBadge(label: l.status.label, tone: l.status.tone, dot: false),
      ),
      AppointmentColumn.price => l.waiting && widget.onClose != null
          ? Align(alignment: side, child: _closeButton(l))
          : text(l.price, strong: l.price?.startsWith('₪') ?? false),
    };
  }

  Widget _closeButton(AppointmentLine l) => AppButton(label: 'סגירת סשן', style: AppButtonStyle.secondary, size: AppButtonSize.small, onPressed: () => widget.onClose!(l.id));

  String _when(DateTime d) => recordWhen(d, now: widget.now);
}

/// `היום · 14:00`, `יום שלישי 29.12 · 11:00`, and with the year once it is another year's: a record goes back years.
String recordWhen(DateTime d, {DateTime? now}) {
  final n = now ?? DateTime.now();
  // In hours and rounded: a day the clocks change is not 24 of them.
  final days = (dateOnly(d).difference(dateOnly(n)).inHours / 24).round();
  final day = switch (days) {
    0 => 'היום',
    1 => 'מחר',
    -1 => 'אתמול',
    _ when d.year != n.year && days.abs() > 60 => '${d.day}.${d.month}.${d.year}',
    _ => 'יום ${shortDate(d)}',
  };
  return '$day · ${hhmm(d)}';
}
