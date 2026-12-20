import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../settings/widgets/settings_frame.dart' show SettingsPageFrame;
import '../data/cost_models.dart';
import '../logic/costs_format.dart';
import '../sheets/cost_settings_sheet.dart';
import '../state/costs_state.dart';
import '../widgets/cost_card_parts.dart';
import '../widgets/month_summary.dart';
import '../widgets/service_row.dart';

/// What the system costs each month, for someone who does not care which vendor is which: the month's total against the
/// budget and one sentence on where it is heading, then one plain row per service that opens its details in place.
class CostsScreen extends ConsumerStatefulWidget {
  const CostsScreen({super.key});

  @override
  ConsumerState<CostsScreen> createState() => _CostsScreenState();
}

class _CostsScreenState extends ConsumerState<CostsScreen> {
  /// The service whose details are open; one at a time.
  CostProvider? _open;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(costsProvider);
    final data = state.value;
    final month = data?.month;

    return SettingsPageFrame(
      title: 'עלויות חודשיות',
      maxWidth: 640,
      notice: data?.offline == true
          ? const AppBanner(message: 'אין חיבור לשרת. מוצגים הנתונים האחרונים שנטענו.', tone: FeedbackTone.warning)
          : null,
      actions: [
        _MonthPill(current: month?.month),
        if (month != null)
          AppIconButton(
            icon: AppIcons.sliders,
            semanticLabel: 'תקציבים',
            onPressed: () => showCostSettingsSheet(context, month),
          ),
      ],
      body: switch (state) {
        AsyncValue(:final value?) => RefreshIndicator(
          onRefresh: ref.read(costsProvider.notifier).refreshFromProviders,
          child: _Body(
            month: value.month,
            open: _open,
            onToggle: (p) => setState(() => _open = _open == p ? null : p),
          ),
        ),
        AsyncValue(:final error?) => _Failed(error: error),
        _ => const _Loading(),
      },
    );
  }
}

/// The page under the bar: the month, then the services.
class _Body extends StatelessWidget {
  const _Body({required this.month, required this.open, required this.onToggle});

  final CostsMonth month;
  final CostProvider? open;
  final ValueChanged<CostProvider> onToggle;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final providers = month.providers;
    void setBudget() => showCostSettingsSheet(context, month);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, Space.xxl),
      children: [
        MonthSummary(month: month, onSetBudget: setBudget),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(Space.xs, Space.xl, Space.xs, Space.sm),
          child: Text('על מה משלמים', style: AppText.labelMedium.copyWith(color: c.textSecondary)),
        ),
        CostCardFrame(
          padding: EdgeInsets.zero,
          gap: 0,
          children: [
            for (var i = 0; i < providers.length; i++)
              ServiceRow(
                provider: providers[i],
                month: month,
                open: open == providers[i].provider,
                onToggle: () => onToggle(providers[i].provider),
                onSetBudget: setBudget,
                showDivider: i < providers.length - 1,
              ),
          ],
        ),
        _Foot(month: month),
      ],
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

/// How fresh the figures are, in one quiet line, and a button to fetch them now.
class _Foot extends ConsumerWidget {
  const _Foot({required this.month});

  final CostsMonth month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final refreshing = ref.watch(costsProvider).value?.refreshing ?? false;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(Space.xs, Space.md, 0, 0),
      child: Row(
        children: [
          Expanded(child: Text(footLine(month), style: AppText.caption.copyWith(color: c.textTertiary))),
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
