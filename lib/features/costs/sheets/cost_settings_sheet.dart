import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/forms/submit_state.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../team/widgets/team_sheet.dart';
import '../../settings/widgets/settings_frame.dart' show SwitchRow;
import '../data/cost_models.dart';
import '../logic/costs_format.dart';
import '../state/costs_state.dart';

Future<void> showCostSettingsSheet(BuildContext context, CostsMonth month) => showTeamSheet<void>(
  context,
  (_) => CostSettingsSheet(current: month.settings, currency: month.currency, rate: month.exchangeRate),
);

/// The monthly ceilings of Claude and WhatsApp, the dollar's rate, and Groq's plan. A ceiling of 0 is none.
class CostSettingsSheet extends ConsumerStatefulWidget {
  const CostSettingsSheet({super.key, required this.current, required this.currency, this.rate});

  final CostSettings current;
  final String currency;

  /// The rate the page used; null when the studio counts in dollars.
  final ExchangeRate? rate;

  @override
  ConsumerState<CostSettingsSheet> createState() => _CostSettingsSheetState();
}

class _CostSettingsSheetState extends ConsumerState<CostSettingsSheet> {
  late int? _claude = widget.current.claudeBudget == 0 ? null : widget.current.claudeBudget;
  late int? _whatsapp = widget.current.whatsappBudget == 0 ? null : widget.current.whatsappBudget;
  late final _rate = TextEditingController(text: _rateText(widget.current.usdRate));
  late bool _rateAuto = widget.current.usdRateAuto;
  late bool _groqPaid = widget.current.groqPaidPlan;
  SubmitState _submit = const SubmitState();

  static String _rateText(double r) => r.toStringAsFixed(4).replaceFirst(RegExp(r'\.?0+$'), '');

  @override
  void dispose() {
    _rate.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final rate = double.tryParse(_rate.text.trim());
    if (rate == null || rate <= 0) {
      return setState(() => _submit = const SubmitState(fieldErrors: {'rate': 'נא להזין שער חיובי, למשל 3.6'}));
    }
    setState(() => _submit = const SubmitState(submitting: true));
    try {
      await ref
          .read(costsProvider.notifier)
          .saveSettings(
            CostSettings(
              claudeBudget: _claude ?? 0,
              whatsappBudget: _whatsapp ?? 0,
              usdRate: rate,
              usdRateAuto: _rateAuto,
              groqPaidPlan: _groqPaid,
            ),
          );
      if (!mounted) return;
      Navigator.of(context).pop();
      AppToast.show(context, 'התקציבים נשמרו');
    } on AppError catch (e) {
      if (mounted) setState(() => _submit = stateAfterFailure(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = _submit.submitting;
    final symbol = currencySymbol(widget.currency);
    final desk = context.onDesk;
    final claude = AppAmountField(
      label: 'תקציב חודשי לבוט',
      helper: 'ריק: בלי תקציב',
      symbol: symbol,
      value: _claude,
      enabled: !busy,
      errorText: _submit.fieldErrors['claudeBudget'],
      onChanged: (v) => _claude = v,
    );
    final whatsapp = AppAmountField(
      label: 'תקציב חודשי להודעות וואטסאפ',
      helper: 'ריק: בלי תקציב',
      symbol: symbol,
      value: _whatsapp,
      enabled: !busy,
      errorText: _submit.fieldErrors['whatsappBudget'],
      onChanged: (v) => _whatsapp = v,
    );
    final daily = SwitchRow(
      title: 'שער דולר יומי',
      description: _rateAuto && widget.rate != null && widget.rate!.source != RateSource.manual
          ? 'השער היציג של בנק ישראל, מתעדכן כל יום. עכשיו: ${desk ? rateNow(widget.rate!, widget.currency) : rateLine(widget.rate!, widget.currency, auto: true)}.'
          : 'השער היציג של בנק ישראל, מתעדכן כל יום. כבוי: הדף משתמש בשער שתכתבו כאן.',
      value: _rateAuto,
      onChanged: busy ? null : (v) => setState(() => _rateAuto = v),
    );
    final rateHelp = _rateAuto
        ? 'משמש רק אם בנק ישראל לא עונה. כמה $symbol הם דולר אחד.'
        : 'כמה $symbol הם דולר אחד. Anthropic מחייבת בדולרים.';
    final rateError = _submit.fieldErrors['rate'] ?? _submit.fieldErrors['usdRate'];
    final rate = AppTextField(
      label: _rateAuto ? 'שער גיבוי' : 'שער הדולר',
      hint: '3.6',
      helper: desk ? null : rateHelp,
      controller: _rate,
      enabled: !busy,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      errorText: rateError,
      trailing: desk ? Text(symbol, style: AppText.bodyMedium.copyWith(color: context.colors.textSecondary)) : null,
      textInputAction: TextInputAction.done,
    );
    final plan = SwitchRow(
      title: 'תמלול הקלטות בתוכנית בתשלום (Groq)',
      description: 'כבוי: התמלול בתוכנית החינמית, והדף מראה את המגבלות שלה במקום מחיר.',
      value: _groqPaid,
      onChanged: busy ? null : (v) => setState(() => _groqPaid = v),
    );
    return TeamSheetFrame(
      title: 'תקציבים',
      subtitle: context.explain('המסך מתריע כשהחודש מתקרב לתקציב או צפוי לעבור אותו.'),
      onClose: () => Navigator.of(context).pop(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.lg,
        children: [
          if (_submit.error != null) AppBanner(message: _submit.error!.message, tone: FeedbackTone.danger),
          if (desk) ...[
            Row(crossAxisAlignment: CrossAxisAlignment.start, spacing: Space.lg, children: [Expanded(child: claude), Expanded(child: whatsapp)]),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionHeader(title: 'מתקדם'),
                daily,
                // The rate belongs to the switch above it, and is as wide as the first of the budgets.
                LayoutBuilder(
                  builder: (context, box) => Padding(padding: EdgeInsetsDirectional.only(end: (box.maxWidth + Space.lg) / 2), child: rate),
                ),
                if (rateError == null)
                  Padding(
                    padding: const EdgeInsets.only(top: Space.xs),
                    child: Text(rateHelp, style: AppText.caption.copyWith(color: busy ? context.colors.textDisabled : context.colors.textSecondary)),
                  ),
                const SizedBox(height: 14),
                Container(height: 1, color: context.colors.borderHair),
                plan,
              ],
            ),
          ] else ...[
            claude,
            whatsapp,
            const SectionHeader(title: 'מתקדם'),
            daily,
            rate,
            plan,
          ],
        ],
      ),
      footer: SheetActions(
        primaryLabel: busy ? 'שומרים…' : 'שמירה',
        loading: desk && busy,
        onPrimary: busy ? null : _save,
        secondaryLabel: 'ביטול',
        onSecondary: busy ? null : () => Navigator.of(context).pop(),
      ),
    );
  }
}
