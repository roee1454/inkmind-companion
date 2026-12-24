import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../ui/ui.dart';
import '../logic/costs_format.dart';
import '../state/costs_state.dart';

/// The month on screen, as a menu of the last twelve. On a computer it shows the month that is on its way, and says why
/// when it does not come.
class MonthPill extends ConsumerWidget {
  const MonthPill({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final desk = context.onDesk;
    final data = ref.watch(costsProvider).value;
    final costs = ref.read(costsProvider.notifier);
    final months = pickableMonths(DateTime.now());
    final shown = (desk ? data?.opening : null) ?? data?.month.month ?? costs.chosen ?? months.first;

    Future<void> open(String m) async {
      if (data != null && data.opening == null && m == shown) return;
      try {
        await costs.open(m, current: m == months.first);
      } on AppError catch (e) {
        if (desk && context.mounted) AppToast.show(context, e.message, tone: FeedbackTone.danger);
      }
    }

    return AppMenuPill(
      label: monthLabel(shown),
      semanticLabel: 'חודש: ${monthLabel(shown)}',
      busy: desk && data?.opening != null,
      entries: [
        for (final m in months)
          AppMenuEntry(
            label: monthLabel(m),
            icon: !desk && m == shown ? AppIcons.check : null,
            checked: desk && m == shown,
            onSelected: () => open(m),
          ),
      ],
    );
  }
}
