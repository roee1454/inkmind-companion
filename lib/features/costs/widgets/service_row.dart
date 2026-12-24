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
import 'cost_card_parts.dart';
import 'month_summary.dart' show StatusSentence;

/// Where an Admin key of the Anthropic Console organization is made.
final adminKeysPage = Uri.parse('https://console.anthropic.com/settings/admin-keys');

/// One service in plain words: its name, what it is for, what it cost and one word on how it stands. A tap opens its
/// details in place, under the row.
class ServiceRow extends StatelessWidget {
  const ServiceRow({
    super.key,
    required this.provider,
    required this.month,
    required this.open,
    required this.onToggle,
    required this.onSetBudget,
    this.showDivider = true,
  });

  final ProviderCost provider;
  final CostsMonth month;
  final bool open;
  final VoidCallback onToggle;
  final VoidCallback onSetBudget;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final p = provider;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          expanded: open,
          child: AppListRow(
            title: serviceName(p.provider),
            subtitle: context.explain(serviceWhat(p.provider)),
            leading: BrandTile(
              asset: providerAsset(p.provider),
              label: providerName(p.provider),
              tint: p.provider == CostProvider.claude ? claudeCoral : null,
              size: 40,
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: Space.sm,
              children: [
                _Figure(provider: p, currency: month.currency),
                AppGlyphIcon(open ? AppIcons.chevronUp : AppIcons.chevronDown, size: 20, color: c.iconSecondary),
              ],
            ),
            showDivider: false,
            onTap: onToggle,
          ),
        ),
        AnimatedSize(
          duration: AppMotion.tab,
          curve: AppMotion.curve,
          alignment: AlignmentDirectional.topCenter,
          child: open
              ? Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: context.onPhone ? null : c.bgCanvas,
                    border: context.onPhone ? null : Border(top: BorderSide(color: c.borderDefault)),
                  ),
                  padding: EdgeInsets.fromLTRB(context.groupInset, Space.sm, context.groupInset, Space.lg),
                  child: ServiceDetails(provider: p, month: month, onSetBudget: onSetBudget),
                )
              : const SizedBox(width: double.infinity),
        ),
        if (showDivider) Container(height: 1, color: c.borderDefault),
      ],
    );
  }
}

/// The amount, or "חינם", with the one word under it.
class _Figure extends StatelessWidget {
  const _Figure({required this.provider, required this.currency});

  final ProviderCost provider;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final p = provider;
    final caption = serviceCaption(p, currency: currency);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: Space.xxs,
      children: [
        if (isFree(p))
          Text('חינם', style: AppText.labelLarge.copyWith(color: c.textSuccess))
        else if (p.hasFigures)
          AmountDisplay(p.amount, size: AmountSize.small, symbol: currencySymbol(currency)),
        // "חינם" needs no second word for it on a phone.
        if (caption != null && !(context.onPhone && isFree(p))) Text(caption.$1, style: (context.onPhone ? AppText.meta : AppText.caption).copyWith(color: toneColor(context, caption.$2))),
      ],
    );
  }
}

Color toneColor(BuildContext context, CostTone tone) => switch (tone) {
  CostTone.quiet => context.colors.textTertiary,
  CostTone.ok => context.colors.textSuccess,
  CostTone.warn => DataColors.caption(context, UsageTone.warn),
  CostTone.over => context.colors.textDanger,
};

/// What a service's amount is made of, in plain words, and what can be done about it.
class ServiceDetails extends ConsumerWidget {
  const ServiceDetails({super.key, required this.provider, required this.month, required this.onSetBudget});

  final ProviderCost provider;
  final CostsMonth month;
  final VoidCallback onSetBudget;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final p = provider;
    final cur = month.currency;
    final biller = Text(serviceBiller(p.provider), style: context.meta.copyWith(color: c.textTertiary));

    if (p.status == ProviderStatus.notConfigured) {
      return _Column(children: [AppBanner(message: notConnectedText(p.provider)), ..._connect(context, ref), biller]);
    }
    if (p.status == ProviderStatus.pending) {
      return _Column(children: [const AppBanner(message: nothingFetchedYet), biller]);
    }

    final budgetLine = serviceBudgetLine(p, running: month.running, currency: cur);
    final today = todayAllowance(p);

    return _Column(
      children: [
        if (p.status == ProviderStatus.failed) ...[
          AppBanner(
            message: fetchFailedText(p),
            tone: FeedbackTone.danger,
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppButton(
              label: 'ניסיון חוזר',
              icon: AppIcons.refresh,
              style: AppButtonStyle.secondary,
              size: AppButtonSize.small,
              onPressed: () => ref.read(costsProvider.notifier).refreshFromProviders(),
            ),
          ),
        ],
        if (p.hasFigures) ...[
          ?(budgetLine == null ? null : StatusSentence(text: budgetLine.$1, tone: budgetLine.$2)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final l in billLines(p))
                CostLineRow(
                  label: plainLineLabel(l),
                  detail: billDetail(p, l),
                  amount: l.amount!,
                  currency: cur,
                ),
              if (today != null) KeyValueRow(label: 'היום', value: freeUseLine(today)),
              for (final a in tightAllowances(p))
                KeyValueRow(
                  label: a.label,
                  valueWidget: Text(
                    allowanceValue(a),
                    style: AppText.labelLarge.copyWith(color: toneColor(context, a.state == AllowanceState.over ? CostTone.over : CostTone.warn)),
                  ),
                ),
              if (p.budget != null) KeyValueRow(label: 'תקציב חודשי', value: money(p.budget!, currency: cur)),
              if (p.budget != null && month.running) KeyValueRow(label: 'צפי לסוף החודש', value: money(p.forecast, currency: cur)),
            ],
          ),
          if (p.provider == CostProvider.groq)
            Text(
              groqEstimate,
              style: context.meta.copyWith(color: c.textTertiary),
            ),
          if (p.provider != CostProvider.groq)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppButton(
                label: p.budget == null ? 'הגדרת תקציב' : 'שינוי התקציב',
                style: AppButtonStyle.tertiary,
                size: AppButtonSize.small,
                onPressed: onSetBudget,
              ),
            ),
        ],
        biller,
      ],
    );
  }

  List<Widget> _connect(BuildContext context, WidgetRef ref) => switch (provider.provider) {
    CostProvider.claude => [
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: AppButton(
          label: 'איך יוצרים מפתח Admin',
          style: AppButtonStyle.secondary,
          size: AppButtonSize.small,
          icon: AppIcons.link,
          onPressed: () => ref.read(urlOpenerProvider).open(adminKeysPage),
        ),
      ),
    ],
    CostProvider.whatsapp => [
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: AppButton(
          label: 'הגדרות וואטסאפ',
          style: AppButtonStyle.secondary,
          size: AppButtonSize.small,
          onPressed: () => context.push(SettingsPaths.whatsapp),
        ),
      ),
    ],
    CostProvider.groq => const [],
  };
}

class _Column extends StatelessWidget {
  const _Column({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: Space.md, children: children);
}
