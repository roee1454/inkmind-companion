import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/platform/device_apis.dart';
import '../../../core/routing/app_links.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../chats/data/chat_models.dart' show CustomerLite;
import '../../chats/modals/chat_modals.dart' show showNewConversationSheet;
import '../data/customer_models.dart';
import '../logic/customer_format.dart';
import '../modals/blacklist_modals.dart';
import '../modals/customer_modals.dart';
import '../state/customers_state.dart';
import '../widgets/blacklist_widgets.dart';
import '../widgets/customer_widgets.dart';
import 'customer_record.dart';

/// A customer's card: who they are, their health declaration, projects and money.
/// [onBack] is set on a phone (the card is a page); beside the list on desktop it is null, and the card is the record's own
/// page ([CustomerRecord]).
class CustomerCard extends ConsumerWidget {
  const CustomerCard({super.key, required this.customerId, this.onBack});
  final String customerId;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final customer = ref.watch(customerProvider(customerId));
    void retry() => ref.invalidate(customerProvider(customerId));
    if (onBack == null) {
      final loaded = customer.value;
      if (loaded != null) return CustomerRecord(customer: loaded, onChat: () => openCustomerChat(context, loaded));
      return customer.hasError ? _CardError(error: customer.error!, onRetry: retry) : const CustomerRecordSkeleton();
    }
    return Column(
      children: [
        SizedBox(
          height: 64,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.sm),
            child: Row(
              children: [
                AppBackButton(onPressed: onBack),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(start: Space.md),
                    child: Text(context.onPhone ? 'לקוח' : 'כרטיס לקוח', style: (context.onPhone ? AppText.titleLarge : AppText.titleSmall).copyWith(color: c.textPrimary)),
                  ),
                ),
                if (customer.value != null)
                  AppIconButton(icon: AppIcons.edit, onPressed: () => showCustomerFormSheet(context, customer: customer.value), semanticLabel: 'עריכה'),
              ],
            ),
          ),
        ),
        Expanded(
          child: HeaderShadow(child: customer.when(
            loading: () => const _CardSkeleton(),
            error: (e, _) => _CardError(error: e, onRetry: retry),
            data: (data) => _CardBody(customer: data),
          )),
        ),
      ],
    );
  }
}

/// Opens the customer's conversation, or, before there is one, the sheet that starts it with an approved template.
Future<void> openCustomerChat(BuildContext context, Customer customer) async {
  final known = context.onDesk ? CustomerLite(id: customer.id, name: customer.displayName, phone: customer.phone) : null;
  final id = customer.chatId ?? await showNewConversationSheet(context, customer: known);
  if (id != null && context.mounted) AppLinks.chat(context, id);
}

class _CardBody extends ConsumerWidget {
  const _CardBody({required this.customer});
  final Customer customer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final overview = ref.watch(customerOverviewProvider(customer.id));
    final email = customer.email?.trim();
    final source = sourceLabel(customer.source);
    final chatLabel = customer.hasChat ? 'פתיחת שיחה' : 'שיחה חדשה';

    Widget empty(String text) => Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.md),
      child: Text(text, style: context.under.copyWith(color: context.onPhone ? c.textSecondary : c.textTertiary)),
    );

    final Widget projects = overview.when(
      loading: () => const _BlockSkeleton(height: 72),
      error: (e, _) => _InlineError(onRetry: () => ref.invalidate(customerOverviewProvider(customer.id))),
      data: (o) => o.projects.isEmpty ? empty('אין פרויקטים עדיין.') : Column(children: [for (final p in o.projects) CustomerProjectRow(project: p)]),
    );
    final Widget money = overview.when(
      loading: () => const _BlockSkeleton(height: 140),
      error: (e, _) => _InlineError(onRetry: () => ref.invalidate(customerOverviewProvider(customer.id))),
      data: (o) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: Space.xs),
          MoneySummary(totals: o.totals),
          const SizedBox(height: Space.sm),
          if (o.payments.isEmpty) empty('אין תשלומים עדיין.') else for (final p in o.payments) CustomerPaymentRow(payment: p),
        ],
      ),
    );

    return AppRefresh(
          onRefresh: () async {
            ref.invalidate(customerProvider(customer.id));
            ref.invalidate(customerOverviewProvider(customer.id));
          },
          child: AdaptiveColumns(
            narrowMaxWidth: 640,
            primary: [
              if (context.onPhone) const SizedBox(height: Space.lg),
              CustomerProfileHeader(customer: customer),
              const SizedBox(height: Space.lg),
              if (customer.blacklisted) ...[BlacklistBlock(customer: customer), const SizedBox(height: Space.lg)],
              Row(
                children: [
                  Expanded(child: AppButton(label: chatLabel, icon: AppIcons.chat, expand: true, onPressed: () => openCustomerChat(context, customer))),
                  // The pencil in the header does the same on a phone.
                  if (!context.onPhone) ...[
                    const SizedBox(width: Space.sm),
                    Expanded(
                      child: AppButton(
                        label: 'עריכה',
                        icon: AppIcons.edit,
                        style: AppButtonStyle.secondary,
                        expand: true,
                        onPressed: () => showCustomerFormSheet(context, customer: customer),
                      ),
                    ),
                  ],
                ],
              ),
              if (ref.watch(deviceApisProvider).canShare) ...[
                const SizedBox(height: Space.sm),
                AppButton(
                  label: 'שיתוף פרטי הלקוח',
                  icon: AppIcons.share,
                  style: AppButtonStyle.tertiary,
                  expand: true,
                  onPressed: () {
                    final (title, text) = customerToShare(customer);
                    ref.read(deviceApisProvider).share(title: title, text: text);
                  },
                ),
              ],
              const SizedBox(height: Space.lg),
              CardBlock(
                title: 'פרטים',
                child: Column(
                  children: [
                    DetailRow('טלפון', phoneDisplay(customer.phone), ltr: true),
                    if (!context.onPhone || (email != null && email.isNotEmpty)) DetailRow('אימייל', email == null || email.isEmpty ? 'לא הוזן' : email, ltr: email != null && email.isNotEmpty, muted: email == null || email.isEmpty),
                    if (!context.onPhone || source != null) DetailRow('מקור', source ?? 'לא ידוע', muted: source == null),
                    DetailRow('נוצר ב', dateText(customer.createdAt)),
                  ],
                ),
              ),
              const SizedBox(height: Space.md),
              CardBlock(title: 'הצהרת בריאות', child: HealthCard(customer: customer)),
              const SizedBox(height: Space.md),
            ],
            secondary: [
              CardBlock(title: 'פרויקטים', child: projects),
              const SizedBox(height: Space.md),
              CardBlock(title: 'כסף', child: money),
              // A rare step, so it waits quietly at the end of the card.
              if (!customer.blacklisted)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: Space.md),
                  child: AppButton(
                    label: 'סימון כלקוח מושחר',
                    icon: AppIcons.warning,
                    style: AppButtonStyle.tertiary,
                    expand: true,
                    onPressed: () => showBlacklistSheet(context, customerId: customer.id),
                  ),
                ),
            ],
          ),
    );
  }
}

class _CardError extends StatelessWidget {
  const _CardError({required this.error, required this.onRetry});
  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    // The server answers 404 both for a customer that is gone and for one an artist may not see.
    if (error is AppError && (error as AppError).code == 'customer_not_found') {
      return const Center(
        child: AppEmptyState(icon: AppIcons.user, title: 'הלקוח לא נמצא', description: 'ייתכן שהלקוח הוסר, או שאין לך הרשאה לראות אותו.'),
      );
    }
    final network = error is AppError && (error as AppError).code == AppError.network.code;
    return Center(
      child: AppEmptyState(
        icon: AppIcons.alertCircle,
        title: 'לא הצלחנו לטעון את הלקוח',
        description: network ? 'אין חיבור לשרת. בדקו את החיבור ונסו שוב.' : 'יש בעיה בחיבור לשרת. נסו שוב.',
        tells: network,
        actionLabel: 'ניסיון חוזר',
        onAction: onRetry,
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.sm),
      child: Row(
        children: [
          AppGlyphIcon(AppIcons.alertCircle, size: 18, color: c.textDanger),
          const SizedBox(width: Space.sm),
          Expanded(child: Text('לא הצלחנו לטעון את הנתונים.', style: context.under.copyWith(color: c.textSecondary))),
          AppButton(label: 'ניסיון חוזר', size: AppButtonSize.small, style: AppButtonStyle.tertiary, onPressed: onRetry),
        ],
      ),
    );
  }
}

class _BlockSkeleton extends StatelessWidget {
  const _BlockSkeleton({required this.height});
  final double height;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.only(bottom: Space.sm), child: AppSkeleton(height: height));
}

class _CardSkeleton extends StatelessWidget {
  const _CardSkeleton();

  @override
  Widget build(BuildContext context) {
    Widget block(double h) => Padding(padding: const EdgeInsets.only(bottom: Space.md), child: AppSkeleton(height: h));
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(Space.lg),
      children: [
        const Center(child: AppSkeleton.circle(size: 56)),
        const SizedBox(height: Space.md),
        const Center(child: AppSkeleton(width: 140, height: 20)),
        const SizedBox(height: Space.sm),
        const Center(child: AppSkeleton(width: 96, height: 24)),
        const SizedBox(height: Space.xl),
        block(48),
        block(160),
        block(96),
        block(120),
      ],
    );
  }
}
