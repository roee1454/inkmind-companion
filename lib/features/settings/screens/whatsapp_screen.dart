import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/settings_models.dart';
import '../data/settings_repository.dart';
import '../logic/settings_format.dart';
import '../state/settings_state.dart';
import '../widgets/settings_frame.dart';

/// The WhatsApp line the clients write to. It is connected on the server (its credentials are environment variables), so
/// the app reports on it: is it connected, a live test, the approved message templates and, for admins, what went wrong lately.
class WhatsAppScreen extends ConsumerWidget {
  const WhatsAppScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => SettingsPageFrame(
    title: 'וואטסאפ',
    body: SectionView<WhatsAppOverview>(
      value: ref.watch(whatsappProvider),
      onRetry: ref.read(whatsappProvider.notifier).retry,
      skeleton: const FormSkeleton(fields: 2),
      builder: (context, overview) => RefreshIndicator(
        onRefresh: ref.read(whatsappProvider.notifier).refresh,
        child: WhatsAppView(
          overview: overview,
          onTest: ref.read(settingsRepositoryProvider).testWhatsapp,
        ),
      ),
    ),
  );
}

/// The page without any loading of its own. [onTest] runs the live connection check.
class WhatsAppView extends StatefulWidget {
  const WhatsAppView({super.key, required this.overview, required this.onTest});

  final WhatsAppOverview overview;
  final Future<WhatsAppTestResult> Function() onTest;

  @override
  State<WhatsAppView> createState() => _WhatsAppViewState();
}

class _WhatsAppViewState extends State<WhatsAppView> {
  bool _testing = false;
  WhatsAppTestResult? _result;
  String? _failure;

  Future<void> _test() async {
    setState(() {
      _testing = true;
      _result = null;
      _failure = null;
    });
    try {
      final r = await widget.onTest();
      if (mounted) setState(() => _result = r);
    } on AppError catch (e) {
      if (mounted) setState(() => _failure = e.message);
    } finally {
      if (mounted) setState(() => _testing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.overview;
    final configured = o.status.configured;
    final details = o.details;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: Space.xxl),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Space.md,
            children: [
              IntegrationCard(
                icon: AppIcons.phone,
                title: 'וואטסאפ עסקי',
                description: configured
                    ? 'הלקוחות כותבים לסטודיו והשיחות מגיעות לאפליקציה.'
                    : 'הקו של הסטודיו עדיין לא מחובר לשרת.',
                status: configured
                    ? IntegrationStatus.connected
                    : IntegrationStatus.notConnected,
                benefits: const [
                  'השיחות עם הלקוחות מופיעות באפליקציה',
                  'הבוט עונה ללקוחות וקובע תורים',
                  'שליחת תבניות הודעה מאושרות',
                ],
                showAction: false,
              ),
              if (!configured)
                const AppBanner(
                  message: 'החיבור לוואטסאפ מוגדר בשרת ולא מתוך האפליקציה. כדי לחבר קו, צריך להגדיר בשרת את מזהה המספר ואת טוקן הגישה של חשבון Meta העסקי.',
                  tone: FeedbackTone.info,
                ),
            ],
          ),
        ),
        if (details != null) ...[
          SettingsGroup(
            title: 'פרטי החיבור',
            inset: true,
            footer: 'הערכים עצמם לא מוצגים באפליקציה, רק אם הם קיימים בשרת.',
            children: [
              KeyValueRow(
                label: 'מזהה מספר',
                valueWidget: details.phoneNumberId.isEmpty
                    ? _missing()
                    : LtrText(details.phoneNumberId),
              ),
              KeyValueRow(
                label: 'מזהה חשבון עסקי',
                valueWidget: details.businessAccountId.isEmpty
                    ? _missing()
                    : LtrText(details.businessAccountId),
              ),
              KeyValueRow(
                label: 'טוקן גישה',
                valueWidget: _held(details.hasAccessToken),
              ),
              KeyValueRow(
                label: 'סוד האפליקציה',
                valueWidget: _held(details.hasAppSecret),
              ),
              KeyValueRow(
                label: 'טוקן אימות',
                valueWidget: _held(details.hasVerifyToken),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Space.md,
              children: [
                AppButton(
                  label: 'בדיקת חיבור',
                  style: AppButtonStyle.secondary,
                  icon: AppIcons.refresh,
                  expand: true,
                  loading: _testing,
                  onPressed: configured ? _test : null,
                ),
                if (_result != null)
                  AppBanner(
                    message:
                        'החיבור תקין: ${_result!.verifiedName} · ${_result!.displayPhoneNumber}',
                    tone: FeedbackTone.success,
                  ),
                if (_failure != null)
                  AppBanner(message: _failure!, tone: FeedbackTone.danger),
              ],
            ),
          ),
        ],
        if (o.templates.isEmpty)
          _Empty(
            title: 'תבניות הודעה',
            text: configured
                ? 'אין עדיין תבניות מאושרות. תבניות נוצרות ומאושרות בחשבון העסקי של Meta.'
                : 'התבניות יופיעו כאן אחרי שהקו יתחבר.',
          )
        else
          SettingsGroup(
            title: 'תבניות הודעה · ${o.templates.length}',
            children: [
              for (final t in o.templates)
                AppListRow(
                  title: t.displayName,
                  subtitle: t.bodyText,
                  showDivider: false,
                  trailing: StatusBadge(
                    label: t.approved
                        ? templateCategoryLabel(t.category)
                        : 'לא מאושרת',
                    tone: t.approved ? StatusTone.neutral : StatusTone.warning,
                    dot: false,
                  ),
                ),
            ],
          ),
        if (details != null)
          if (o.errors.isEmpty)
            const _Empty(title: 'שגיאות אחרונות', text: 'אין שגיאות לאחרונה.')
          else
            SettingsGroup(
              title: 'שגיאות אחרונות',
              children: [for (final e in o.errors) _ErrorRow(error: e)],
            ),
      ],
    );
  }

  Widget _held(bool held) => FittedBox(
    fit: BoxFit.scaleDown,
    child: StatusBadge(
      label: held ? 'קיים בשרת' : 'חסר',
      tone: held ? StatusTone.success : StatusTone.danger,
      dot: false,
    ),
  );

  Widget _missing() => const FittedBox(
    fit: BoxFit.scaleDown,
    child: StatusBadge(label: 'חסר', tone: StatusTone.danger, dot: false),
  );
}

/// A section with nothing in it: its heading and one quiet line.
class _Empty extends StatelessWidget {
  const _Empty({required this.title, required this.text});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(Space.lg, Space.xl, Space.lg, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.xs,
      children: [
        SectionHeader(title: title),
        Text(
          text,
          style: AppText.bodyMedium.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
      ],
    ),
  );
}

class _ErrorRow extends StatelessWidget {
  const _ErrorRow({required this.error});

  final WhatsAppError error;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.lg,
        vertical: Space.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Space.xs,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  whatsappSourceLabel(error.source),
                  style: AppText.labelMedium.copyWith(color: c.textDanger),
                ),
              ),
              Text(
                ago(error.createdAt),
                style: AppText.caption.copyWith(color: c.textTertiary),
              ),
            ],
          ),
          Text(
            error.message,
            style: AppText.bodySmall.copyWith(color: c.textPrimary),
          ),
        ],
      ),
    );
  }
}
