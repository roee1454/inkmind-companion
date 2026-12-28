import 'package:inkmind_ui/theme/app_theme.dart';
import 'package:inkmind_ui/ui/ui.dart';
import 'package:material_ui/material_ui.dart';

import '../export/engine_events.dart';
import '../export/export_session.dart';
import '../export/export_step.dart';
import '../widgets/phone_picture.dart';
import '../widgets/step_layout.dart';
import '../widgets/words.dart';

/// The iPhone or the backup is there: which WhatsApp, its password when it has one, and the button that starts.
class ReadyView extends StatefulWidget {
  const ReadyView({super.key, required this.session, required this.step});

  final ExportSession session;
  final ReadyStep step;

  @override
  State<ReadyView> createState() => _ReadyViewState();
}

class _ReadyViewState extends State<ReadyView> {
  final _password = TextEditingController();
  bool _hidden = true;

  /// The start was pressed without a password.
  bool _missing = false;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _start() {
    if (widget.step.source.encrypted && _password.text.isEmpty) return setState(() => _missing = true);
    widget.session.copy(password: _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final step = widget.step, source = step.source, session = widget.session;
    return StepLayout(
      title: switch (source) {
        PhoneSource() => '${source.name} מחובר',
        BackupSource() => 'הגיבוי של ${source.name}',
      },
      words: switch (source) {
        PhoneSource() => 'ההעתקה לוקחת בין עשר דקות לשעה, לפי כמה שיש בטלפון. אפשר להמשיך לעבוד במחשב, רק לא לנתק את הכבל.',
        BackupSource(:final date?) => 'מ־${dayWords(date)}. קריאת השיחות לוקחת כמה דקות.',
        BackupSource() => 'קריאת השיחות לוקחת כמה דקות.',
      },
      actions: [
        AppButton(label: source is PhoneSource ? 'להעתיק את השיחות' : 'להוציא את השיחות', onPressed: _start),
        AppButton(
          label: source is PhoneSource ? 'להשתמש בגיבוי שכבר במחשב' : 'לבחור גיבוי אחר',
          style: AppButtonStyle.tertiary,
          onPressed: session.lookForBackups,
        ),
      ],
      beside: PhonePicture(source is PhoneSource ? PhoneScene.connected : PhoneScene.copied),
      children: [
        // With a password to find, that is all there is to read here.
        if (!source.encrypted) ...[
          const SizedBox(height: Space.md),
          Text(
            'לקובץ נכנסות הודעות הטקסט והשמות מאנשי הקשר. תמונות, הקלטות וקבוצות לא נכנסות.',
            style: AppText.bodyLarge.copyWith(color: context.colors.textSecondary),
          ),
        ],
        if (source.apps.length > 1) ...[const SizedBox(height: Space.xl), _apps(context)],
        if (source.encrypted) ...[const SizedBox(height: Space.xl), ..._passwordField()],
      ],
    );
  }

  Widget _apps(BuildContext context) {
    final apps = widget.step.source.apps;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('מאיזה וואטסאפ?', style: AppText.labelLarge.copyWith(color: context.colors.textPrimary)),
        const SizedBox(height: Space.sm),
        AppSegmentedControl(
          options: [for (final app in apps) app.label],
          fit: true,
          selectedIndex: apps.indexOf(widget.step.app),
          onChanged: (i) => widget.session.chooseApp(apps[i]),
        ),
      ],
    );
  }

  List<Widget> _passwordField() => [
    Text(
      'על הגיבויים של ה־iPhone הזה שמו פעם סיסמה, במחשב. היא לא קוד הנעילה ולא הסיסמה של Apple.',
      style: AppText.bodyMedium.copyWith(color: context.colors.textPrimary),
    ),
    const SizedBox(height: Space.lg),
    AppTextField(
      label: 'סיסמת הגיבוי',
      errorText: _missing
          ? 'כדי להמשיך צריך את הסיסמה'
          : widget.step.wrongPassword
          ? 'הסיסמה לא נכונה. נסו סיסמה אחרת.'
          : null,
      controller: _password,
      obscureText: _hidden,
      ltr: true,
      autofocus: true,
      trailing: AppIconButton(
        icon: _hidden ? AppIcons.eye : AppIcons.eyeOff,
        semanticLabel: _hidden ? 'להראות את הסיסמה' : 'להסתיר את הסיסמה',
        onPressed: () => setState(() => _hidden = !_hidden),
      ),
      onChanged: (_) {
        if (_missing) setState(() => _missing = false);
      },
      onSubmitted: (_) => _start(),
    ),
    const SizedBox(height: Space.lg),
    HelpLine(
      question: 'לא זוכרים את הסיסמה?',
      answer: widget.step.source is PhoneSource
          ? const NumberedSteps([
              'אפשר לבטל אותה ב־iPhone: הגדרות, כללי, העברה או איפוס, איפוס, ואז איפוס כל ההגדרות.',
              'תמונות, אפליקציות והודעות נשארות. סיסמאות של רשתות אלחוטיות וכרטיסים ב־Apple Pay נמחקים, וצריך להוסיף אותם שוב.',
              'אחרי האיפוס נתקו את ה־iPhone וחברו אותו שוב.',
            ])
          : Text(
              'אי אפשר לפתוח את הגיבוי הזה בלי הסיסמה שלו. חברו במקומו את ה־iPhone עצמו.',
              style: AppText.bodyMedium.copyWith(color: context.colors.textSecondary),
            ),
    ),
  ];
}
