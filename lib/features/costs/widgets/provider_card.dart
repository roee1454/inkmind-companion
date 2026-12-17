import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/platform/url_opener.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../settings/settings_paths.dart';
import '../data/cost_models.dart';
import '../state/costs_state.dart';
import 'cost_card_parts.dart';

/// Where an Admin key of the Anthropic Console organization is made.
final _adminKeysPage = Uri.parse('https://console.anthropic.com/settings/admin-keys');

/// One service's month: what it cost, against what, by category; or why there is nothing to show.
class ProviderCard extends ConsumerWidget {
  const ProviderCard({super.key, required this.provider, required this.month, required this.now});

  final ProviderCost provider;
  final CostsMonth month;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = provider;
    final header = ProviderHeader(provider: p, now: now);
    if (p.status == ProviderStatus.notConfigured) return CostCardFrame(children: [header, ..._notConnected(context, ref)]);
    if (p.status == ProviderStatus.pending) {
      return CostCardFrame(
        children: [header, const AppBanner(message: 'הנתונים עוד לא נמשכו. הם יופיעו כאן אחרי המשיכה הראשונה.')],
      );
    }
    if (!p.hasFigures) {
      return CostCardFrame(children: [header, AppBanner(message: p.errorMessage ?? 'המשיכה נכשלה.', tone: FeedbackTone.danger), _retry(ref)]);
    }

    final figures = <Widget>[
      CostAmount(amount: p.amount, currency: month.currency, caption: _amountCaption(p)),
      if (p.budget != null) BudgetMeter(provider: p, running: month.running, currency: month.currency),
      for (final a in p.allowances) AllowanceMeter(allowance: a, now: now),
      if (p.lines.isNotEmpty)
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [for (final l in p.lines) CostLineRow(line: l, currency: month.currency)],
        ),
    ];
    return CostCardFrame(
      children: [
        header,
        if (p.status == ProviderStatus.failed) ...[
          AppBanner(message: '${p.errorMessage ?? 'המשיכה האחרונה נכשלה.'} מוצגים הנתונים האחרונים שנמשכו.', tone: FeedbackTone.danger),
          _retry(ref),
        ],
        if (p.status == ProviderStatus.failed)
          Opacity(opacity: 0.6, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: Space.lg, children: figures))
        else
          ...figures,
        if (p.provider == CostProvider.groq)
          const AppBanner(message: 'ל-Groq אין נתוני חיוב. המספרים מחושבים מאורך ההודעות הקוליות שתומללו.', tone: FeedbackTone.neutral),
        if (p.provider == CostProvider.whatsapp)
          Text(
            'Meta מעדכנת את העלויות באיחור של עד שעה, והן הערכה עד החשבונית.',
            style: AppText.caption.copyWith(color: context.colors.textTertiary),
          ),
      ],
    );
  }

  String _amountCaption(ProviderCost p) {
    if (p.provider == CostProvider.groq && p.amount == 0 && p.allowances.isNotEmpty) return 'בתוכנית החינמית';
    return month.running ? 'החודש עד היום' : 'בחודש הזה';
  }

  Widget _retry(WidgetRef ref) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: AppButton(
      label: 'ניסיון חוזר',
      icon: AppIcons.refresh,
      style: AppButtonStyle.secondary,
      size: AppButtonSize.small,
      onPressed: () => ref.read(costsProvider.notifier).refreshFromProviders(),
    ),
  );

  List<Widget> _notConnected(BuildContext context, WidgetRef ref) => switch (provider.provider) {
    CostProvider.claude => [
      const AppBanner(
        message: 'כדי לראות את עלויות Claude צריך מפתח Admin של הארגון ב-Anthropic Console. את המפתח שומרים בשרת, במשתנה ANTHROPIC_ADMIN_KEY.',
        tone: FeedbackTone.info,
      ),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: AppButton(
          label: 'איך יוצרים מפתח Admin',
          style: AppButtonStyle.secondary,
          size: AppButtonSize.small,
          icon: AppIcons.link,
          onPressed: () => ref.read(urlOpenerProvider).open(_adminKeysPage),
        ),
      ),
    ],
    CostProvider.whatsapp => [
      const AppBanner(message: 'WhatsApp לא מחובר, אז אין עלויות להציג.', tone: FeedbackTone.info),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: AppButton(
          label: 'הגדרות WhatsApp',
          style: AppButtonStyle.secondary,
          size: AppButtonSize.small,
          onPressed: () => context.push(SettingsPaths.whatsapp),
        ),
      ),
    ],
    CostProvider.groq => [
      const AppBanner(message: 'תמלול ההודעות הקוליות לא פעיל בשרת (אין מפתח Groq), אז אין שימוש להציג.', tone: FeedbackTone.info),
    ],
  };
}
