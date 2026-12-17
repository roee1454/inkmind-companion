import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/routing/back_navigation.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../settings/settings_paths.dart';
import '../data/cost_models.dart';
import '../logic/costs_format.dart';
import '../sheets/cost_settings_sheet.dart';
import '../state/costs_state.dart';
import '../widgets/cost_card_parts.dart';
import '../widgets/costs_carousel.dart';
import '../widgets/costs_chart.dart';
import '../widgets/provider_card.dart';
import '../widgets/summary_card.dart';

/// What the system costs each month: a summary card, then one card per service, and the month day by day under them.
/// On a phone the cards are a carousel that the tabs follow; on a wide window they all sit on one grid.
class CostsScreen extends ConsumerWidget {
  const CostsScreen({super.key});

  static const _wide = Breakpoints.desktop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(costsProvider);
    final index = ref.watch(costsCardIndexProvider);
    final data = state.value;
    final wide = MediaQuery.sizeOf(context).width >= _wide;
    final month = data?.month;
    final c = context.colors;

    return Scaffold(
      backgroundColor: c.bgCanvas,
      body: Column(
        children: [
          AppTopBar(
            title: 'עלויות חודשיות',
            tabs: wide || month == null
                ? const [AppTabData('עלויות חודשיות')]
                : [
                    const AppTabData('סיכום'),
                    for (final p in month.providers) AppTabData(providerName(p.provider), tone: providerTone(p)),
                  ],
            index: wide ? 0 : index,
            onChanged: (i) => ref.read(costsCardIndexProvider.notifier).set(i),
            onBack: () => goBack(context, fallback: SettingsPaths.home),
            maxWidth: wide ? 1180 : null,
            notice: data?.offline == true
                ? const AppBanner(message: 'אין חיבור לשרת. מוצגים הנתונים האחרונים שנטענו.', tone: FeedbackTone.warning)
                : null,
            actions: [
              _MonthPill(current: month?.month),
              if (month != null)
                AppIconButton(
                  icon: AppIcons.sliders,
                  semanticLabel: 'תקציבים ושער',
                  onPressed: () => showCostSettingsSheet(context, month),
                ),
            ],
          ),
          Expanded(
            child: UnderTopBar(
              child: switch (state) {
                AsyncValue(:final value?) => RefreshIndicator(
                  onRefresh: ref.read(costsProvider.notifier).refreshFromProviders,
                  child: wide ? _Grid(month: value.month) : _Phone(month: value.month, index: index),
                ),
                AsyncValue(:final error?) => _Failed(error: error),
                _ => const _Loading(),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthPill extends ConsumerWidget {
  const _MonthPill({required this.current});

  final String? current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final months = pickableMonths(DateTime.now());
    final shown = current ?? months.first;
    return AppMenuPill(
      label: monthLabel(shown),
      semanticLabel: 'חודש: ${monthLabel(shown)}',
      entries: [
        for (final m in months)
          AppMenuEntry(
            label: monthLabel(m),
            icon: m == shown ? AppIcons.check : null,
            onSelected: () => ref.read(costsMonthChoiceProvider.notifier).set(m == months.first ? null : m),
          ),
      ],
    );
  }
}

/// The cards in carousel order: the summary, then each service.
List<Widget> _cards(BuildContext context, WidgetRef ref, CostsMonth month, DateTime now) => [
  SummaryCard(
    month: month,
    now: now,
    onOpen: (p) => ref.read(costsCardIndexProvider.notifier).set(CostProvider.values.indexOf(p) + 1),
    onSetBudget: () => showCostSettingsSheet(context, month),
  ),
  for (final p in month.providers) ProviderCard(provider: p, month: month, now: now),
];

class _Phone extends ConsumerWidget {
  const _Phone({required this.month, required this.index});

  final CostsMonth month;
  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(top: Space.lg, bottom: Space.xxl),
      children: [
        CostsCarousel(
          index: index,
          onChanged: (i) => ref.read(costsCardIndexProvider.notifier).set(i),
          children: _cards(context, ref, month, now),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, 0),
          child: CostsChartCard(month: month, index: index),
        ),
        _SyncLine(month: month, now: now),
      ],
    );
  }
}

class _Grid extends ConsumerWidget {
  const _Grid({required this.month});

  final CostsMonth month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final cards = _cards(context, ref, month, now);
    final index = ref.watch(costsCardIndexProvider);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(Space.xl),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Space.lg,
              children: [
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: Space.lg,
                    children: [
                      Expanded(flex: 5, child: cards[0]),
                      Expanded(flex: 7, child: CostsChartCard(month: month, index: index, chartHeight: 300)),
                    ],
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: Space.lg,
                  children: [for (final card in cards.skip(1)) Expanded(child: card)],
                ),
                _SyncLine(month: month, now: now),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// When the figures were fetched, and a button to fetch them now.
class _SyncLine extends ConsumerWidget {
  const _SyncLine({required this.month, required this.now});

  final CostsMonth month;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final refreshing = ref.watch(costsProvider).value?.refreshing ?? false;
    final synced = [
      for (final p in month.providers)
        if (p.provider != CostProvider.groq && p.syncedAt != null) p.syncedAt!,
    ];
    final oldest = synced.isEmpty ? null : synced.reduce((a, b) => a.isBefore(b) ? a : b);
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.sm, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              [
                oldest == null
                    ? 'Groq מחושב מההודעות הקוליות בכל טעינה.'
                    : 'עודכן ${syncedLabel(oldest, now)}. Claude ו-WhatsApp מתעדכנים פעם בשעה; Groq מחושב בכל טעינה.',
                if (month.exchangeRate != null) rateLine(month.exchangeRate!, month.currency, auto: month.settings.usdRateAuto),
              ].join('\n'),
              style: AppText.caption.copyWith(color: c.textTertiary),
            ),
          ),
          refreshing
              ? const Padding(padding: EdgeInsets.all(Space.md), child: AppSpinner(size: SpinnerSize.small))
              : AppIconButton(
                  icon: AppIcons.refresh,
                  semanticLabel: 'משיכת נתונים עכשיו',
                  onPressed: ref.read(costsProvider.notifier).refreshFromProviders,
                ),
        ],
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(Space.lg),
    children: const [
      AppSkeleton(height: 28, width: 160),
      SizedBox(height: Space.md),
      AppSkeleton(height: 220),
      SizedBox(height: Space.lg),
      AppSkeleton(height: 200),
    ],
  );
}

class _Failed extends ConsumerWidget {
  const _Failed({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppEmptyState(
    icon: AppIcons.receipt,
    title: 'לא הצלחנו לטעון את העלויות',
    description: error is AppError && (error as AppError).code == AppError.network.code
        ? 'אין חיבור לשרת. בדקו את החיבור ונסו שוב.'
        : 'יש בעיה בחיבור לשרת. נסו שוב.',
    actionLabel: 'ניסיון חוזר',
    onAction: ref.read(costsProvider.notifier).retry,
  );
}
