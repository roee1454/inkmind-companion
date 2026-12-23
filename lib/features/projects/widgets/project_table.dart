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
  next('התור הבא', 7),
  balance('יתרה', 4);

  const ProjectColumn(this.label, this.flex);
  final String label;
  final int flex;
}

/// The projects of a customer or of an artist on a computer: a row opens the project, and the customer and the artist in
/// it are links of their own.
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

  @override
  Widget build(BuildContext context) {
    final limit = widget.limit;
    final cut = !_all && limit != null && widget.lines.length > limit + 1;
    final shown = cut ? widget.lines.take(limit).toList() : widget.lines;
    final hidden = widget.lines.length - shown.length;
    return AppTable(
      arrows: true,
      columns: [for (final col in widget.columns) AppTableColumn(col.label, flex: col.flex)],
      rows: [
        for (final l in shown)
          AppTableRow(
            semanticLabel: '${l.title}, ${stageLabel(l.stage)}',
            onTap: () => AppLinks.project(context, l.id),
            cells: [for (final col in widget.columns) _cell(context, col, l)],
          ),
      ],
      footer: hidden == 0 ? null : AppLinkText('עוד $hidden פרויקטים', onTap: () => setState(() => _all = true)),
    );
  }

  Widget _cell(BuildContext context, ProjectColumn col, ProjectLine l) {
    final c = context.colors;
    Widget text(String? s, {TextStyle? style, Color? color}) =>
        Text(s ?? '—', maxLines: 1, overflow: TextOverflow.ellipsis, style: (style ?? AppText.bodySmall).copyWith(color: s == null ? c.textTertiary : color ?? c.textSecondary));
    Widget link(String? s, String? id, void Function(BuildContext, String) open) => s == null || id == null
        ? text(s)
        : Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppLinkText(s, onTap: () => open(context, id)),
          );
    final closed = l.stage == 'completed' || l.stage == 'lost';
    return switch (col) {
      ProjectColumn.title => text(l.title, style: AppText.labelMedium, color: c.textPrimary),
      ProjectColumn.customer => link(l.customerName, l.customerId, AppLinks.customer),
      ProjectColumn.artist => link(l.staffName, l.staffId, AppLinks.member),
      ProjectColumn.stage => Align(
        alignment: AlignmentDirectional.centerStart,
        child: StatusBadge(label: stageLabel(l.stage), tone: stageTone(l.stage)),
      ),
      ProjectColumn.sessions => text(
        l.estimatedSessions != null
            ? '${l.sessionsDone} מתוך ~${l.estimatedSessions}'
            : l.sessionsDone > 0
            ? '${l.sessionsDone}'
            : null,
      ),
      ProjectColumn.next => text(closed || l.nextAt == null ? null : recordWhen(l.nextAt!.toLocal())),
      ProjectColumn.balance => l.due > 0
          ? text('חייב ₪${formatAmount(l.due)}', style: AppText.labelMedium, color: c.textDanger)
          : l.credit > 0
          ? text('זכות ₪${formatAmount(l.credit)}', style: AppText.labelMedium, color: c.textSuccess)
          : text(null),
    };
  }
}
