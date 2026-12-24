import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/platform/url_opener.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../settings/settings_paths.dart';
import '../data/cost_models.dart';
import '../logic/costs_format.dart';
import '../state/costs_state.dart';
import 'budget_bar.dart';
import 'cost_card_parts.dart';
import 'month_summary.dart' show StatusSentence;
import 'service_row.dart' show adminKeysPage;

/// Between the service's mark and its words, and between the columns of a line.
const double _gap = 14;
const double _mark = 44;
const double _arrow = 18;

/// The words under and beside a name.
TextStyle _small(Color color) => AppText.bodySmall.copyWith(fontSize: 13, height: 18 / 13, color: color);

/// One service on a computer: its name, a small bar of its own against its budget with a few words on how it stands, and
/// what it cost. A click opens its details in place. In a narrow card the bar goes under the name.
class ServiceLine extends StatelessWidget {
  const ServiceLine({super.key, required this.provider, required this.month, required this.open, required this.onToggle, required this.onSetBudget});

  final ProviderCost provider;
  final CostsMonth month;
  final bool open;
  final VoidCallback onToggle;
  final VoidCallback onSetBudget;

  /// Under this width the four columns do not stand side by side.
  static const double _narrow = 580;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final narrow = box.maxWidth < _narrow;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            expanded: open,
            child: Pressable(
              onTap: onToggle,
              borderRadius: Radii.sm,
              motion: PressMotion.none,
              hoverTint: false,
              builder: (_, _) => HoverLit(builder: (context, lit) => _head(context, lit: lit, narrow: narrow, wide: box.maxWidth >= 680)),
            ),
          ),
          AnimatedSize(
            duration: AppMotion.tab,
            curve: AppMotion.curve,
            alignment: AlignmentDirectional.topCenter,
            child: open
                ? Padding(
                    padding: EdgeInsetsDirectional.only(start: _mark + _gap, end: narrow ? 0 : _arrow + _gap, bottom: 22),
                    child: _Details(provider: provider, month: month, onSetBudget: onSetBudget),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      );
    },
  );

  Widget _head(BuildContext context, {required bool lit, required bool narrow, required bool wide}) {
    final c = context.colors;
    final p = provider;
    final cur = month.currency;
    final budget = p.budget;
    // Open, the sentence about the budget says it in full.
    final note = open && budget != null && p.status == ProviderStatus.ok ? null : serviceNote(p, running: month.running, currency: cur);
    final middle = [
      if (p.hasFigures && budget != null) BudgetBar(spent: p.amount, budget: budget, label: '${money(p.amount, currency: cur)} מתוך ${money(budget, currency: cur)}'),
      if (note != null)
        Text(
          note.$1,
          style: _small(switch (note.$2) {
            CostTone.over => c.textDanger,
            CostTone.warn => c.textWarning,
            CostTone.ok || CostTone.quiet => c.textSecondary,
          }).copyWith(fontWeight: note.$2 == CostTone.quiet ? null : FontWeight.w600),
        ),
    ];
    final amount = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (p.hasFigures)
          FittedBox(
            fit: BoxFit.scaleDown,
            child: isFree(p)
                ? Text(_free, style: AppText.labelLarge.copyWith(color: c.textSuccess))
                : CostAmount(p.amount, currency: cur),
          ),
        if (p.hasFigures && budget != null && !open)
          FittedBox(fit: BoxFit.scaleDown, child: ExcludeSemantics(child: Text('מתוך ${money(budget, currency: cur)}', style: _small(c.textSecondary)))),
      ],
    );
    final row = Row(
      spacing: _gap,
      children: [
        BrandMark(provider: p.provider, connected: p.status != ProviderStatus.notConfigured),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(serviceName(p.provider), style: AppText.labelLarge.copyWith(color: lit ? c.textLink : c.textPrimary, height: 1.375)),
              Text(serviceWhat(p.provider), style: _small(c.textSecondary)),
            ],
          ),
        ),
        if (!narrow)
          SizedBox(
            width: wide ? 250 : 190,
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 7, children: middle),
          ),
        narrow ? ConstrainedBox(constraints: const BoxConstraints(maxWidth: 108), child: amount) : SizedBox(width: 108, child: amount),
        AppGlyphIcon(open ? AppIcons.chevronUp : AppIcons.chevronDown, size: _arrow, color: c.iconSecondary),
      ],
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 76),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: narrow ? 14 : 10),
        child: !narrow || middle.isEmpty
            ? row
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  row,
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: _mark + _gap, top: 10),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 7, children: middle),
                  ),
                ],
              ),
      ),
    );
  }
}

const _free = 'חינם';

/// The service's own mark; without its colours while it is not connected.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, required this.provider, required this.connected});

  final CostProvider provider;
  final bool connected;

  static const _grey = ColorFilter.matrix([0.21, 0.72, 0.07, 0, 0, 0.21, 0.72, 0.07, 0, 0, 0.21, 0.72, 0.07, 0, 0, 0, 0, 0, 0.6, 0]);

  @override
  Widget build(BuildContext context) {
    final tile = BrandTile(asset: providerAsset(provider), label: providerName(provider), tint: provider == CostProvider.claude ? claudeCoral : null, size: _mark);
    return connected ? tile : ColorFiltered(colorFilter: _grey, child: tile);
  }
}

/// A cost with its currency smaller and quieter beside it; [large] for the month's total.
class CostAmount extends StatelessWidget {
  const CostAmount(this.value, {super.key, required this.currency, this.large = false});

  final int value;
  final String currency;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      spacing: large ? Space.sm : Space.xs,
      children: [
        Text(
          formatAmount(value),
          textDirection: TextDirection.ltr,
          style: (large ? AppText.displayLarge.copyWith(fontSize: 52, height: 1.15) : AppText.amountPresetNumber).copyWith(color: c.textPrimary),
        ),
        Text(currencySymbol(currency), style: AppText.bodyMedium.copyWith(fontSize: large ? 24 : 15, height: 1.2, color: large ? c.textSecondary : c.textPrimary)),
      ],
    );
  }
}

/// What a service's amount is made of, in plain words, and what can be done about it.
class _Details extends ConsumerWidget {
  const _Details({required this.provider, required this.month, required this.onSetBudget});

  final ProviderCost provider;
  final CostsMonth month;
  final VoidCallback onSetBudget;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final p = provider;
    final cur = month.currency;
    final groq = p.provider == CostProvider.groq;
    final budget = p.budget;
    final budgetLine = serviceBudgetLine(p, running: month.running, currency: cur);
    final today = todayAllowance(p);
    final value = AppText.labelLarge.copyWith(fontSize: 15, height: 1.375, color: c.textPrimary);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (p.status == ProviderStatus.notConfigured)
          ..._notConnected(context, ref)
        else if (p.status == ProviderStatus.pending)
          const _Paragraph(nothingFetchedYet)
        else if (p.status == ProviderStatus.failed)
          _FetchFailed(provider: p),
        if (p.hasFigures) ...[
          if (budgetLine != null)
            Padding(
              padding: const EdgeInsets.only(top: Space.xxs, bottom: Space.sm),
              child: StatusSentence(text: budgetLine.$1, tone: budgetLine.$2),
            ),
          for (final (i, line) in [
            for (final l in billLines(p))
              _BillLine(
                name: plainLineLabel(l),
                detail: billDetail(p, l),
                value: l.amount == 0 ? Text(_free, style: value.copyWith(color: c.textSuccess)) : Text(money(l.amount!, currency: cur), style: value),
              ),
            if (today != null) _BillLine(name: 'היום', value: Text(freeUseLine(today), style: today.state == AllowanceState.over ? value.copyWith(color: c.textDanger) : value)),
            for (final a in tightAllowances(p))
              _BillLine(
                name: a.label,
                value: Text(allowanceValue(a), style: value.copyWith(color: a.state == AllowanceState.over ? c.textDanger : c.textWarning)),
              ),
            if (!groq)
              _BillLine(
                name: 'תקציב חודשי',
                value: Wrap(
                  alignment: WrapAlignment.end,
                  spacing: _gap,
                  children: [
                    if (budget != null) Text(money(budget, currency: cur), style: value),
                    AppLinkText(
                      budget == null ? 'הגדרת תקציב' : 'שינוי',
                      semanticLabel: budget == null ? null : 'שינוי התקציב',
                      style: value,
                      onTap: onSetBudget,
                    ),
                  ],
                ),
              ),
            if (budget != null && month.running) _BillLine(name: 'צפי לסוף החודש', value: Text(money(p.forecast, currency: cur), style: value)),
          ].indexed) ...[
            if (i > 0) Container(height: 1, color: c.borderHair),
            line,
          ],
        ],
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Text('${groq && p.hasFigures ? '$groqEstimate ' : ''}${serviceBiller(p.provider)}.', style: _small(c.textTertiary)),
        ),
      ],
    );
  }

  List<Widget> _notConnected(BuildContext context, WidgetRef ref) => [
    _Paragraph(notConnectedText(provider.provider), strong: adminKeyVariable),
    if (provider.provider != CostProvider.groq)
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: provider.provider == CostProvider.claude
              ? AppButton(
                  label: 'איך יוצרים מפתח Admin',
                  icon: AppIcons.link,
                  style: AppButtonStyle.secondary,
                  size: AppButtonSize.small,
                  onPressed: () => ref.read(urlOpenerProvider).open(adminKeysPage),
                )
              : AppButton(
                  label: 'הגדרות וואטסאפ',
                  style: AppButtonStyle.secondary,
                  size: AppButtonSize.small,
                  onPressed: () => context.go(SettingsPaths.whatsapp),
                ),
        ),
      ),
  ];
}

/// A sentence that stands instead of the figures; [strong] is a word in it to copy as it is.
class _Paragraph extends StatelessWidget {
  const _Paragraph(this.text, {this.strong = ''});

  final String text;
  final String strong;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final at = strong.isEmpty ? -1 : text.indexOf(strong);
    return Padding(
      padding: const EdgeInsets.only(bottom: _gap),
      child: Text.rich(
        at < 0
            ? TextSpan(text: text)
            : TextSpan(
                children: [
                  TextSpan(text: text.substring(0, at)),
                  TextSpan(text: strong, style: TextStyle(fontWeight: FontWeight.w600, color: c.textPrimary)),
                  TextSpan(text: text.substring(at + strong.length)),
                ],
              ),
        style: AppText.bodyMedium.copyWith(fontSize: 15, color: c.textSecondary),
      ),
    );
  }
}

/// One line of a service's bill: what it is, a quiet second line, and its amount or a fact at the end.
class _BillLine extends StatelessWidget {
  const _BillLine({required this.name, this.detail, required this.value});

  final String name;
  final String? detail;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: LayoutBuilder(
          builder: (context, box) => Row(
            spacing: Space.lg,
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: AppText.bodyMedium.copyWith(fontSize: 15, height: 1.4, color: c.textSecondary)),
                    if (detail != null) Text(detail!, style: _small(c.textTertiary)),
                  ],
                ),
              ),
              // A long fact in a narrow card wraps, and the name keeps the rest.
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: box.maxWidth * 0.62),
                child: DefaultTextStyle.merge(textAlign: TextAlign.end, child: value),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Why the last fetch failed, with a way to try again.
class _FetchFailed extends ConsumerWidget {
  const _FetchFailed({required this.provider});

  final ProviderCost provider;

  /// Under this width the button goes below the words.
  static const double _narrow = 420;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final state = ref.watch(costsProvider).value;
    final busy = state?.refreshing ?? false;
    final words = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        Padding(padding: const EdgeInsets.only(top: 1), child: AppGlyphIcon(AppIcons.alertCircle, size: 20, color: c.textDanger)),
        Expanded(child: Text(fetchFailedText(provider), style: AppText.bodyMedium.copyWith(fontSize: 15, color: c.textDanger))),
      ],
    );
    final again = AppButton(
      label: busy ? 'מושכים…' : 'ניסיון חוזר',
      icon: AppIcons.refresh,
      style: AppButtonStyle.secondary,
      size: AppButtonSize.small,
      loading: busy,
      onPressed: state?.opening != null ? null : ref.read(costsProvider.notifier).refreshFromProviders,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: LayoutBuilder(
        builder: (context, box) => box.maxWidth < _narrow
            ? Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 10, children: [words, again])
            : Row(spacing: Space.lg, children: [Expanded(child: words), again]),
      ),
    );
  }
}
