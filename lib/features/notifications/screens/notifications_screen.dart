import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../customers/widgets/customer_widgets.dart' show LoadMoreFooter;
import '../../onboarding/widgets/setup_banner.dart';
import '../data/notification_models.dart';
import '../logic/notification_format.dart';
import '../modals/notification_modals.dart';
import '../permission/notification_permission_banner.dart';
import '../state/notifications_state.dart';
import '../widgets/notification_widgets.dart';

/// The notifications page: tabs for all, WhatsApp and system notifications, grouped by day, with loading, empty, error
/// and offline states. Opening a notification reads it and goes to what it is about.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  Future<void> _run(
    BuildContext context,
    Future<void> Function() action, {
    String? done,
  }) async {
    try {
      await action();
      if (done != null && context.mounted) AppToast.show(context, done);
    } on AppError catch (e) {
      if (context.mounted)
        AppToast.show(context, e.message, tone: FeedbackTone.danger);
    }
  }

  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    AppNotification n,
  ) async {
    final route = appRouteForLink(n.link);
    // Read it first (the row updates at once); a failure must not stop the user from reaching the page.
    final read = ref
        .read(notificationListProvider.notifier)
        .markRead(n)
        .catchError((Object _) {});
    if (route != null && context.mounted) context.go(route);
    await read;
  }

  Future<void> _menu(
    BuildContext context,
    WidgetRef ref,
    AppNotification n,
  ) async {
    final action = await showNotificationActions(context, n);
    if (action == null || !context.mounted) return;
    final list = ref.read(notificationListProvider.notifier);
    switch (action) {
      case NotificationAction.open:
        await _open(context, ref, n);
      case NotificationAction.markRead:
        await _run(context, () => list.markRead(n));
      case NotificationAction.delete:
        await _run(context, () => list.remove(n), done: 'ההתראה נמחקה');
    }
  }

  Future<void> _deleteAll(BuildContext context, WidgetRef ref) async {
    final tab = ref.read(notificationTabProvider);
    if (!await confirmDeleteAll(context, tab) || !context.mounted) return;
    await _run(
      context,
      ref.read(notificationListProvider.notifier).removeAll,
      done: 'ההתראות נמחקו',
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final tab = ref.watch(notificationTabProvider);
    final list = ref.watch(notificationListProvider);
    final counts = ref.watch(unreadCountsProvider).value ?? UnreadCounts.zero;
    final state = list.value;
    final reloading = list.isLoading && state != null;
    final controller = ref.read(notificationListProvider.notifier);
    final empty = state != null && state.items.isEmpty && !state.hasMore;
    final unread = tab.unread(counts);

    Widget body;
    if (list.isLoading && state == null) {
      body = ListView(
        physics: const NeverScrollableScrollPhysics(),
        children: [for (var i = 0; i < 7; i++) const ListRowSkeleton()],
      );
    } else if (list.hasError && state == null) {
      final network =
          list.error is AppError &&
          (list.error as AppError).code == AppError.network.code;
      body = Center(
        child: AppEmptyState(
          icon: AppIcons.alertCircle,
          title: 'לא הצלחנו לטעון את ההתראות',
          description: network
              ? 'אין חיבור לשרת. בדקו את החיבור ונסו שוב.'
              : 'יש בעיה בחיבור לשרת. נסו שוב.',
          actionLabel: 'ניסיון חוזר',
          onAction: controller.retry,
        ),
      );
    } else if (empty) {
      body = RefreshIndicator(
        onRefresh: controller.refresh,
        child: LayoutBuilder(
          builder: (_, box) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: SizedBox(
              height: box.maxHeight,
              child: Center(
                child: AppEmptyState(
                  icon: tab == NotificationTab.whatsapp
                      ? AppIcons.chat
                      : AppIcons.bell,
                  title: switch (tab) {
                    NotificationTab.all => 'אין התראות',
                    NotificationTab.whatsapp => 'אין הודעות וואטסאפ חדשות',
                    NotificationTab.system => 'אין התראות מערכת',
                  },
                  description: switch (tab) {
                    NotificationTab.all => 'כשיקרה משהו בסטודיו, כמו הודעה חדשה מלקוח או תור שנקבע, זה יופיע כאן.',
                    NotificationTab.whatsapp =>
                      'הודעות חדשות מלקוחות בוואטסאפ יופיעו כאן עד שייענו.',
                    NotificationTab.system =>
                      'עדכונים על התורים, הבוט וההגדרות יופיעו כאן.',
                  },
                ),
              ),
            ),
          ),
        ),
      );
    } else {
      final now = DateTime.now();
      final groups = groupByDay(state!.items, now);
      final rows = <Widget>[
        for (final (group, items) in groups) ...[
          DayHeader(group, unread: items.where((n) => !n.read).length),
          for (final (i, n) in items.indexed)
            NotificationRow(
              key: ValueKey(n.id),
              notification: n,
              now: now,
              showDivider: i < items.length - 1,
              onTap: () => _open(context, ref, n),
              onMenu: () => _menu(context, ref, n),
            ),
        ],
        if (state.hasMore)
          LoadMoreFooter(failed: state.moreFailed, onLoad: controller.loadMore),
      ];
      body = RefreshIndicator(
        onRefresh: controller.refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: Space.xl),
          children: rows,
        ),
      );
    }

    return Scaffold(
      backgroundColor: c.bgCanvas,
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              children: [
                if (state?.offline ?? false)
                  OfflineBar(onRetry: controller.refresh),
                SizedBox(
                  height: 72,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Space.lg),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'התראות',
                                style: AppText.titleLarge.copyWith(
                                  color: c.textPrimary,
                                ),
                              ),
                              if (state != null)
                                Text(
                                  unreadSummary(counts.total),
                                  style: AppText.caption.copyWith(
                                    color: c.textSecondary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SetupChip(),
                        AppIconButton(
                          icon: AppIcons.checkDouble,
                          onPressed: unread > 0
                              ? () => _run(
                                  context,
                                  controller.markAllRead,
                                  done: 'הכל סומן כנקרא',
                                )
                              : null,
                          semanticLabel: 'סימון הכל כנקרא',
                        ),
                        AppMenuButton(
                          entries: [
                            AppMenuEntry(
                              label: 'סימון הכל כנקרא',
                              icon: AppIcons.checkDouble,
                              enabled: unread > 0,
                              onSelected: () => _run(
                                context,
                                controller.markAllRead,
                                done: 'הכל סומן כנקרא',
                              ),
                            ),
                            AppMenuEntry(
                              label: tab == NotificationTab.all
                                  ? 'מחיקת כל ההתראות'
                                  : 'מחיקת התראות ${tab.label}',
                              icon: AppIcons.trash,
                              danger: true,
                              enabled: state != null && !empty,
                              onSelected: () => _deleteAll(context, ref),
                            ),
                          ],
                          builder: (_, toggle) => AppIconButton(
                            icon: AppIcons.more,
                            onPressed: toggle,
                            semanticLabel: 'עוד פעולות',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                AppTabs(
                  index: tab.index,
                  onChanged: (i) => ref
                      .read(notificationTabProvider.notifier)
                      .set(NotificationTab.values[i]),
                  tabs: [
                    for (final t in NotificationTab.values)
                      AppTabData(
                        t.label,
                        count: t.unread(counts) > 0 ? t.unread(counts) : null,
                      ),
                  ],
                ),
                const NotificationPermissionBanner(),
                Expanded(
                  child: Opacity(opacity: reloading ? 0.5 : 1, child: body),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
