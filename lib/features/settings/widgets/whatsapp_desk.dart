import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/settings_models.dart';
import '../logic/settings_format.dart';
import '../settings_paths.dart';
import '../state/settings_state.dart';
import '../state/whatsapp_check.dart';
import 'settings_frame.dart';
import 'settings_workspace.dart';

/// What a connected line gives, and how one is connected: the same words on a phone.
const whatsappBenefits = [
  'השיחות עם הלקוחות מופיעות באפליקציה',
  'הבוט עונה ללקוחות וקובע תורים',
  'שליחת תבניות הודעה מאושרות',
];
const whatsappHowTo =
    'החיבור לוואטסאפ מוגדר בשרת ולא מתוך האפליקציה. כדי לחבר קו, צריך להגדיר בשרת את מזהה המספר ואת טוקן הגישה של חשבון Meta העסקי.';

/// The WhatsApp page on a computer: the line, its check and the answer of the check stand together at the top; the ids and
/// the tokens are folded away at the end and open by themselves only when one is missing.
class WhatsAppDesk extends ConsumerStatefulWidget {
  const WhatsAppDesk({super.key, required this.overview});

  final WhatsAppOverview overview;

  @override
  ConsumerState<WhatsAppDesk> createState() => _WhatsAppDeskState();
}

class _WhatsAppDeskState extends ConsumerState<WhatsAppDesk> {
  /// What the viewer chose; until then a missing fact opens the details.
  bool? _factsOpen;
  bool _allErrors = false;

  static const _shownErrors = 3;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final o = widget.overview;
    final on = o.status.configured;
    final details = o.details;
    final check = ref.watch(whatsappCheckProvider);
    final hasErrors = details != null && o.errors.isNotEmpty;

    final line = SettingsConnectionLine(
      asset: 'assets/brands/whatsapp.svg',
      label: 'וואטסאפ',
      title: 'וואטסאפ עסקי',
      badge: !on
          ? const StatusBadge(label: 'לא מחובר', tone: StatusTone.neutral, dot: false)
          : check.lineDown
          ? const StatusBadge(label: 'החיבור נכשל', tone: StatusTone.danger, dot: false)
          : const StatusBadge(label: 'מחובר', tone: StatusTone.success, dot: false),
      note: _answer(context, check),
      action: details == null
          ? null
          : AppButton(
              label: 'בדיקת חיבור',
              style: AppButtonStyle.secondary,
              icon: AppIcons.refresh,
              loading: check.running,
              onPressed: on ? ref.read(whatsappCheckProvider.notifier).run : null,
            ),
    );
    final templates = SettingsLine(
      title: 'התבניות של הבוט',
      note: on ? 'לפי שלבי הבוט' : 'התבניות יופיעו אחרי שהקו יתחבר',
      state: on ? SettingsLineValue(o.templates.length == 1 ? 'אחת מאושרת' : '${o.templates.length} מאושרות') : null,
      onTap: () => openSettingsPage(context, SettingsPaths.botMessages),
    );
    const noErrors = SettingsLine(title: 'שגיאות אחרונות', state: SettingsLineValue('אין שגיאות לאחרונה'));

    if (!on) {
      return SettingsForm(
        onRefresh: ref.read(whatsappProvider.notifier).refresh,
        children: [
          line,
          const SettingsBenefits(whatsappBenefits),
          FormSection(
            title: 'איך מחברים',
            children: [
              Text(whatsappHowTo, style: AppText.bodyMedium.copyWith(color: c.textSecondary)),
              if (details != null) _Facts(details: details),
            ],
          ),
          _Lines([templates, if (details != null && !hasErrors) noErrors], lined: true),
          if (hasErrors) _errors(o.errors),
          if (o.detailsFailed) _failed(),
        ],
      );
    }

    final missing = details == null ? 0 : _Facts.missing(details);
    final open = _factsOpen ?? missing > 0;
    final facts = details == null
        ? null
        : SettingsLine(
            title: 'פרטי החיבור',
            state: missing > 0
                ? StatusBadge(label: missing == 1 ? 'חסר פרט אחד' : 'חסרים $missing', tone: StatusTone.warning, dot: false)
                : open
                ? null
                : const SettingsLineValue('הכול קיים בשרת'),
            expanded: open,
            onTap: () => setState(() => _factsOpen = !open),
            below: open ? _Facts(details: details) : null,
          );
    return SettingsForm(
      onRefresh: ref.read(whatsappProvider.notifier).refresh,
      children: [
        line,
        _Lines([
          templates,
          if (details != null && !hasErrors && !o.detailsFailed) noErrors,
          if (!hasErrors) ?facts,
        ]),
        if (hasErrors) ...[_errors(o.errors), if (facts != null) _Lines([facts], lined: true)],
        if (o.detailsFailed) _failed(),
      ],
    );
  }

  /// What the live check said, under the name of the line.
  Widget? _answer(BuildContext context, WhatsAppCheckState check) {
    final c = context.colors;
    if (check.failure case final failure?) {
      return Semantics(
        liveRegion: true,
        child: Text(isolateLatin(failure.message), style: AppText.bodySmall.copyWith(color: c.textDanger)),
      );
    }
    if (check.result case final result?) {
      final style = AppText.bodySmall.copyWith(color: c.textSuccess);
      return Semantics(
        liveRegion: true,
        child: Wrap(
          spacing: Space.xs,
          children: [
            Text('החיבור תקין: \u2068${result.verifiedName}\u2069 ·', style: style),
            LtrText(result.displayPhoneNumber, style: style),
          ],
        ),
      );
    }
    return null;
  }

  Widget _errors(List<WhatsAppError> all) {
    final hidden = all.length - _shownErrors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsGroup(
          title: 'שגיאות אחרונות',
          margin: EdgeInsets.zero,
          children: [for (final e in _allErrors ? all : all.take(_shownErrors)) _ErrorLine(key: ValueKey(e.id), error: e)],
        ),
        if (hidden > 0)
          Transform.translate(
            offset: const Offset(14, 0),
            child: AppButton(
              label: _allErrors
                  ? 'הצגת האחרונות בלבד'
                  : hidden == 1
                  ? 'עוד שגיאה אחת'
                  : 'עוד $hidden שגיאות',
              style: AppButtonStyle.tertiary,
              size: AppButtonSize.small,
              icon: _allErrors ? AppIcons.chevronUp : AppIcons.chevronDown,
              onPressed: () => setState(() => _allErrors = !_allErrors),
            ),
          ),
      ],
    );
  }

  Widget _failed() => AppBanner(
    message: 'לא הצלחנו לטעון את פרטי החיבור והשגיאות',
    tone: FeedbackTone.warning,
    actionLabel: 'ניסיון חוזר',
    onAction: ref.read(whatsappProvider.notifier).refresh,
  );
}

/// Lines with no heading. [lined] sets them apart from what stands above with a hairline.
class _Lines extends StatelessWidget {
  const _Lines(this.children, {this.lined = false});

  final List<Widget> children;
  final bool lined;

  @override
  Widget build(BuildContext context) {
    final group = SettingsGroup(margin: EdgeInsets.zero, children: children);
    return !lined
        ? group
        : DecoratedBox(
            decoration: BoxDecoration(border: Border(top: BorderSide(color: context.colors.borderHair))),
            child: group,
          );
  }
}

/// What the server holds for the line: the two ids as they are, the secrets only as being there.
class _Facts extends StatelessWidget {
  const _Facts({required this.details});

  final WhatsAppDetails details;

  static List<(String, String?, bool)> _of(WhatsAppDetails d) => [
    ('מזהה מספר', d.phoneNumberId, d.phoneNumberId.isNotEmpty),
    ('מזהה חשבון עסקי', d.businessAccountId, d.businessAccountId.isNotEmpty),
    ('טוקן גישה', null, d.hasAccessToken),
    ('סוד האפליקציה', null, d.hasAppSecret),
    ('טוקן אימות', null, d.hasVerifyToken),
  ];

  static int missing(WhatsAppDetails d) => _of(d).where((f) => !f.$3).length;

  @override
  Widget build(BuildContext context) => SettingsGroup(
    margin: EdgeInsets.zero,
    footer: 'הטוקנים והסוד עצמם לא מוצגים באפליקציה, רק אם הם קיימים בשרת.',
    children: [
      for (final (label, id, held) in _of(details))
        KeyValueRow(
          label: label,
          valueWidget: !held
              ? const StatusBadge(label: 'חסר', tone: StatusTone.warning, dot: false)
              : id != null
              ? LtrText(id, style: AppText.bodyMedium.copyWith(color: context.colors.textPrimary))
              : Text('קיים בשרת', style: AppText.bodyMedium.copyWith(color: context.colors.textPrimary)),
        ),
    ],
  );
}

/// One failure: where it came from, when, and what was said. A long one shows two lines and opens on a press.
class _ErrorLine extends StatefulWidget {
  const _ErrorLine({super.key, required this.error});

  final WhatsAppError error;

  @override
  State<_ErrorLine> createState() => _ErrorLineState();
}

class _ErrorLineState extends State<_ErrorLine> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final e = widget.error;
    final style = AppText.bodySmall.copyWith(color: c.textSecondary);
    return LayoutBuilder(
      builder: (context, box) {
        final words = isolateLatin(e.message);
        final measure = TextPainter(
          text: TextSpan(text: words, style: DefaultTextStyle.of(context).style.merge(style)),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: 2,
        )..layout(maxWidth: box.maxWidth);
        final long = measure.didExceedMaxLines;
        measure.dispose();
        final line = Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Space.xxs,
            children: [
              Row(
                children: [
                  Expanded(child: Text(whatsappSourceLabel(e.source), style: AppText.labelMedium.copyWith(color: c.textPrimary))),
                  const SizedBox(width: Space.lg),
                  Text(ago(e.createdAt), style: AppText.bodySmall.copyWith(color: c.textSecondary)),
                  if (long) ...[
                    const SizedBox(width: Space.sm),
                    AppGlyphIcon(_open ? AppIcons.chevronUp : AppIcons.chevronDown, size: 18, color: c.iconSecondary),
                  ],
                ],
              ),
              Text(words, style: style, maxLines: _open ? null : 2, overflow: _open ? null : TextOverflow.ellipsis),
            ],
          ),
        );
        if (!long) return line;
        return Semantics(
          expanded: _open,
          child: Pressable(
            onTap: () => setState(() => _open = !_open),
            borderRadius: Radii.sm,
            motion: PressMotion.none,
            hoverTint: false,
            builder: (_, _) => line,
          ),
        );
      },
    );
  }
}

/// The page while it loads.
class WhatsAppDeskSkeleton extends StatelessWidget {
  const WhatsAppDeskSkeleton({super.key, required this.admin});

  final bool admin;

  @override
  Widget build(BuildContext context) => SettingsForm(
    children: [
      SettingsLineSkeleton(
        titleWidth: 170,
        mark: const AppSkeleton(width: 48, height: 48, radius: Radii.inner),
        end: admin ? const AppSkeleton(width: 148, height: 44, radius: Radii.full) : null,
      ),
      SettingsGroup(
        margin: EdgeInsets.zero,
        children: [
          const SettingsLineSkeleton(titleWidth: 130, end: AppSkeleton(width: 80, height: 12)),
          if (admin) ...const [
            SettingsLineSkeleton(titleWidth: 120, end: AppSkeleton(width: 130, height: 12)),
            SettingsLineSkeleton(titleWidth: 90, end: AppSkeleton(width: 100, height: 12)),
          ],
        ],
      ),
    ],
  );
}
