import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/payment_models.dart';
import '../state/payments_state.dart';

/// The last load failed, by hand or by itself, and the page shows what it had before.
bool isOffline(AsyncValue<PaymentsState> page) => page.hasValue && (page.value!.offline || page.hasError);

void showDepositPaid(BuildContext context, DepositRow d) => AppToast.show(context, 'המקדמה של ${d.customerName} סומנה כשולמה', done: true);

/// The first load failed.
class PaymentsFailed extends StatelessWidget {
  const PaymentsFailed({super.key, required this.error, required this.onRetry});
  final Object? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final e = error;
    return Center(
      child: AppEmptyState(
        icon: AppIcons.alertCircle,
        title: 'לא הצלחנו לטעון את התשלומים',
        description: e is AppError && e.code == AppError.network.code ? 'אין חיבור לשרת. בדקו את החיבור ונסו שוב.' : 'יש בעיה בחיבור לשרת. נסו שוב.',
        tells: e is AppError && e.code == AppError.network.code,
        actionLabel: 'ניסיון חוזר',
        onAction: onRetry,
      ),
    );
  }
}

/// A list with no rows: nothing is owed, or ([filtered]) the search and the amount hide everything there is.
class PaymentsEmpty extends StatelessWidget {
  const PaymentsEmpty({super.key, required this.tab, required this.filtered, required this.onClearFilters});
  final int tab;
  final bool filtered;
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) => Center(
    child: filtered
        ? AppEmptyState(
            icon: AppIcons.search,
            title: 'לא נמצאו תוצאות',
            description: 'נסו שם אחר, או הורידו את הסינון לפי סכום.',
            actionLabel: 'ניקוי הסינון',
            onAction: onClearFilters,
          )
        : tab == 0
        ? const AppEmptyState(icon: AppIcons.wallet, title: 'אין חובות פתוחים', description: 'כשפרויקט יסתיים בלי שהלקוח שילם את כל הסכום, הוא יופיע כאן.')
        : const AppEmptyState(icon: AppIcons.check, title: 'כל המקדמות שולמו', description: 'תורים שביקשתם עליהם מקדמה והיא עוד לא התקבלה יופיעו כאן.'),
  );
}

/// The last refresh failed; what is shown was kept from before.
class PaymentsOfflineBanner extends StatelessWidget {
  const PaymentsOfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: double.infinity,
      color: c.bgWarningSubtle,
      padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: 10),
      child: Row(
        children: [
          AppGlyphIcon(AppIcons.alertCircle, size: 18, color: c.textWarning),
          const SizedBox(width: Space.md),
          Text('אין חיבור. מציגים תשלומים שמורים.', style: AppText.labelMedium.copyWith(color: c.textWarning)),
        ],
      ),
    );
  }
}

/// The page while it loads for the first time: two summary tiles and a few rows.
class PaymentsSkeleton extends StatelessWidget {
  const PaymentsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      children: [
        if (context.onPhone)
          const Padding(
            padding: EdgeInsets.fromLTRB(Space.lg, Space.xl, Space.lg, Space.lg),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: Space.md, children: [AppSkeleton(width: 64, height: 12), AppSkeleton(width: 120, height: 24)]),
          )
        else
          const Padding(
            padding: EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.md),
            child: Row(
              children: [
                Expanded(child: AppSkeleton(height: 104, radius: 14)),
                SizedBox(width: Space.md),
                Expanded(child: AppSkeleton(height: 104, radius: 14)),
              ],
            ),
          ),
        for (var i = 0; i < 6; i++) const ListRowSkeleton(),
      ],
    );
  }
}
