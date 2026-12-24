import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/app_links.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../customers/logic/customer_format.dart';
import '../../customers/state/customers_state.dart' show blacklistOfProvider;
import '../../customers/widgets/blacklist_widgets.dart' show BlacklistBadge, CustomerAvatar;
import '../../projects/logic/project_format.dart' show customerLabel, rowInitials;
import '../../projects/state/projects_state.dart';
import '../data/payment_models.dart';
import '../widgets/ledger_pane.dart';

/// The card beside the list: who it is about stays in place, and [child] scrolls under it.
class PaymentPane extends StatelessWidget {
  const PaymentPane({super.key, required this.header, required this.child});

  final Widget header;
  final Widget child;

  static const double _edge = 24;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(padding: const EdgeInsets.fromLTRB(_edge, 20, _edge, 14), child: header),
      Expanded(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(_edge, Space.sm, _edge, _edge),
          child: child,
        ),
      ),
    ],
  );
}

/// The money of the project that owes, beside the list on a computer: the balance, the ledger, and the ways to the
/// project, the conversation and the customer.
class DebtPane extends ConsumerWidget {
  const DebtPane({super.key, required this.debt});

  final DebtRow debt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = debt;
    final finance = ref.watch(projectFinanceProvider(d.projectId));
    return PaymentPane(
      header: RecordHeader(
        leading: CustomerAvatar(customerId: d.customerId, initials: rowInitials(d.customerName), size: AvatarSize.large),
        title: customerLabel(d.customerName, d.customerPhone),
        subtitle: d.title,
        badges: [
          StatusBadge(label: stageLabel(d.stage), tone: stageTone(d.stage), dot: false),
          if (ref.watch(blacklistOfProvider(d.customerId)) != null) const BlacklistBadge(),
        ],
        details: [
          if (d.conversationId != null) AppLinkText('פתיחת השיחה', icon: AppIcons.chat, onTap: () => AppLinks.chat(context, d.conversationId!)),
          AppLinkText('כרטיס הלקוח', icon: AppIcons.user, onTap: () => AppLinks.customer(context, d.customerId)),
        ],
        actions: [AppButton(label: 'פתיחת הפרויקט', icon: AppIcons.folder, size: AppButtonSize.small, onPressed: () => AppLinks.project(context, d.projectId))],
      ),
      child: finance.when(
        loading: () => const LedgerPaneSkeleton(),
        error: (_, _) => AppBanner(
          message: 'לא הצלחנו לטעון את הכספים של הפרויקט.',
          tone: FeedbackTone.danger,
          actionLabel: 'ניסיון חוזר',
          onAction: () => ref.invalidate(projectFinanceProvider(d.projectId)),
        ),
        data: (f) => LedgerPane(finance: f),
      ),
    );
  }
}

/// The open debt's card while the page loads for the first time.
class DebtPaneSkeleton extends StatelessWidget {
  const DebtPaneSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const PaymentPane(
    header: Row(
      children: [
        AppSkeleton.circle(size: 56),
        SizedBox(width: Space.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Space.sm,
            children: [AppSkeleton(width: 150, height: 22), AppSkeleton.line(), AppSkeleton.line(width: 180)],
          ),
        ),
      ],
    ),
    child: LedgerPaneSkeleton(),
  );
}
