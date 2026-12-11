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
        child: WhatsAppView(overview: overview, onTest: ref.read(settingsRepositoryProvider).testWhatsapp),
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
    final c = context.colors;
    final o = widget.overview;
    final configured = o.status.configured;
    final details = o.details;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(0, Space.sm, 0, Space.xxl),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Space.md,
            children: [
              IntegrationCard(
                icon: AppIcons.phone,
                title: 'וואטסאפ עסקי',
                description: configured ? 'הלקוחות כותבים לסטודיו והשיחות מגיעות לאפליקציה.' : 'הקו של הסטודיו עדיין לא מחובר לשרת.',
                status: configured ? IntegrationStatus.connected : IntegrationStatus.notConnected,
                benefits: const ['השיחות עם הלקוחות מופיעות באפליקציה', 'העוזר החכם עונה וקובע תורים', 'שליחת תבניות הודעה מאושרות'],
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
          const _Heading('פרטי החיבור'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                KeyValueRow(label: 'מזהה מספר', valueWidget: details.phoneNumberId.isEmpty ? _missing() : LtrText(details.phoneNumberId)),
                KeyValueRow(label: 'מזהה חשבון עסקי', valueWidget: details.businessAccountId.isEmpty ? _missing() : LtrText(details.businessAccountId)),
                KeyValueRow(label: 'טוקן גישה', valueWidget: _held(details.hasAccessToken)),
                KeyValueRow(label: 'סוד האפליקציה', valueWidget: _held(details.hasAppSecret)),
                KeyValueRow(label: 'טוקן אימות', valueWidget: _held(details.hasVerifyToken)),
                const SizedBox(height: Space.md),
                AppButton(
                  label: 'בדיקת חיבור',
                  style: AppButtonStyle.secondary,
                  icon: AppIcons.refresh,
                  expand: true,
                  loading: _testing,
                  onPressed: configured ? _test : null,
                ),
                if (_result != null) ...[
                  const SizedBox(height: Space.md),
                  AppBanner(message: 'החיבור תקין: ${_result!.verifiedName} · ${_result!.displayPhoneNumber}', tone: FeedbackTone.success),
                ],
                if (_failure != null) ...[const SizedBox(height: Space.md), AppBanner(message: _failure!, tone: FeedbackTone.danger)],
                Padding(
                  padding: const EdgeInsets.only(top: Space.sm),
                  child: Text('הערכים עצמם לא מוצגים באפליקציה, רק אם הם קיימים בשרת.', style: AppText.bodySmall.copyWith(color: c.textTertiary)),
                ),
              ],
            ),
          ),
        ],
        _Heading('תבניות הודעה', trailing: o.templates.isEmpty ? null : '${o.templates.length}'),
        if (o.templates.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.lg),
            child: Text(
              configured ? 'אין עדיין תבניות מאושרות. תבניות נוצרות ומאושרות בחשבון העסקי של Meta.' : 'התבניות יופיעו כאן אחרי שהקו יתחבר.',
              style: AppText.bodyMedium.copyWith(color: c.textTertiary),
            ),
          )
        else
          for (var i = 0; i < o.templates.length; i++)
            AppListRow(
              title: o.templates[i].displayName,
              subtitle: o.templates[i].bodyText,
              showDivider: i < o.templates.length - 1,
              trailing: StatusBadge(
                label: o.templates[i].approved ? templateCategoryLabel(o.templates[i].category) : 'לא מאושרת',
                tone: o.templates[i].approved ? StatusTone.neutral : StatusTone.warning,
                dot: false,
              ),
            ),
        if (details != null) ...[
          const _Heading('שגיאות אחרונות'),
          if (o.errors.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.lg),
              child: Text('אין שגיאות לאחרונה.', style: AppText.bodyMedium.copyWith(color: c.textTertiary)),
            )
          else
            for (var i = 0; i < o.errors.length; i++) _ErrorRow(error: o.errors[i], showDivider: i < o.errors.length - 1),
        ],
      ],
    );
  }

  Widget _held(bool held) => StatusBadge(label: held ? 'קיים בשרת' : 'חסר', tone: held ? StatusTone.success : StatusTone.danger, dot: false);

  Widget _missing() => const StatusBadge(label: 'חסר', tone: StatusTone.danger, dot: false);
}

class _Heading extends StatelessWidget {
  const _Heading(this.title, {this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(Space.lg, Space.xl, Space.lg, Space.xs),
    child: SectionHeader(title: trailing == null ? title : '$title · $trailing'),
  );
}

class _ErrorRow extends StatelessWidget {
  const _ErrorRow({required this.error, required this.showDivider});

  final WhatsAppError error;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      decoration: showDivider
          ? BoxDecoration(
              border: Border(bottom: BorderSide(color: c.borderDefault)),
            )
          : null,
      padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Space.xs,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(whatsappSourceLabel(error.source), style: AppText.labelMedium.copyWith(color: c.textDanger)),
              ),
              Text(ago(error.createdAt), style: AppText.caption.copyWith(color: c.textTertiary)),
            ],
          ),
          Text(error.message, style: AppText.bodySmall.copyWith(color: c.textPrimary)),
        ],
      ),
    );
  }
}
