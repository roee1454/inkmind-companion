import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/ui.dart';
import '../data/settings_models.dart';
import '../state/settings_state.dart';
import '../widgets/settings_frame.dart';
import '../widgets/submit_mixin.dart';

/// The booking assistant that answers clients on WhatsApp: on or off, and the house rules the studio gives it.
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

class BotForm extends ConsumerStatefulWidget {
  const BotForm({super.key, required this.bot, required this.canEdit});

  final BotSettings bot;
  final bool canEdit;

  @override
  ConsumerState<BotForm> createState() => _BotFormState();
}

class _BotFormState extends ConsumerState<BotForm> with SubmitMixin {
  late bool _enabled = widget.bot.enabled;
  late final _instructions = TextEditingController(
    text: widget.bot.instructions ?? '',
  );

  @override
  void dispose() {
    _instructions.dispose();
    super.dispose();
  }

  BotSettings get _saved => widget.bot;

  bool get _instructionsChanged =>
      _instructions.text.trim() != (_saved.instructions ?? '').trim();
  bool get _dirty => _enabled != _saved.enabled || _instructionsChanged;

  Future<void> _save() => send(
    const {},
    () => ref.read(botProvider.notifier).save({
      if (_enabled != _saved.enabled) 'aiEnabled': _enabled,
      if (_instructionsChanged) 'systemInstructions': _instructions.text.trim(),
    }),
    done: 'הגדרות העוזר נשמרו',
  );

  @override
  Widget build(BuildContext context) {
    final enabled = widget.canEdit && !busy;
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
      ],
    );
  }
}
