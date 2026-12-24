import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/app_links.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../customers/state/customers_state.dart' show blacklistOfProvider;
import '../../customers/widgets/blacklist_widgets.dart' show BlacklistBadge, CustomerAvatar;
import '../../projects/logic/project_format.dart' show customerLabel, kindLabel, rowInitials;
import '../data/payment_models.dart';
import '../logic/payment_format.dart';
import '../widgets/deposit_form.dart';
import '../widgets/payment_widgets.dart' show DepositBadge;
import 'debt_pane.dart' show PaymentPane;

/// A deposit that has not come, beside the list on a computer: whose it is, the appointment, and the form that records it as
/// received.
class DepositPane extends ConsumerStatefulWidget {
  const DepositPane({super.key, required this.deposit, required this.onPaid, required this.onLeftFailure});

  final DepositRow deposit;

  /// It was recorded. The row is gone by then, and this card with it.
  final VoidCallback onPaid;

  /// The save failed after another row was opened, so there is no form left to say why.
  final ValueChanged<String> onLeftFailure;

  @override
  ConsumerState<DepositPane> createState() => _DepositPaneState();
}

class _DepositPaneState extends ConsumerState<DepositPane> with DepositForm<DepositPane> {
  @override
  DepositRow get deposit => widget.deposit;

  @override
  void onPaid() => widget.onPaid();

  @override
  void onLeftFailure(String message) => widget.onLeftFailure(message);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final d = deposit;
    final facts = [
      if ((d.staffName ?? '').isNotEmpty) ('מקעקע', d.staffName!),
      if ((d.style ?? '').isNotEmpty) ('הקעקוע', d.style!),
    ];
    return PaymentPane(
      header: RecordHeader(
        leading: CustomerAvatar(customerId: d.customerId, initials: rowInitials(d.customerName), size: AvatarSize.large),
        title: customerLabel(d.customerName, d.customerPhone ?? ''),
        subtitle: '${kindLabel(d.kind)} · ${deskDepositWhen(d)}',
        badges: [DepositBadge(deposit: d), if (ref.watch(blacklistOfProvider(d.customerId)) != null) const BlacklistBadge()],
        details: [if (d.chatId != null) AppLinkText('פתיחת השיחה עם הלקוח', icon: AppIcons.chat, onTap: () => AppLinks.chat(context, d.chatId!))],
      ),
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (label, value) in facts)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(width: 100, child: Text(label, style: AppText.bodyMedium.copyWith(color: c.textSecondary))),
                      Expanded(child: Text(value, style: AppText.labelLarge.copyWith(color: c.textPrimary))),
                    ],
                  ),
                ),
              if (facts.isNotEmpty) const SizedBox(height: Space.lg),
              const SectionHeader(title: 'קבלת מקדמה'),
              const SizedBox(height: Space.md),
              if (failure != null) ...[AppBanner(message: failure!, tone: FeedbackTone.danger), const SizedBox(height: Space.lg)],
              amountField(sumText),
              const SizedBox(height: Space.lg),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: AppButton(label: saving ? 'שומרים…' : 'סימון המקדמה כשולמה', loading: saving, onPressed: save),
              ),
              const SizedBox(height: Space.md),
              Text(depositNote, style: AppText.bodySmall.copyWith(color: c.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }
}
