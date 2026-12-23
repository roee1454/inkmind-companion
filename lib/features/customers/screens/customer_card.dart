import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/platform/device_apis.dart';
import '../../../core/routing/app_links.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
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
/// [onBack] is set on a phone (the card is a page); beside the list on desktop it is null.
class CustomerCard extends ConsumerWidget {
  const CustomerCard({super.key, required this.customerId, this.onBack});
  final String customerId;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customer = ref.watch(customerProvider(customerId));
    final loaded = customer.value;
    if (onBack == null && loaded != null) {
      // Beside the list, and with room for tables: the record's own page. A narrower pane shows the card a phone does.
      return LayoutBuilder(
        builder: (context, box) => box.maxWidth < RecordColumns.minWidth
            ? _card(context, ref, customer)
            : CustomerRecord(customer: loaded, onChat: () => openCustomerChat(context, loaded)),
      );
    }
    return _card(context, ref, customer);
  }

  Widget _card(BuildContext context, WidgetRef ref, AsyncValue<Customer> customer) {
    final c = context.colors;
    // Beside the list on a large screen the card has no bar of its own: its header row carries the name and the actions.
    // Under [Breakpoints.wide] the pane is too narrow for that row and keeps the phone's header.
    final inPane = onBack == null && MediaQuery.sizeOf(context).width >= Breakpoints.wide;
    return Column(
      children: [
        if (!inPane)
          SizedBox(
            height: 64,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.sm),
              child: Row(
                children: [
                  if (onBack != null) AppBackButton(onPressed: onBack),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(start: Space.md),
                      child: Text('כרטיס לקוח', style: AppText.titleSmall.copyWith(color: c.textPrimary)),
                    ),
                  ),
                  if (customer.value != null)
                    AppIconButton(icon: AppIcons.edit, onPressed: () => showCustomerFormSheet(context, customer: customer.value), semanticLabel: 'עריכה'),
                ],
              ),
            ),
          ),
        Expanded(
          child: customer.when(
            loading: () => const _CardSkeleton(),
            error: (e, _) => _CardError(error: e, onRetry: () => ref.invalidate(customerProvider(customerId))),
            data: (data) => _CardBody(customer: data, inPane: inPane),
          ),
        ),
      ],
    );
  }
}

/// Opens the customer's conversation, or, before there is one, the sheet that starts it with an approved template.
Future<void> openCustomerChat(BuildContext context, Customer customer) async {
  final id = customer.chatId ?? await showNewConversationSheet(context);
  if (id != null && context.mounted) AppLinks.chat(context, id);
}

class _CardBody extends ConsumerWidget {
  const _CardBody({required this.customer, required this.inPane});
  final Customer customer;
  final bool inPane;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final overview = ref.watch(customerOverviewProvider(customer.id));
    final email = customer.email?.trim();
    final source = sourceLabel(customer.source);
    final chatLabel = customer.hasChat ? 'פתיחת שיחה' : 'שיחה חדשה';

    Widget empty(String text) => Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.md),
      child: Text(text, style: AppText.bodySmall.copyWith(color: c.textTertiary)),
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

    // A rare step, so it waits quietly: at the end of the card on a phone, under the customer's details on a big screen.
    final markAction = [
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
    ];

    // On a big screen the projects and the money stand beside the customer's details.
    return AppRefresh(
          onRefresh: () async {
            ref.invalidate(customerProvider(customer.id));
            ref.invalidate(customerOverviewProvider(customer.id));
          },
          child: AdaptiveColumns(
            narrowMaxWidth: 640,
            header: [
              if (inPane) ...[
                CustomerProfileHeader(
                  customer: customer,
                  trailing: [
                    AppButton(label: 'עריכה', icon: AppIcons.edit, style: AppButtonStyle.tertiary, size: AppButtonSize.small, onPressed: () => showCustomerFormSheet(context, customer: customer)),
                    AppButton(label: chatLabel, icon: AppIcons.chat, size: AppButtonSize.small, onPressed: () => openCustomerChat(context, customer)),
                  ],
                ),
                const SizedBox(height: Space.lg),
                if (customer.blacklisted) ...[BlacklistBlock(customer: customer), const SizedBox(height: Space.lg)],
              ],
            ],
            primary: [
              if (!inPane) ...[
                CustomerProfileHeader(customer: customer),
                const SizedBox(height: Space.lg),
                if (customer.blacklisted) ...[BlacklistBlock(customer: customer), const SizedBox(height: Space.lg)],
                Row(
                  children: [
                    Expanded(child: AppButton(label: chatLabel, icon: AppIcons.chat, expand: true, onPressed: () => openCustomerChat(context, customer))),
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
                ),
              ],
              if (ref.watch(deviceApisProvider).canShare) ...[
                const SizedBox(height: Space.sm),
                AppButton(
                  label: 'שיתוף פרטי הלקוח',
                  icon: AppIcons.share,
                  style: AppButtonStyle.tertiary,
                  expand: true,
                  onPressed: () => ref.read(deviceApisProvider).share(title: customer.name, text: '${customer.name}\n${phoneDisplay(customer.phone)}'),
                ),
              ],
              const SizedBox(height: Space.lg),
              CardBlock(
                title: 'פרטים',
                child: Column(
                  children: [
                    DetailRow('טלפון', phoneDisplay(customer.phone), ltr: true),
                    DetailRow('אימייל', email == null || email.isEmpty ? 'לא הוזן' : email, ltr: email != null && email.isNotEmpty, muted: email == null || email.isEmpty),
                    DetailRow('מקור', source ?? 'לא ידוע', muted: source == null),
                    DetailRow('נוצר ב', dateText(customer.createdAt)),
                  ],
                ),
              ),
              const SizedBox(height: Space.md),
              CardBlock(title: 'הצהרת בריאות', child: HealthCard(customer: customer)),
              const SizedBox(height: Space.md),
              if (inPane) ...markAction,
            ],
            secondary: [
              CardBlock(title: 'פרויקטים', child: projects),
              const SizedBox(height: Space.md),
              CardBlock(title: 'כסף', child: money),
              if (!inPane) ...markAction,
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
          Expanded(child: Text('לא הצלחנו לטעון את הנתונים.', style: AppText.bodySmall.copyWith(color: c.textSecondary))),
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
        const Center(child: AppSkeleton(height: 56, circle: true)),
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
