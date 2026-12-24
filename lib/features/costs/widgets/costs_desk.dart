import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/session_controller.dart' show isAdminProvider;
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../settings/widgets/settings_frame.dart';
import '../data/cost_models.dart';
import '../logic/costs_format.dart';
import '../sheets/cost_settings_sheet.dart';
import '../state/costs_state.dart';
import 'budget_bar.dart';
import 'month_pill.dart';
import 'month_summary.dart' show StatusSentence;
import 'service_line.dart';

/// The monthly costs on a computer: what the month came to, where it is heading and its budget as one bar, then a line for
/// each service.
class CostsDesk extends ConsumerWidget {
  const CostsDesk({super.key, required this.open, required this.onToggle});

  /// The service whose details are open.
  final CostProvider? open;
  final ValueChanged<CostProvider> onToggle;

  static const _title = 'עלויות חודשיות';

  /// Under this width of the window the name and both controls do not stand on one line.
  static const double _stacked = 1100;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(isAdminProvider)) {
      return const SettingsPageFrame(
        title: _title,
        fill: true,
        body: Center(
          child: SingleChildScrollView(
            child: AppEmptyState(icon: AppIcons.lock, title: 'העמוד הזה לבעלים ולמנהלים', description: 'העלויות והתקציבים מוצגים לבעלים ולמנהלים בלבד.'),
          ),
        ),
      );
    }
    final state = ref.watch(costsProvider);
    final costs = ref.read(costsProvider.notifier);
    final data = state.value;
    final width = MediaQuery.sizeOf(context).width;
    final setBudget = data == null || data.opening != null ? null : () => showCostSettingsSheet(context, data.month);
    return SettingsPageFrame(
      title: _title,
      fill: true,
      actions: [
        if (width < Breakpoints.wide)
          AppIconButton(icon: AppIcons.sliders, semanticLabel: _budgets, onPressed: setBudget)
        else
          AppButton(label: _budgets, icon: AppIcons.sliders, style: AppButtonStyle.secondary, size: AppButtonSize.small, onPressed: setBudget),
        if (width >= _stacked) const MonthPill(),
      ],
      below: width < _stacked ? const Align(alignment: AlignmentDirectional.centerStart, child: MonthPill()) : null,
      body: switch (state) {
        AsyncValue(:final value?) => SettingsForm(
          onRefresh: costs.refreshFromProviders,
          children: [
            if (value.offline) const AppBanner(message: offlineNotice, tone: FeedbackTone.warning),
            // Another month is on its way: the figures of this one stay, dimmed, so the page does not jump.
            for (final part in [
              _Summary(month: value.month, onSetBudget: setBudget),
              SettingsGroup(
                title: servicesTitle,
                margin: EdgeInsets.zero,
                children: [
                  for (final p in value.month.providers)
                    ServiceLine(
                      key: ValueKey(p.provider),
                      provider: p,
                      month: value.month,
                      open: open == p.provider,
                      onToggle: () => onToggle(p.provider),
                      onSetBudget: () => setBudget?.call(),
                    ),
                ],
              ),
              _Foot(state: value),
            ])
              AnimatedOpacity(opacity: value.opening == null ? 1 : 0.45, duration: AppMotion.tab, curve: AppMotion.curve, child: part),
          ],
        ),
        AsyncValue(:final error?) => Center(
          child: SingleChildScrollView(
            child: AppEmptyState(
              icon: AppIcons.receipt,
              title: loadFailedTitle,
              description: loadFailedText(error),
              actionLabel: 'ניסיון חוזר',
              onAction: costs.retry,
            ),
          ),
        ),
        _ => const _Loading(),
      },
    );
  }

  static const _budgets = 'תקציבים';
}

/// The month at a glance: what it cost so far, one sentence on where it is heading, and the bar that shows both.
class _Summary extends StatelessWidget {
  const _Summary({required this.month, required this.onSetBudget});

  final CostsMonth month;
  final VoidCallback? onSetBudget;

  @override
  Widget build(BuildContext context) {
    final m = month;
    final status = monthStatus(m);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(periodTitle(m), style: AppText.bodyMedium.copyWith(fontSize: 15, height: 1.4, color: context.colors.textSecondary)),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FittedBox(fit: BoxFit.scaleDown, child: CostAmount(m.total.amount, currency: m.currency, large: true)),
        ),
        if (status != null)
          Padding(
            padding: const EdgeInsets.only(top: Space.xs),
            child: StatusSentence(text: status.$1, tone: status.$2),
          ),
        if ((m.total.budget ?? 0) > 0)
          Padding(padding: const EdgeInsets.only(top: 20), child: MonthBar(month: m))
        else
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Padding(
              padding: const EdgeInsets.only(top: 14),
              child: AppButton(label: 'הגדרת תקציב', style: AppButtonStyle.secondary, size: AppButtonSize.small, onPressed: onSetBudget),
            ),
          ),
      ],
    );
  }
}

/// How fresh the figures are, and a button to fetch them now.
class _Foot extends ConsumerWidget {
  const _Foot({required this.state});

  final CostsState state;

  static const double _narrow = 480;

  /// The rate is one thing to read: a line breaks before it and not inside it.
  static String _text(CostsMonth month) => footLine(month).replaceFirstMapped(RegExp(r'דולר = .*'), (m) => m[0]!.replaceAll(' ', '\u00A0'));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final words = Text(_text(state.month), style: AppText.bodySmall.copyWith(fontSize: 13, height: 18 / 13, color: c.textTertiary));
    final button = AppButton(
      label: state.refreshing ? 'מושכים…' : refreshNow,
      icon: AppIcons.refresh,
      style: AppButtonStyle.tertiary,
      size: AppButtonSize.small,
      loading: state.refreshing,
      onPressed: state.opening != null ? null : ref.read(costsProvider.notifier).refreshFromProviders,
    );
    // The button's own padding, given back so that its words stand on the page's edge.
    Widget flush(double shift) => Transform.translate(offset: Offset(state.refreshing ? 0 : (Directionality.of(context) == TextDirection.rtl ? shift : -shift), 0), child: button);
    return Container(
      padding: const EdgeInsets.only(top: Space.md),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: c.borderHair))),
      child: LayoutBuilder(
        builder: (context, box) => box.maxWidth < _narrow
            ? Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: Space.xs, children: [words, flush(14)])
            : Row(spacing: Space.lg, children: [Expanded(child: words), flush(-14)]),
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => SettingsForm(
    children: [
      const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: Space.xs),
          AppSkeleton(width: 110, height: 14),
          SizedBox(height: 10),
          AppSkeleton(width: 150, height: 46, radius: 12),
          SizedBox(height: 10),
          FractionallySizedBox(widthFactor: 0.67, child: AppSkeleton(height: 15)),
          SizedBox(height: 42),
          AppSkeleton(height: 14, radius: 5),
          SizedBox(height: Space.xl),
        ],
      ),
      SettingsGroup(
        title: servicesTitle,
        margin: EdgeInsets.zero,
        children: [
          for (final (name, what, budget) in const [(100.0, 80.0, true), (114.0, 90.0, true), (128.0, 100.0, false)])
            SettingsLineSkeleton(
              mark: const AppSkeleton(width: 44, height: 44, radius: Radii.md),
              titleWidth: name,
              note: what,
              end: Row(
                spacing: 66,
                children: [
                  if (budget && MediaQuery.sizeOf(context).width >= 1440) const AppSkeleton(width: 190, height: 8, radius: 4),
                  const AppSkeleton(width: 56, height: 18),
                ],
              ),
            ),
        ],
      ),
    ],
  );
}
