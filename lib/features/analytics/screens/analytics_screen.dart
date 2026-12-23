import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/session_controller.dart' show isAdminProvider;
import '../../../core/errors/app_error.dart';
import '../../../core/routing/back_navigation.dart' show moreBack;
import '../../../core/routing/route_guard.dart' show Paths;
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../settings/widgets/settings_frame.dart' show SettingsCard, SettingsPageFrame, settingsPanel;
import '../data/analytics_models.dart';
import '../logic/analytics_text.dart';
import '../sheets/source_links_sheet.dart';
import '../state/analytics_state.dart';
import '../widgets/answer_details.dart';
import '../widgets/answer_row.dart';
import '../widgets/inquiries_summary.dart';

/// "אנליטיקה": what the new customers of a period did, for an owner who wants answers and not a dashboard. The number
/// of inquiries and how far they got, then five questions, each answered in one line that opens to what stands behind
/// it. On a computer the open question stands beside the list.
class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  /// The question whose details are open; one at a time. A computer always shows one.
  Question? _open = Question.sources;

  @override
  Widget build(BuildContext context) {
    final admin = ref.watch(isAdminProvider);
    final wide = AppMotion.isWide(context);
    if (!admin) {
      return SettingsPageFrame(
        title: 'אנליטיקה',
        showBack: moreBack(context) != null,
        backTo: Paths.landing,
        body: const AppEmptyState(
          icon: AppIcons.lock,
          title: 'המסך הזה פתוח למנהלים',
          description: 'האנליטיקה של הסטודיו מוצגת לבעלים ולמנהלים בלבד.',
        ),
      );
    }
    final state = ref.watch(analyticsProvider);
    void openLinks() => showSourceLinksSheet(context);
    return SettingsPageFrame(
      title: 'אנליטיקה',
      showBack: moreBack(context) != null,
      backTo: Paths.landing,
      maxWidth: wide ? 1120 : 640,
      notice: state.value?.offline == true
          ? const AppBanner(message: 'אין חיבור לשרת. מוצגים הנתונים האחרונים שנטענו.', tone: FeedbackTone.warning)
          : null,
      actions: const [_PeriodPill()],
      body: switch (state) {
        AsyncValue(:final value?) => AppRefresh(
          onRefresh: ref.read(analyticsProvider.notifier).refresh,
          child: wide
              ? _WideBody(
                  report: value.report,
                  selected: _open ?? Question.sources,
                  onSelect: (q) => setState(() => _open = q),
                  onOpenLinks: openLinks,
                )
              : _Body(
                  report: value.report,
                  open: _open,
                  onToggle: (q) => setState(() => _open = _open == q ? null : q),
                  onOpenLinks: openLinks,
                ),
        ),
        AsyncValue(:final error?) => _Failed(error: error),
        _ => const _Loading(),
      },
    );
  }
}

class _PeriodPill extends ConsumerWidget {
  const _PeriodPill();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shown = ref.watch(analyticsPeriodProvider);
    return AppMenuPill(
      label: periodLabel(shown),
      semanticLabel: 'תקופה: ${periodLabel(shown)}',
      entries: [
        for (final p in AnalyticsPeriod.values)
          AppMenuEntry(
            label: periodLabel(p),
            icon: p == shown ? AppIcons.check : null,
            onSelected: () => ref.read(analyticsPeriodProvider.notifier).set(p),
          ),
      ],
    );
  }
}

/// The page on a phone: the period, then the questions, each opening in place.
class _Body extends StatelessWidget {
  const _Body({required this.report, required this.open, required this.onToggle, required this.onOpenLinks});

  final InquiriesReport report;
  final Question? open;
  final ValueChanged<Question> onToggle;
  final VoidCallback onOpenLinks;

  @override
  Widget build(BuildContext context) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, Space.xxl),
    children: [
      InquiriesSummary(report: report),
      if (report.inquiries == 0)
        _NoInquiries(onOpenLinks: onOpenLinks)
      else ...[
        if (report.tooFew) ...[
          const SizedBox(height: Space.md),
          AppBanner(message: tooFewNotice(report), tone: FeedbackTone.info),
        ],
        const _QuestionsTitle(),
        _Questions(
          report: report,
          builder: (q, answer, last) => AnswerRow(
            question: q,
            answer: answer,
            open: open == q,
            onTap: () => onToggle(q),
            details: AnswerDetails(question: q, report: report, onOpenLinks: onOpenLinks),
            showDivider: !last,
          ),
        ),
        const _Foot(),
      ],
    ],
  );
}

/// The page on a computer: the period and the questions at the start edge, the picked question's details beside them.
class _WideBody extends StatelessWidget {
  const _WideBody({required this.report, required this.selected, required this.onSelect, required this.onOpenLinks});

  final InquiriesReport report;
  final Question selected;
  final ValueChanged<Question> onSelect;
  final VoidCallback onOpenLinks;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final answer = answerFor(selected, report);
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(Space.xl, Space.lg, Space.xl, Space.xxl),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 400,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                InquiriesSummary(report: report),
                if (report.inquiries > 0) ...[
                  if (report.tooFew) ...[
                    const SizedBox(height: Space.md),
                    AppBanner(message: tooFewNotice(report), tone: FeedbackTone.info),
                  ],
                  const SizedBox(height: Space.md),
                  _Questions(
                    report: report,
                    builder: (q, a, last) =>
                        AnswerRow(question: q, answer: a, selected: selected == q, onTap: () => onSelect(q), showDivider: !last),
                  ),
                  const _Foot(),
                ],
              ],
            ),
          ),
          const SizedBox(width: Space.xl),
          Expanded(
            child: report.inquiries == 0
                ? _NoInquiries(onOpenLinks: onOpenLinks, gap: 0)
                : SettingsCard(
                    padding: const EdgeInsets.all(Space.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(questionTitle(selected), style: AppText.titleMedium.copyWith(color: c.textPrimary)),
                        const SizedBox(height: Space.xs),
                        Text(answer.lead, style: AppText.bodyMedium.copyWith(color: c.textSecondary)),
                        const SizedBox(height: Space.lg),
                        AnswerDetails(question: selected, report: report, onOpenLinks: onOpenLinks),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _QuestionsTitle extends StatelessWidget {
  const _QuestionsTitle();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(Space.xs, Space.xl, Space.xs, Space.sm),
    child: Text('מה אפשר ללמוד מזה', style: AppText.labelMedium.copyWith(color: context.colors.textSecondary)),
  );
}

/// The five questions in one panel, a hairline between them.
class _Questions extends StatelessWidget {
  const _Questions({required this.report, required this.builder});

  final InquiriesReport report;
  final Widget Function(Question question, Answer answer, bool last) builder;

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: settingsPanel(context),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final q in Question.values) builder(q, answerFor(q, report), q == Question.values.last)],
    ),
  );
}

/// What counts as an inquiry, in one quiet line.
class _Foot extends StatelessWidget {
  const _Foot();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(Space.xs, Space.md, Space.xs, 0),
    child: Text(
      'פנייה היא לקוח חדש שכתב לסטודיו בתקופה הזו. לקוחות הדגמה לא נספרים.',
      style: AppText.caption.copyWith(color: context.colors.textTertiary),
    ),
  );
}

/// A period with no new customers: what will show here, and the links that make the sources known from the start.
class _NoInquiries extends ConsumerWidget {
  const _NoInquiries({required this.onOpenLinks, this.gap = Space.md});

  final VoidCallback onOpenLinks;
  final double gap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final longest = ref.watch(analyticsPeriodProvider) == AnalyticsPeriod.values.last;
    return Padding(
      padding: EdgeInsets.only(top: gap),
      child: SettingsCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Space.md,
          children: [
            Text(
              'כשלקוחות חדשים יכתבו לסטודיו, יופיע כאן מאיפה הם הגיעו, עד לאן התקדמו ואיפה עצרו.${longest ? '' : ' אפשר גם לבחור למעלה תקופה ארוכה יותר.'}',
              style: AppText.bodyMedium.copyWith(color: c.textSecondary),
            ),
            AppButton(label: 'קישורים למעקב', icon: AppIcons.link, onPressed: onOpenLinks),
          ],
        ),
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(Space.lg),
    children: const [AppSkeleton(height: 240), SizedBox(height: Space.xl), AppSkeleton(height: 360)],
  );
}

class _Failed extends ConsumerWidget {
  const _Failed({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppEmptyState(
    icon: AppIcons.trendUp,
    title: 'לא הצלחנו לטעון את האנליטיקה',
    description: error is AppError && (error as AppError).code == AppError.network.code
        ? 'אין חיבור לשרת. בדקו את החיבור ונסו שוב.'
        : 'יש בעיה בחיבור לשרת. נסו שוב.',
    actionLabel: 'ניסיון חוזר',
    onAction: ref.read(analyticsProvider.notifier).retry,
  );
}
