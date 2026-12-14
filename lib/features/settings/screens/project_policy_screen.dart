import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/settings_models.dart';
import '../state/settings_state.dart';
import '../widgets/settings_frame.dart';
import '../widgets/submit_mixin.dart';
import 'policy_screen.dart' show linkCheck;

/// How the studio runs a project: touch-ups, where the deposit goes, how long healing takes and when a quiet client
/// counts as lost. A choice left open means the server's default; only the touch-up rule has none (staff decide each time).
class ProjectPolicyScreen extends ConsumerWidget {
  const ProjectPolicyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final admin = ref.watch(settingsViewerProvider).isAdmin;
    return SettingsPageFrame(
      title: 'מדיניות פרויקטים',
      body: SectionView<ProjectPolicy>(
        value: ref.watch(projectPolicyProvider),
        onRetry: ref.read(projectPolicyProvider.notifier).retry,
        skeleton: const FormSkeleton(fields: 5),
        builder: (context, policy) =>
            ProjectPolicyForm(policy: policy, canEdit: admin),
      ),
    );
  }
}

/// A number the studio may leave open.
class _Count {
  const _Count(
    this.key,
    this.label,
    this.helper,
    this.unit,
    this.fallback,
    this.max,
    this.read,
  );

  final String key;
  final String label;
  final String helper;
  final String unit;
  final int fallback;
  final int max;
  final int? Function(ProjectPolicy) read;
}

final _counts = [
  _Count(
    'healingPeriodDays',
    'תקופת החלמה',
    'כמה זמן לוקח לקעקוע להחלים, לפני שבודקים מה שלום הלקוח.',
    'ימים',
    21,
    365,
    (p) => p.healingPeriodDays,
  ),
  _Count(
    'consultationFollowupDays',
    'מעקב אחרי ייעוץ',
    'אחרי כמה ימים חוזרים ללקוח שהיה בייעוץ ולא קבע תור.',
    'ימים',
    3,
    365,
    (p) => p.consultationFollowupDays,
  ),
  _Count(
    'consultationLostAfterDays',
    'ייעוץ שנעלם',
    'אחרי כמה ימים בלי תשובה, לקוח אחרי ייעוץ נחשב אבוד.',
    'ימים',
    30,
    365,
    (p) => p.consultationLostAfterDays,
  ),
  _Count(
    'inquiryLostAfterDays',
    'פנייה שנעלמה',
    'אחרי כמה ימים בלי תשובה, פנייה חדשה נחשבת אבודה.',
    'ימים',
    7,
    365,
    (p) => p.inquiryLostAfterDays,
  ),
  _Count(
    'dormantAfterMonths',
    'לקוח רדום',
    'אחרי כמה חודשים בלי פרויקט חדש, לקוח נחשב רדום.',
    'חודשים',
    12,
    120,
    (p) => p.dormantAfterMonths,
  ),
];

const _undecided = Object();

class ProjectPolicyForm extends ConsumerStatefulWidget {
  const ProjectPolicyForm({
    super.key,
    required this.policy,
    required this.canEdit,
  });

  final ProjectPolicy policy;
  final bool canEdit;

  @override
  ConsumerState<ProjectPolicyForm> createState() => _ProjectPolicyFormState();
}

class _ProjectPolicyFormState extends ConsumerState<ProjectPolicyForm>
    with SubmitMixin {
  late TouchUpPolicy? _touchUp = widget.policy.touchUpPolicy;
  late DepositApplication? _application = widget.policy.depositApplication;
  late DepositPerSession? _perSession = widget.policy.depositPerSession;
  late PostProjectFeedback? _feedback = widget.policy.postProjectFeedback;
  late final _touchUpDays = TextEditingController(
    text: widget.policy.touchUpFreeDays?.toString() ?? '',
  );
  late final _easyLink = TextEditingController(
    text: widget.policy.easyReviewLink ?? '',
  );
  late final Map<String, TextEditingController> _numbers = {
    for (final n in _counts)
      n.key: TextEditingController(
        text: n.read(widget.policy)?.toString() ?? '',
      ),
  };

  @override
  void dispose() {
    _touchUpDays.dispose();
    _easyLink.dispose();
    for (final c in _numbers.values) {
      c.dispose();
    }
    super.dispose();
  }

  ProjectPolicy get _saved => widget.policy;

  int? _int(TextEditingController c) => int.tryParse(c.text.trim());

  /// What differs from what the server holds; a cleared field is a null (back to the default).
  Map<String, Object?> get _changes => {
    if (_touchUp != _saved.touchUpPolicy) 'touchUpPolicy': _touchUp?.wire,
    if (_touchUp == TouchUpPolicy.freeWithinDays &&
        _int(_touchUpDays) != _saved.touchUpFreeDays)
      'touchUpFreeDays': _int(_touchUpDays),
    if (_application != _saved.depositApplication)
      'depositApplication': _application?.wire,
    if (_perSession != _saved.depositPerSession)
      'depositPerSession': _perSession?.wire,
    for (final n in _counts)
      if (_int(_numbers[n.key]!) != n.read(_saved))
        n.key: _int(_numbers[n.key]!),
    if (_feedback != _saved.postProjectFeedback)
      'postProjectFeedback': _feedback?.wire,
    if ((_easyLink.text.trim().isEmpty ? null : _easyLink.text.trim()) !=
        _saved.easyReviewLink)
      'easyReviewLink': _easyLink.text.trim().isEmpty
          ? null
          : _easyLink.text.trim(),
  };

  String? _checkNumber(TextEditingController c, int max) {
    final text = c.text.trim();
    if (text.isEmpty) return null;
    final n = int.tryParse(text);
    return n == null || n < 1 || n > max
        ? 'נא להזין מספר בין 1 ל-$max, או להשאיר ריק'
        : null;
  }

  Future<void> _save() => send(
    {
      if (_touchUp == TouchUpPolicy.freeWithinDays)
        'touchUpFreeDays': _touchUpDays.text.trim().isEmpty
            ? 'נא להזין עד כמה ימים התיקון חינם'
            : _checkNumber(_touchUpDays, 365),
      for (final n in _counts) n.key: _checkNumber(_numbers[n.key]!, n.max),
      'easyReviewLink': linkCheck(_easyLink.text),
    },
    () => ref.read(projectPolicyProvider.notifier).save(_changes),
    done: 'המדיניות נשמרה',
    codeFields: const {'touch_up_days_required': 'touchUpFreeDays'},
  );

  /// A choice with an "undecided" entry on top (null), as a field.
  Widget _choice<T extends Enum>({
    required String label,
    required String title,
    required String undecidedLabel,
    required List<T> values,
    required String Function(T) labelOf,
    required T? value,
    required ValueChanged<T?> onChanged,
    String? helper,
  }) => ChoiceField<Object>(
    label: label,
    title: title,
    helper: helper,
    enabled: widget.canEdit && !busy,
    value: value ?? _undecided,
    options: [
      AppOption<Object>(_undecided, undecidedLabel),
      for (final v in values) AppOption<Object>(v, labelOf(v)),
    ],
    onChanged: (v) =>
        setState(() => onChanged(identical(v, _undecided) ? null : v as T)),
  );

  Widget _number(_Count n, bool enabled) => AppTextField(
    label: n.label,
    hint: 'ברירת מחדל: ${n.fallback}',
    helper: n.helper,
    controller: _numbers[n.key],
    enabled: enabled,
    ltr: true,
    keyboardType: TextInputType.number,
    trailing: Text(
      n.unit,
      style: AppText.bodyMedium.copyWith(color: context.colors.textSecondary),
    ),
    errorText: fieldError(n.key),
    onChanged: (_) {
      clearError(n.key);
      setState(() {});
    },
  );

  @override
  Widget build(BuildContext context) {
    final enabled = widget.canEdit && !busy;
    return SettingsForm(
      readOnly: !widget.canEdit,
      dirty: _changes.isNotEmpty,
      busy: busy,
      onSave: widget.canEdit ? _save : null,
      children: [
        ?errorBanner,
        FormSection(
          title: 'טאץ׳-אפ',
          children: [
            _choice<TouchUpPolicy>(
              label: 'תיקון אחרי ההחלמה',
              title: 'מדיניות טאץ׳-אפ',
              undecidedLabel: 'לא הוחלט (הצוות מחליט בכל מקרה)',
              helper: 'ברירת מחדל אין: כל עוד זה פתוח, הצוות מחליט בעצמו.',
              values: TouchUpPolicy.values,
              labelOf: (v) => switch (v) {
                TouchUpPolicy.freeWithinDays => 'חינם בתוך תקופה',
                TouchUpPolicy.charged => 'תמיד בתשלום',
              },
              value: _touchUp,
              onChanged: (v) => _touchUp = v,
            ),
            if (_touchUp == TouchUpPolicy.freeWithinDays)
              AppTextField(
                label: 'עד כמה ימים התיקון חינם',
                controller: _touchUpDays,
                enabled: enabled,
                ltr: true,
                keyboardType: TextInputType.number,
                trailing: Text(
                  'ימים',
                  style: AppText.bodyMedium.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
                errorText: fieldError('touchUpFreeDays'),
                onChanged: (_) {
                  clearError('touchUpFreeDays');
                  setState(() {});
                },
              ),
          ],
        ),
        FormSection(
          title: 'מקדמה בפרויקט עם כמה מפגשים',
          children: [
            _choice<DepositApplication>(
              label: 'על חשבון איזה מפגש המקדמה',
              title: 'המקדמה יורדת מ…',
              undecidedLabel: 'ברירת מחדל (מהמפגש הראשון)',
              values: DepositApplication.values,
              labelOf: (v) => v == DepositApplication.firstSession
                  ? 'מהמפגש הראשון'
                  : 'מהמפגש האחרון',
              value: _application,
              onChanged: (v) => _application = v,
            ),
            _choice<DepositPerSession>(
              label: 'מקדמה בכל מפגש',
              title: 'מקדמה בכל מפגש',
              undecidedLabel: 'ברירת מחדל (נדרשת בכל מפגש)',
              values: DepositPerSession.values,
              labelOf: (v) => v == DepositPerSession.required
                  ? 'נדרשת בכל מפגש'
                  : 'לא נדרשת בכל מפגש',
              value: _perSession,
              onChanged: (v) => _perSession = v,
            ),
          ],
        ),
        FormSection(
          title: 'החלמה ומעקב',
          children: [for (final n in _counts) _number(n, enabled)],
        ),
        FormSection(
          title: 'אחרי הפרויקט',
          children: [
            _choice<PostProjectFeedback>(
              label: 'בקשת משוב מהלקוח',
              title: 'איך מבקשים משוב',
              undecidedLabel: 'ברירת מחדל (קישורי ביקורת)',
              values: PostProjectFeedback.values,
              labelOf: (v) => v == PostProjectFeedback.reviewLinks
                  ? 'שולחים קישורי ביקורת'
                  : 'קודם דירוג, ואז ביקורת',
              value: _feedback,
              onChanged: (v) => _feedback = v,
            ),
            AppTextField(
              label: 'קישור ביקורת קל',
              hint: 'https://',
              helper: 'קישור אחד שמוביל ישר לכתיבת ביקורת. אפשר להשאיר ריק.',
              controller: _easyLink,
              enabled: enabled,
              ltr: true,
              keyboardType: TextInputType.url,
              errorText: fieldError('easyReviewLink'),
              onChanged: (_) {
                clearError('easyReviewLink');
                setState(() {});
              },
            ),
          ],
        ),
      ],
    );
  }
}
