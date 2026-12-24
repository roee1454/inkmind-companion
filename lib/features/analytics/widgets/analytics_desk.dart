import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/session_controller.dart' show isAdminProvider;
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/analytics_models.dart';
import '../logic/analytics_text.dart';
import '../sheets/source_links_sheet.dart';
import '../state/analytics_state.dart';
import 'answer_details.dart';
import 'answer_row.dart';

/// The analytics on a computer: how far the new customers got, on a card across the page, and under it the five questions
/// beside the details of the one that is open.
class AnalyticsDesk extends ConsumerWidget {
  const AnalyticsDesk({super.key, required this.question, required this.onSelect});

  /// The question whose details are open.
  final Question question;
  final ValueChanged<Question> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(isAdminProvider)) {
      return const _Page(
        alone: AppEmptyState(icon: AppIcons.lock, title: adminsOnlyTitle, description: adminsOnlyText),
      );
    }
    final state = ref.watch(analyticsProvider);
    final period = ref.watch(analyticsPeriodProvider);
    final value = state.value;
    // Another period is on its way: the numbers of the last one stay, dimmed, so the page does not jump.
    final busy = state.isLoading && value != null;
    void openLinks() => showSourceLinksSheet(context);

    final Widget? alone;
    if (state.hasError && !state.isLoading) {
      // Also when another period was on screen: its numbers would stand under the name of the one that failed.
      alone = AppEmptyState(
        icon: AppIcons.trendUp,
        title: loadFailedTitle,
        description: loadFailedText(state.error!),
        actionLabel: 'ניסיון חוזר',
        onAction: ref.read(analyticsProvider.notifier).retry,
      );
    } else if (value != null && value.report.inquiries == 0) {
      alone = AppEmptyState(
        icon: AppIcons.trendUp,
        title: 'אף לקוח חדש לא כתב לסטודיו בתקופה הזו',
        description: noInquiriesText(longest: period == AnalyticsPeriod.values.last),
        actionLabel: 'קישורים למעקב',
        actionIcon: AppIcons.link,
        onAction: openLinks,
        primary: true,
      );
    } else {
      alone = null;
    }
    return _Page(
      actions: [
        if (busy) const AppSpinner(),
        AppSegmentedControl(
          options: [for (final p in AnalyticsPeriod.values) periodLabel(p)],
          selectedIndex: period.index,
          shrink: true,
          fit: true,
          onChanged: (i) => ref.read(analyticsPeriodProvider.notifier).set(AnalyticsPeriod.values[i]),
        ),
      ],
      offline: value?.offline ?? false,
      dimmed: busy,
      onRefresh: ref.read(analyticsProvider.notifier).refresh,
      alone: alone,
      children: [
        if (alone == null) ...[
          _Journey(report: value?.report),
          if (value != null && value.report.tooFew)
            ArrivingPart(child: AppBanner(message: tooFewNotice(value.report), tone: FeedbackTone.info)),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: switch (MediaQuery.sizeOf(context).width) {
                    < Breakpoints.wide => 320,
                    >= DeskSizes.large => 480,
                    _ => 400,
                  },
                  child: _Questions(report: value?.report, selected: question, onSelect: onSelect),
                ),
                const SizedBox(width: DeskSizes.gap),
                Expanded(child: _AnswerCard(question: question, report: value?.report, onOpenLinks: openLinks)),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// The page's name with the periods beside it, and its cards, which scroll together; or one card that fills the page and
/// says why there is nothing to show ([alone]).
class _Page extends StatelessWidget {
  const _Page({this.actions = const [], this.offline = false, this.dimmed = false, this.onRefresh, this.alone, this.children = const []});

  final List<Widget> actions;
  final bool offline;
  final bool dimmed;
  final Future<void> Function()? onRefresh;
  final Widget? alone;
  final List<Widget> children;

  /// On a very large screen a bar stays near its number.
  static const double _maxWidth = 1680;

  @override
  Widget build(BuildContext context) {
    final alone = this.alone;
    final top = [
      AppTopBar(tabs: const [AppTabData('אנליטיקה')], index: 0, onChanged: (_) {}, actions: actions),
      if (offline)
        const Padding(
          padding: EdgeInsets.only(bottom: DeskSizes.gap),
          child: ArrivingPart(child: AppBanner(message: offlineNotice, tone: FeedbackTone.warning)),
        ),
    ];
    Widget body(Widget cards) => Align(
      alignment: AlignmentDirectional.topStart,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxWidth),
        child: AnimatedOpacity(opacity: dimmed ? 0.5 : 1, duration: AppMotion.tab, curve: AppMotion.curve, child: cards),
      ),
    );
    if (alone != null) {
      return Scaffold(
        backgroundColor: context.ground,
        body: DeskPage(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ...top,
              Expanded(child: body(AppCard(child: Center(child: SingleChildScrollView(child: alone))))),
            ],
          ),
        ),
      );
    }
    final scroll = SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: DeskSizes.page(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...top,
          body(Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: DeskSizes.gap, children: children)),
        ],
      ),
    );
    return Scaffold(
      backgroundColor: context.ground,
      body: onRefresh == null ? scroll : AppRefresh(onRefresh: onRefresh!, child: scroll),
    );
  }
}

/// How many new customers wrote and one sentence on what came of them, beside how far they got.
class _Journey extends StatelessWidget {
  const _Journey({required this.report});

  /// Null while it loads.
  final InquiriesReport? report;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final width = MediaQuery.sizeOf(context).width;
    final narrow = width < Breakpoints.wide;
    final r = report;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: Space.xl, vertical: 20),
      child: Row(
        children: [
          SizedBox(
            width: narrow ? 250 : width >= DeskSizes.large ? 432 : 336,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('פניות חדשות', style: AppText.titleSmall.copyWith(color: c.textBrand)),
                const SizedBox(height: Space.xs),
                if (r == null) ...const [
                  AppSkeleton(width: 84, height: 46, radius: 12),
                  SizedBox(height: Space.md),
                  AppSkeleton(width: 210, height: 14),
                ] else ...[
                  Text('${r.inquiries}', style: AppText.displayLarge.copyWith(fontSize: 52, height: 1.1, color: c.textPrimary)),
                  const SizedBox(height: Space.xs),
                  Text(heroSentence(r), style: AppText.bodyMedium.copyWith(fontSize: 15, color: c.textSecondary)),
                ],
              ],
            ),
          ),
          SizedBox(width: narrow ? 28 : Space.xxxl),
          Expanded(child: StepBars(steps: journeySteps(r), loading: r == null)),
        ],
      ),
    );
  }
}

/// The five questions with their short answers, always in sight; the open one is lit.
class _Questions extends StatelessWidget {
  const _Questions({required this.report, required this.selected, required this.onSelect});

  final InquiriesReport? report;
  final Question selected;
  final ValueChanged<Question> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppPanel(
      title: questionsTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final q in Question.values)
            DeskAnswerRow(
              question: q,
              answer: switch (report) {
                final r? => answerFor(q, r),
                null => null,
              },
              selected: q == selected,
              onTap: () => onSelect(q),
              showDivider: q != Question.values.last,
            ),
          Container(
            margin: const EdgeInsets.fromLTRB(DeskSizes.edge, Space.md, DeskSizes.edge, Space.xs),
            padding: const EdgeInsets.only(top: Space.md),
            decoration: BoxDecoration(border: Border(top: BorderSide(color: c.borderHair))),
            child: Text(whatIsAnInquiry, style: AppText.caption.copyWith(color: c.textTertiary)),
          ),
        ],
      ),
    );
  }
}

/// The open question: its answer as a sentence, and every row behind it.
class _AnswerCard extends StatelessWidget {
  const _AnswerCard({required this.question, required this.report, required this.onOpenLinks});

  final Question question;
  final InquiriesReport? report;
  final VoidCallback onOpenLinks;

  @override
  Widget build(BuildContext context) {
    final r = report;
    return AppPanel(
      title: questionTitle(question),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(DeskSizes.edge, 0, DeskSizes.edge, Space.sm),
        child: r == null
            ? const _AnswerSkeleton()
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(answerFor(question, r).lead, style: AppText.bodyMedium.copyWith(fontSize: 15, color: context.colors.textSecondary)),
                  const SizedBox(height: Space.md),
                  AnswerDetails(question: question, report: r, onOpenLinks: onOpenLinks),
                ],
              ),
      ),
    );
  }
}

class _AnswerSkeleton extends StatelessWidget {
  const _AnswerSkeleton();

  static const _rows = [(70.0, 0.92), (101.0, 0.58), (82.0, 0.44), (113.0, 0.3), (94.0, 0.18), (75.0, 0.5)];

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SizedBox(height: Space.xs),
      const AppSkeleton(width: 300, height: 14),
      const SizedBox(height: Space.xl),
      for (final (name, bar) in _rows)
        SizedBox(
          height: 43,
          child: Row(
            children: [
              SizedBox(width: 164, child: Align(alignment: AlignmentDirectional.centerStart, child: AppSkeleton(width: name, height: 13))),
              Expanded(child: FractionallySizedBox(alignment: AlignmentDirectional.centerStart, widthFactor: bar, child: const AppSkeleton(height: 12, radius: 4))),
            ],
          ),
        ),
    ],
  );
}
