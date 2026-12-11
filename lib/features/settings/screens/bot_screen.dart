import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/ui.dart';
import '../data/settings_models.dart';
import '../state/settings_state.dart';
import '../widgets/settings_frame.dart';
import '../widgets/submit_mixin.dart';

/// The booking assistant that answers clients on WhatsApp: on or off, how free it is to improvise, and the house rules
/// the studio gives it.
class BotScreen extends ConsumerWidget {
  const BotScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final admin = ref.watch(settingsViewerProvider).isAdmin;
    return SettingsPageFrame(
      title: 'העוזר החכם',
      body: SectionView<BotSettings>(
        value: ref.watch(botProvider),
        onRetry: ref.read(botProvider.notifier).retry,
        skeleton: const FormSkeleton(fields: 4),
        builder: (context, bot) => BotForm(bot: bot, canEdit: admin),
      ),
    );
  }
}

String _number(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();

class BotForm extends ConsumerStatefulWidget {
  const BotForm({super.key, required this.bot, required this.canEdit});

  final BotSettings bot;
  final bool canEdit;

  @override
  ConsumerState<BotForm> createState() => _BotFormState();
}

class _BotFormState extends ConsumerState<BotForm> with SubmitMixin {
  late bool _enabled = widget.bot.enabled;
  late final _temperature = TextEditingController(text: _number(widget.bot.temperature));
  late final _maxTokens = TextEditingController(text: widget.bot.maxTokens?.toString() ?? '');
  late final _instructions = TextEditingController(text: widget.bot.instructions ?? '');

  @override
  void dispose() {
    _temperature.dispose();
    _maxTokens.dispose();
    _instructions.dispose();
    super.dispose();
  }

  BotSettings get _saved => widget.bot;

  double? get _temperatureValue => double.tryParse(_temperature.text.trim().replaceAll(',', '.'));
  int? get _maxTokensValue => int.tryParse(_maxTokens.text.trim());

  bool get _temperatureChanged => _temperatureValue != null && _temperatureValue != _saved.temperature;
  bool get _tokensChanged => _maxTokens.text.trim().isEmpty ? _saved.maxTokens != null : _maxTokensValue != _saved.maxTokens;
  bool get _instructionsChanged => _instructions.text.trim() != (_saved.instructions ?? '').trim();
  bool get _dirty => _enabled != _saved.enabled || _temperatureChanged || _tokensChanged || _instructionsChanged;

  String? _checkTemperature() {
    final t = _temperatureValue;
    return t == null || t < 0 || t > 2 ? 'נא להזין מספר בין 0 ל-2' : null;
  }

  String? _checkTokens() {
    if (_maxTokens.text.trim().isEmpty) return null;
    final n = _maxTokensValue;
    return n == null || n < 1 || n > 200000 ? 'נא להזין מספר בין 1 ל-200,000, או להשאיר ריק' : null;
  }

  Future<void> _save() => send(
    {'temperature': _checkTemperature(), 'maxTokens': _checkTokens()},
    () => ref.read(botProvider.notifier).save({
      if (_enabled != _saved.enabled) 'aiEnabled': _enabled,
      if (_temperatureChanged) 'temperature': _temperatureValue,
      // Empty means "the system default": the server stores that as null.
      if (_tokensChanged) 'maxTokens': _maxTokensValue,
      if (_instructionsChanged) 'systemInstructions': _instructions.text.trim(),
    }),
    done: 'הגדרות העוזר נשמרו',
  );

  @override
  Widget build(BuildContext context) {
    final enabled = widget.canEdit && !busy;
    final advancedFailed = fieldError('temperature') != null || fieldError('maxTokens') != null;
    return SettingsForm(
      readOnly: !widget.canEdit,
      dirty: _dirty,
      busy: busy,
      onSave: widget.canEdit ? _save : null,
      children: [
        ?errorBanner,
        SwitchRow(
          title: 'העוזר פעיל',
          description: 'כשהוא כבוי, הלקוחות לא מקבלים תשובות אוטומטיות והצוות עונה בעצמו.',
          value: _enabled,
          onChanged: enabled ? (v) => setState(() => _enabled = v) : null,
        ),
        AppTextArea(
          label: 'הנחיות לעוזר',
          hint: 'לדוגמה: תמיד לדבר בלשון רבים, לא להבטיח מחירים לפני ייעוץ.',
          helper: 'כללים נוספים שהעוזר מקבל על הסטודיו שלכם.',
          controller: _instructions,
          maxLength: 20000,
          minLines: 6,
          maxLines: 14,
          enabled: enabled,
          errorText: fieldError('systemInstructions'),
          onChanged: (_) {
            clearError('systemInstructions');
            setState(() {});
          },
        ),
        DisclosureSection(
          title: 'הגדרות מתקדמות',
          summary: 'יצירתיות ואורך תשובה',
          forceOpen: advancedFailed,
          children: [
            AppTextField(
              label: 'יצירתיות',
              helper: 'בין 0 (עונה בדיוק ובעקביות) ל-2 (חופשי יותר ופחות צפוי).',
              controller: _temperature,
              enabled: enabled,
              ltr: true,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              errorText: fieldError('temperature'),
              onChanged: (_) {
                clearError('temperature');
                setState(() {});
              },
            ),
            AppTextField(
              label: 'אורך תשובה מרבי',
              hint: 'ברירת מחדל',
              helper: 'מספר מרבי של "אסימונים" בתשובה אחת. השאירו ריק לברירת המחדל של המערכת.',
              controller: _maxTokens,
              enabled: enabled,
              ltr: true,
              keyboardType: TextInputType.number,
              errorText: fieldError('maxTokens'),
              onChanged: (_) {
                clearError('maxTokens');
                setState(() {});
              },
            ),
          ],
        ),
      ],
    );
  }
}
