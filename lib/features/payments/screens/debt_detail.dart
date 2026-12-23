import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/app_links.dart';
import '../../../core/routing/route_guard.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../customers/logic/customer_format.dart';
import '../../projects/state/projects_state.dart';
import '../data/payment_models.dart';
import '../widgets/payment_widgets.dart';
import '../../customers/widgets/blacklist_widgets.dart' show CustomerAvatar;

/// One project's money: who owes, the balance, the ledger and where to go next. It is the body of the sheet on a phone and
/// the pane beside the list on a wide screen; [onNavigate] runs before leaving for another page (the sheet closes itself).
class DebtDetail extends ConsumerWidget {
  const DebtDetail({super.key, required this.debt, this.onNavigate, this.inPane = false});

  final DebtRow debt;
  final VoidCallback? onNavigate;

  /// Beside the list on a computer: the links become a row of small buttons under the header instead of full-width ones at
  /// the bottom of a sheet.
  final bool inPane;

  void _go(BuildContext context, String path) {
    onNavigate?.call();
    AppLinks.open(context, path);
  }

  /// Where to go from here: the project, the conversation when there is one, the customer.
  List<(String, String)> get _links => [
    ('פתיחת הפרויקט', '${Paths.projects}/${debt.projectId}'),
    if (debt.conversationId != null) ('פתיחת השיחה', '${Paths.chats}/${debt.conversationId}'),
    ('כרטיס הלקוח', '${Paths.customers}/${debt.customerId}'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final finance = ref.watch(projectFinanceProvider(debt.projectId));
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.all(Space.lg),
      children: [
        Row(
          children: [
            CustomerAvatar(customerId: debt.customerId, initials: initialsOf(debt.displayName), size: AvatarSize.large),
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(debt.displayName, style: AppText.titleSmall.copyWith(color: c.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(debt.title, style: AppText.bodySmall.copyWith(color: c.textSecondary), maxLines: 2, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            StatusBadge(label: stageLabel(debt.stage), tone: stageTone(debt.stage)),
          ],
        ),
        if (inPane) ...[
          const SizedBox(height: Space.md),
          Wrap(
            spacing: Space.sm,
            runSpacing: Space.sm,
            children: [
              for (final (label, path) in _links)
                AppButton(label: label, style: path == _links.first.$2 ? AppButtonStyle.secondary : AppButtonStyle.tertiary, size: AppButtonSize.small, onPressed: () => _go(context, path)),
            ],
          ),
        ],
        const SizedBox(height: Space.lg),
        finance.when(
          loading: () => const AppSkeleton.block(height: 220),
          error: (e, _) => Row(
            children: [
              Expanded(child: Text('לא הצלחנו לטעון את הכספים של הפרויקט.', style: AppText.bodySmall.copyWith(color: c.textSecondary))),
              AppButton(label: 'ניסיון חוזר', size: AppButtonSize.small, style: AppButtonStyle.secondary, onPressed: () => ref.invalidate(projectFinanceProvider(debt.projectId))),
            ],
          ),
          data: (f) => LedgerView(finance: f),
        ),
        if (!inPane) ...[
          const SizedBox(height: Space.xl),
          for (final (i, (label, path)) in _links.indexed) ...[
            if (i > 0) const SizedBox(height: Space.sm),
            AppButton(label: label, style: i == 0 ? AppButtonStyle.secondary : AppButtonStyle.tertiary, expand: true, onPressed: () => _go(context, path)),
          ],
        ],
      ],
    );
  }
}
