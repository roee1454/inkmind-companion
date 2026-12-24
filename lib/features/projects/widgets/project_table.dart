import 'package:material_ui/material_ui.dart';

import '../../../core/routing/app_links.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../calendar/widgets/appointment_table.dart' show recordWhen;
import '../../customers/data/customer_models.dart' show CustomerProject;
import '../../customers/logic/customer_format.dart' show stageLabel, stageTone;
import '../data/project_models.dart';
import '../logic/project_format.dart';

/// One line of a [ProjectTable]: a customer's project or an artist's.
class ProjectLine {
  const ProjectLine({
    required this.id,
    required this.title,
    required this.stage,
    required this.sessionsDone,
    required this.due,
    required this.credit,
    this.estimatedSessions,
    this.nextAt,
    this.customerId,
    this.customerName,
    this.staffId,
    this.staffName,
  });

  factory ProjectLine.ofCustomer(CustomerProject p) => ProjectLine(
    id: p.id,
    title: p.title,
    stage: p.stage,
    sessionsDone: p.sessionsDone,
    estimatedSessions: p.estimatedSessions,
    nextAt: p.nextAppointmentAt,
    due: p.due,
    credit: p.credit,
    staffId: p.staffId,
    staffName: p.staffName,
  );

  factory ProjectLine.ofRow(ProjectRow p) => ProjectLine(
    id: p.projectId,
    title: p.title,
    stage: p.stage,
    sessionsDone: p.sessionsDone,
    estimatedSessions: p.estimatedSessions,
    nextAt: p.nextAppointmentAt,
    due: p.due,
    credit: p.credit,
    customerId: p.customerId,
    customerName: customerLabel(p.customerName, p.customerPhone),
    staffId: p.staffId,
    staffName: p.staffName,
  );

  final String id;
  final String title;
  final String stage;
  final int sessionsDone;
  final int? estimatedSessions;
  final DateTime? nextAt;
  final int due;
  final int credit;
  final String? customerId;
  final String? customerName;
  final String? staffId;
  final String? staffName;
}

enum ProjectColumn {
  title('פרויקט', 8),
  customer('לקוח', 5),
  artist('מקעקע', 5),
  stage('שלב', 5),
  sessions('סשנים', 4),
  next('התור הבא', 8),
  balance('יתרה', 5);

  const ProjectColumn(this.label, this.flex);
  final String label;
  final int flex;
}

/// The projects of a customer or of an artist on a computer: a row opens the project, and the customer and the artist in
/// it are links of their own. Where there is no room for the columns every project takes a few lines: its name and when it
/// goes on, and at the end its stage and balance.
class ProjectTable extends StatefulWidget {
  const ProjectTable({super.key, required this.lines, required this.columns, this.limit});

  final List<ProjectLine> lines;
  final List<ProjectColumn> columns;

  /// How many show before "more"; null shows them all.
  final int? limit;

  @override
  State<ProjectTable> createState() => _ProjectTableState();
}

class _ProjectTableState extends State<ProjectTable> {
  bool _all = false;

  static const double _columnsFrom = 540;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) => _table(context, short: box.maxWidth < _columnsFrom));

  Widget _table(BuildContext context, {required bool short}) {
    final limit = widget.limit;
    final cut = !_all && limit != null && widget.lines.length > limit + 1;
    final shown = cut ? widget.lines.take(limit).toList() : widget.lines;
    final hidden = widget.lines.length - shown.length;
    return AppTable(
      arrows: true,
      showHeader: !short,
      columns: short ? const [AppTableColumn('פרויקט', flex: 3), AppTableColumn('שלב', flex: 2)] : [for (final col in widget.columns) AppTableColumn(col.label, flex: col.flex)],
      rows: [
        for (final l in shown)
          AppTableRow(
            semanticLabel: '${l.title}, ${stageLabel(l.stage)}',
            onTap: () => AppLinks.project(context, l.id),
            cells: short ? _short(context, l) : [for (final col in widget.columns) _cell(context, col, l)],
          ),
      ],
      footer: hidden == 0 ? null : AppLinkText('עוד $hidden פרויקטים', onTap: () => setState(() => _all = true)),
    );
  }

  /// The same cells in two stacks; what a project does not have yet is left out instead of drawn as a dash.
  List<Widget> _short(BuildContext context, ProjectLine l) {
    final columns = widget.columns;
    bool shows(ProjectColumn col) => switch (col) {
      ProjectColumn.customer => l.customerName != null,
      ProjectColumn.artist => l.staffName != null,
      ProjectColumn.sessions => _sessions(l) != null,
      ProjectColumn.next => _next(l) != null,
      ProjectColumn.balance => l.due > 0 || l.credit > 0,
      _ => true,
    } && columns.contains(col);
    Widget stack(List<ProjectColumn> cols, {bool atEnd = false}) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: atEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      spacing: Space.xs,
      children: [for (final col in cols) if (shows(col)) _cell(context, col, l, short: true, atEnd: atEnd)],
    );
    return [
      stack(const [ProjectColumn.title, ProjectColumn.customer, ProjectColumn.artist, ProjectColumn.next, ProjectColumn.sessions]),
      stack(const [ProjectColumn.stage, ProjectColumn.balance], atEnd: true),
    ];
  }

  static String? _sessions(ProjectLine l) => l.estimatedSessions != null
      ? '${l.sessionsDone} מתוך ~${l.estimatedSessions}'
      : l.sessionsDone > 0
      ? '${l.sessionsDone}'
      : null;

  static String? _next(ProjectLine l) => l.nextAt == null || l.stage == 'completed' || l.stage == 'lost' ? null : recordWhen(l.nextAt!.toLocal());

  Widget _cell(BuildContext context, ProjectColumn col, ProjectLine l, {bool short = false, bool atEnd = false}) {
    final c = context.colors;
    Widget text(String? s, {TextStyle? style, Color? color, int lines = 1}) =>
        Text(s ?? '—', maxLines: lines, overflow: TextOverflow.ellipsis, style: (style ?? AppText.bodySmall).copyWith(color: s == null ? c.textTertiary : color ?? c.textSecondary));
    Widget link(String? s, String? id, void Function(BuildContext, String) open) => s == null || id == null
        ? text(s)
        : Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppLinkText(s, onTap: () => open(context, id)),
          );
    // A sum that is longer than its column shrinks: half a sum of money is a wrong one.
    Widget sum(String s, Color color) => FittedBox(
      fit: BoxFit.scaleDown,
      alignment: atEnd ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
      child: text(s, style: AppText.labelMedium, color: color),
    );
    return switch (col) {
      ProjectColumn.title => text(l.title, style: AppText.labelMedium, color: c.textPrimary, lines: 2),
      ProjectColumn.customer => link(l.customerName, l.customerId, AppLinks.customer),
      ProjectColumn.artist => link(l.staffName, l.staffId, AppLinks.member),
      ProjectColumn.stage => Align(
        alignment: atEnd ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
        child: StatusBadge(label: stageLabel(l.stage), tone: stageTone(l.stage), dot: false),
      ),
      ProjectColumn.sessions => text(short ? (l.estimatedSessions == null && l.sessionsDone == 1 ? 'סשן אחד' : '${_sessions(l)} סשנים') : _sessions(l)),
      ProjectColumn.next => text(_next(l)),
      ProjectColumn.balance => l.due > 0
          ? sum('חייב ₪${formatAmount(l.due)}', c.textDanger)
          : l.credit > 0
          ? sum('זכות ₪${formatAmount(l.credit)}', c.textSuccess)
          : text(null),
    };
  }
}
