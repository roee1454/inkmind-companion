import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/auth/session_controller.dart' show isAdminProvider;
import '../../../core/routing/back_navigation.dart' show moreBack;
import '../../../core/routing/route_guard.dart' show Paths;
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../settings/widgets/settings_frame.dart' show SettingsCard, SettingsPageFrame, settingsPanel;
import '../data/analytics_models.dart';
import '../logic/analytics_text.dart';
import '../sheets/source_links_sheet.dart';
import '../state/analytics_state.dart';
import '../widgets/analytics_desk.dart';
import '../widgets/answer_details.dart';
import '../widgets/answer_row.dart';
import '../widgets/inquiries_summary.dart';

/// "אנליטיקה": what the new customers of a period did, for an owner who wants answers and not a dashboard. The number
/// of inquiries and how far they got, then five questions, each answered in one line that opens to what stands behind
/// it. On a computer the open question stands beside the list ([AnalyticsDesk]).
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
    if (context.onDesk) {
      return AnalyticsDesk(question: _open ?? Question.sources, onSelect: (q) => setState(() => _open = q));
    }
    final admin = ref.watch(isAdminProvider);
    if (!admin) {
      return SettingsPageFrame(
        title: 'אנליטיקה',
        showBack: moreBack(context) != null,
        backTo: Paths.landing,
        body: const AppEmptyState(
          icon: AppIcons.lock,
          title: adminsOnlyTitle,
          description: adminsOnlyText,
        ),
      );
    }
    final state = ref.watch(analyticsProvider);
    void openLinks() => showSourceLinksSheet(context);
    return SettingsPageFrame(
      title: 'אנליטיקה',
      showBack: moreBack(context) != null,
      backTo: Paths.landing,
      maxWidth: 640,
      notice: state.value?.offline == true
          ? const AppBanner(message: offlineNotice, tone: FeedbackTone.warning)
          : null,
      actions: const [_PeriodPill()],
      body: switch (state) {
        AsyncValue(:final value?) => AppRefresh(
          onRefresh: ref.read(analyticsProvider.notifier).refresh,
          child: _Body(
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

class _QuestionsTitle extends StatelessWidget {
  const _QuestionsTitle();

  @override
  Widget build(BuildContext context) => context.onPhone
      ? const SizedBox(height: Space.lg)
      : Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(Space.xs, Space.xl, Space.xs, Space.sm),
          child: Text(questionsTitle, style: AppText.labelMedium.copyWith(color: context.colors.textSecondary)),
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
    child: FlushRows(child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final q in Question.values) builder(q, answerFor(q, report), q == Question.values.last)],
    )),
  );
}

/// What counts as an inquiry, in one quiet line.
class _Foot extends StatelessWidget {
  const _Foot();

  @override
  Widget build(BuildContext context) => context.onPhone
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(Space.xs, Space.md, Space.xs, 0),
          child: Text(
            whatIsAnInquiry,
            style: context.meta.copyWith(color: context.colors.textTertiary),
          ),
        );
}

/// A period with no new customers: what will show here, and the links that make the sources known from the start.
class _NoInquiries extends ConsumerWidget {
  const _NoInquiries({required this.onOpenLinks});

  final VoidCallback onOpenLinks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final longest = ref.watch(analyticsPeriodProvider) == AnalyticsPeriod.values.last;
    return Padding(
      padding: const EdgeInsets.only(top: Space.md),
      child: SettingsCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Space.md,
          children: [
            if (!context.onPhone)
              Text(
                noInquiriesText(longest: longest),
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
  Widget build(BuildContext context, WidgetRef ref) => Center(
    child: AppEmptyState(
      icon: AppIcons.trendUp,
      title: loadFailedTitle,
      description: loadFailedText(error),
      tells: AppError.isNetwork(error),
      actionLabel: 'ניסיון חוזר',
      onAction: ref.read(analyticsProvider.notifier).retry,
    ),
  );
}
