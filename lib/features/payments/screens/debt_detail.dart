import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/route_guard.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../customers/logic/customer_format.dart';
import '../../projects/state/projects_state.dart';
import '../data/payment_models.dart';
import '../widgets/payment_widgets.dart';

/// One project's money: who owes, the balance, the ledger and where to go next. It is the body of the sheet on a phone and
/// the pane beside the list on a wide screen; [onNavigate] runs before leaving for another page (the sheet closes itself).
class DebtDetail extends ConsumerWidget {
  const DebtDetail({super.key, required this.debt, this.onNavigate, this.onClose});

  final DebtRow debt;
  final VoidCallback? onNavigate;

  /// Shown as a close button in the pane's header.
  final VoidCallback? onClose;

  void _go(BuildContext context, String path) {
    onNavigate?.call();
    context.push(path);
  }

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
            AppAvatar(initials: initialsOf(debt.displayName), colorKey: debt.displayName, size: AvatarSize.large),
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
            if (onClose != null) ...[const SizedBox(width: Space.sm), AppIconButton(icon: AppIcons.close, onPressed: onClose, semanticLabel: 'סגירה')],
          ],
        ),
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
        const SizedBox(height: Space.xl),
        AppButton(label: 'פתיחת הפרויקט', style: AppButtonStyle.secondary, expand: true, onPressed: () => _go(context, '${Paths.projects}/${debt.projectId}')),
        if (debt.conversationId != null) ...[
          const SizedBox(height: Space.sm),
          AppButton(label: 'פתיחת השיחה', style: AppButtonStyle.tertiary, expand: true, onPressed: () => _go(context, '${Paths.chats}/${debt.conversationId}')),
        ],
        const SizedBox(height: Space.sm),
        AppButton(label: 'כרטיס הלקוח', style: AppButtonStyle.tertiary, expand: true, onPressed: () => _go(context, '${Paths.customers}/${debt.customerId}')),
      ],
    );
  }
}
