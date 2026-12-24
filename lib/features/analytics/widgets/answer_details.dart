import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/analytics_models.dart';
import '../logic/analytics_text.dart';

/// What stands behind a question's answer: every row that was counted, as a bar with its number. On a computer the rows are
/// a [BarTable].
class AnswerDetails extends StatelessWidget {
  const AnswerDetails({super.key, required this.question, required this.report, required this.onOpenLinks});

  final Question question;
  final InquiriesReport report;

  /// Opens the tracked links.
  final VoidCallback onOpenLinks;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Space.md + Space.xxs,
    children: switch (question) {
      Question.sources => _sources(context),
      Question.bestSource => _bestSource(context),
      Question.stops => _stops(context),
      Question.artists => _artists(context),
      Question.styles => _styles(context),
    },
  );

  /// The table on a computer: the figures under [columns], and the bars split by what became an appointment when [split].
  Widget _table(BuildContext context, List<(String, double)> columns, List<BarTableRow> rows, {bool split = false, bool longNames = false}) {
    final width = MediaQuery.sizeOf(context).width;
    final large = width >= DeskSizes.large;
    return BarTable(
      stacked: width < Breakpoints.wide,
      nameWidth: longNames ? 276 : large ? 200 : 150,
      columns: [for (final (name, w) in columns) (name, large ? w + 12 : w)],
      legend: split ? _bookedKeys(context) : const [],
      rows: rows,
    );
  }

  static const _inquiriesAndBooked = [('פניות', 52.0), ('לתור', 44.0)];

  List<Widget> _sources(BuildContext context) {
    final r = report;
    final known = r.sources.any((s) => s.known);
    if (!known) {
      return [
        const _Note('מקור נרשם כשלקוח מגיע ממודעה, כשהוא מספר איך שמע על הסטודיו, או כשהוא נכנס דרך קישור שהכנת למקום מסוים.'),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppButton(label: 'קישורים למעקב', icon: AppIcons.link, onPressed: onOpenLinks),
        ),
      ];
    }
    final max = r.sources.fold(0, (m, s) => s.inquiries > m ? s.inquiries : m);
    final unknown = r.sources.where((s) => s.source == unknownSource).fold(0, (a, s) => a + s.inquiries);
    return [
      if (context.onDesk)
        _table(context, _inquiriesAndBooked, split: true, [
          for (final s in r.sources)
            BarTableRow(label: sourceName(s.source), value: s.inquiries, max: max, part: s.booked, figures: ['${s.inquiries}', '${s.booked}']),
        ])
      else ...[
        const _BookedLegend(),
        for (final s in r.sources)
          BarRow(label: sourceName(s.source), value: s.inquiries, max: max, part: s.booked, detail: '${s.booked} לתור'),
      ],
      _LinksNote(text: unknownSourceNote(unknown), onOpenLinks: onOpenLinks),
    ];
  }

  List<Widget> _bestSource(BuildContext context) {
    final (:compared, :tooFew) = sourcesByClosing(report);
    // Every bar is as long as the row: what is compared is the share that became an appointment.
    return [
      if (compared.isNotEmpty && context.onDesk)
        _table(context, const [('הפכו לתור', 104)], split: true, [
          for (final s in compared)
            BarTableRow(label: sourceName(s.source), value: s.inquiries, max: s.inquiries, part: s.booked, figures: ['${s.booked} מתוך ${s.inquiries}']),
        ])
      else if (compared.isNotEmpty) ...[
        const _BookedLegend(),
        for (final s in compared)
          BarRow(
            label: sourceName(s.source),
            value: s.inquiries,
            figure: '${s.booked} מתוך ${s.inquiries}',
            max: s.inquiries,
            part: s.booked,
          ),
      ],
      if (tooFew.isNotEmpty)
        _Note('פחות מ-${InquiriesReport.enoughInquiries} פניות, מוקדם להשוות: ${tooFew.join(', ')}.')
      else if (compared.isEmpty)
        const _Note('ההשוואה תופיע כשלמקור אחד לפחות יהיו ${InquiriesReport.enoughInquiries} פניות.'),
    ];
  }

  List<Widget> _stops(BuildContext context) {
    final stops = report.stops;
    if (stops.isEmpty) return const [_Note('כל מי שפנה בתקופה הזו כבר קבע תור.')];
    final max = stops.fold(0, (m, s) => s.count > m ? s.count : m);
    final top = stops.firstWhere((s) => s.stopped, orElse: () => stops.first);
    Widget? badge(StopCount s) => stopDependsOnStudio(s.stop) ? const StatusBadge(label: 'תלוי בסטודיו', tone: StatusTone.warning, dot: false) : null;
    // Only a stop that the answer names is pointed at: not one of several alike, nor one of a handful of customers.
    final named = answerFor(Question.stops, report).concluded;
    return [
      if (context.onDesk)
        _table(context, const [('לקוחות', 56)], longNames: true, [
          for (final s in stops)
            BarTableRow(label: stopName(s.stop), value: s.count, max: max, strong: named && identical(s, top), badge: badge(s), figures: ['${s.count}']),
        ])
      else
        for (final s in stops)
          BarRow(
            label: stopName(s.stop),
            value: s.count,
            max: max,
            strong: identical(s, top) && s.stopped,
            badge: badge(s),
          ),
      const _Note('כל לקוח בלי תור מאושר נספר פעם אחת, במקום שבו הוא נמצא היום.'),
    ];
  }

  List<Widget> _artists(BuildContext context) {
    final artists = report.artists;
    if (artists.isEmpty) return const [_Note('פנייה נספרת למקעקע כשהלקוח בוחר אותו, או כשנקבע לו תור אצלו.')];
    final max = artists.fold(0, (m, a) => a.inquiries > m ? a.inquiries : m);
    if (context.onDesk) {
      return [
        _table(context, _inquiriesAndBooked, split: true, [
          for (final a in artists)
            BarTableRow(label: artistName(a), value: a.inquiries, max: max, part: a.booked, figures: ['${a.inquiries}', '${a.booked}']),
        ]),
      ];
    }
    return [
      const _BookedLegend(),
      for (final a in artists)
        BarRow(label: artistName(a), value: a.inquiries, max: max, part: a.booked, detail: '${a.booked} לתור'),
    ];
  }

  List<Widget> _styles(BuildContext context) {
    final styles = report.styles;
    if (styles.isEmpty) return const [_Note('הסגנון נרשם כשלקוח שמבקש לקבוע מציין אותו בשיחה.')];
    final max = styles.fold(0, (m, s) => s.inquiries > m ? s.inquiries : m);
    return [
      if (context.onDesk)
        _table(context, const [('פניות', 56)], [
          for (final s in styles) BarTableRow(label: styleName(s.style), value: s.inquiries, max: max, figures: ['${s.inquiries}']),
        ])
      else
        for (final s in styles) BarRow(label: styleName(s.style), value: s.inquiries, max: max),
      if (styles.any((s) => s.style == unspecifiedStyle)) const _Note('הסגנון נרשם רק כשהלקוח מציין אותו בשיחה.'),
    ];
  }
}

/// What the two colours of a split bar mean.
List<ChartKey> _bookedKeys(BuildContext context) => [
  ChartKey(color: DataColors.barPart(context), label: 'הפכו לתור'),
  ChartKey(color: DataColors.barRest(context), label: 'עוד לא'),
];

class _BookedLegend extends StatelessWidget {
  const _BookedLegend();

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: Space.md,
    runSpacing: Space.xxs,
    children: _bookedKeys(context),
  );
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: AppText.bodySmall.copyWith(color: context.colors.textSecondary));
}

/// How many inquiries have no known source, and the way to learn more of them.
class _LinksNote extends StatelessWidget {
  const _LinksNote({required this.text, required this.onOpenLinks});

  final String text;
  final VoidCallback onOpenLinks;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(Space.md, Space.xs, Space.xs, Space.xs),
      decoration: BoxDecoration(color: context.inset, borderRadius: Radii.circular(context.onDesk ? Radii.inner : Radii.md)),
      child: Row(
        children: [
          AppGlyphIcon(AppIcons.info, size: 20, color: c.iconSecondary),
          const SizedBox(width: Space.sm),
          Expanded(child: Text(text, style: AppText.bodySmall.copyWith(color: c.textSecondary))),
          AppButton(label: 'קישורים למעקב', style: AppButtonStyle.tertiary, size: AppButtonSize.small, onPressed: onOpenLinks),
        ],
      ),
    );
  }
}
