import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/routing/back_navigation.dart' show moreBack;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../customers/widgets/customer_widgets.dart' show LoadMoreFooter;
import '../data/notification_models.dart';
import '../logic/notification_format.dart';
import '../modals/notification_modals.dart';
import '../permission/notification_permission_banner.dart';
import '../state/notifications_state.dart';
import '../widgets/notification_desk.dart';
import '../widgets/notification_touch.dart';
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
    if (route != null && context.mounted) context.push(route);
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
        _actions(context, ref, n).remove();
    }
  }

  NotificationActions _actions(BuildContext context, WidgetRef ref, AppNotification n) => NotificationActions(context, n, open: () => _open(context, ref, n));

  /// A row of the phone's list, with its gestures around it.
  Widget _row(BuildContext context, WidgetRef ref, AppNotification n, DateTime now) {
    final actions = _actions(context, ref, n);
    return AppTouchRow(
      key: ValueKey(n.id),
      left: actions.left,
      right: actions.right,
      menu: () => actions.menu,
      inset: 10,
      radius: 18,
      child: NotificationRow(notification: n, now: now, onTap: () => _open(context, ref, n), onMenu: () => _menu(context, ref, n)),
    );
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
    final tab = ref.watch(notificationTabProvider);
    final list = ref.watch(notificationListProvider);
    final counts = ref.watch(unreadCountsProvider).value ?? UnreadCounts.zero;
    final state = list.value;
    final reloading = list.isLoading && state != null;
    final controller = ref.read(notificationListProvider.notifier);
    final empty = state != null && state.items.isEmpty && !state.hasMore;
    final unread = tab.unread(counts);
    final desk = context.onDesk;

    final listed =
        !(list.isLoading && state == null) &&
        !(list.hasError && state == null) &&
        !empty;

    Widget body;
    if (list.isLoading && state == null) {
      body = const AppLoading();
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
          tells: network,
          actionLabel: 'ניסיון חוזר',
          onAction: controller.retry,
        ),
      );
    } else if (empty) {
      body = AppRefresh(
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
    } else if (desk) {
      body = _days(context, ref, state!, tab);
    } else {
      final now = DateTime.now();
      final groups = groupByDay(state!.items, now);
      final rows = <Widget>[
        // The permission offer scrolls away with the list; it is a prompt, not furniture.
        const NotificationPermissionBanner(),
        for (final (group, items) in groups) ...[
          DayHeader(group),
          for (final n in items)
            _row(context, ref, n, now),
        ],
        if (state.hasMore)
          LoadMoreFooter(failed: state.moreFailed, onLoad: controller.loadMore),
      ];
      body = PullGroup(
        child: AppRefresh(
          onRefresh: controller.refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: Space.xl),
            children: rows,
          ),
        ),
      );
    }

    final offline = state?.offline ?? false;
    final markAll = unread > 0 ? () => _run(context, controller.markAllRead, done: 'הכל סומן כנקרא') : null;
    final bar = AppTopBar(
      onBack: moreBack(context),
      title: 'התראות',
      maxWidth: desk ? null : 760,
      notice: offline && !desk ? OfflineBar(onRetry: controller.refresh) : null,
      index: tab.index,
      onChanged: (i) => ref.read(notificationTabProvider.notifier).set(NotificationTab.values[i]),
      tabs: [for (final t in NotificationTab.values) AppTabData(t.label, count: t.unread(counts) > 0 ? t.unread(counts) : null)],
      actions: [
        if (desk)
          AppButton(label: 'סימון הכל כנקרא', icon: AppIcons.checkDouble, style: AppButtonStyle.secondary, onPressed: markAll)
        else
          AppIconButton(icon: AppIcons.checkDouble, onPressed: markAll, semanticLabel: 'סימון הכל כנקרא'),
        AppMenuButton(
          entries: [
            AppMenuEntry(
              label: tab == NotificationTab.all ? 'מחיקת כל ההתראות' : 'מחיקת התראות ${tab.label}',
              icon: AppIcons.trash,
              danger: true,
              enabled: state != null && !empty,
              onSelected: () => _deleteAll(context, ref),
            ),
          ],
          builder: (_, toggle) => AppIconButton(icon: AppIcons.more, onPressed: toggle, semanticLabel: 'עוד פעולות'),
        ),
      ],
    );
    final content = Opacity(opacity: reloading ? 0.5 : 1, child: body);

    if (desk) {
      return Scaffold(
        backgroundColor: context.ground,
        body: DeskPage(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              bar,
              if (offline)
                Padding(
                  padding: const EdgeInsets.only(bottom: NotificationPermissionBanner.deskGap),
                  child: AppBanner(
                    message: 'אין חיבור. מציגים התראות שמורות.',
                    tone: FeedbackTone.warning,
                    actionLabel: 'ניסיון חוזר',
                    onAction: controller.refresh,
                  ),
                ),
              const NotificationPermissionBanner(),
              Expanded(
                child: UnderTopBar(
                  child: listed ? _DaysCard(items: state!.items, hasMore: state.hasMore, child: content) : AppCard.pane(child: content),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return Scaffold(
      backgroundColor: context.ground,
      body: Column(
        children: [
          bar,
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: UnderTopBar(
                  child: Column(
                    children: [
                      // In the list states that scroll, the banner is the list's first row; otherwise it sits here.
                      if (!listed) const NotificationPermissionBanner(),
                      Expanded(child: content),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The list on a computer, cut into pages that fit the window.
  Widget _days(BuildContext context, WidgetRef ref, NotificationListState state, NotificationTab tab) {
    final now = DateTime.now();
    final list = ref.read(notificationListProvider.notifier);
    final items = state.items;
    return PagedList.table(
      count: items.length,
      resetKey: tab,
      padding: NotificationDays.padding,
      // The footer asks for the next rows when it is built: a page that reaches the last loaded row has them ready.
      more: state.hasMore ? LoadMoreFooter(key: ValueKey(items.length), failed: state.moreFailed, onLoad: list.loadMore) : null,
      extentOf: (i, first) => _extentOf(items, i, now, first: first),
      pageBuilder: (context, start, end) => NotificationDays(
        groups: groupByDay(items.sublist(start, end), now),
        now: now,
        onOpen: (n) => _open(context, ref, n),
        onMarkRead: (n) => _run(context, () => list.markRead(n)),
        onDelete: (n) => _actions(context, ref, n).remove(),
      ),
    );
  }

  static double _extentOf(List<AppNotification> items, int i, DateTime now, {required bool first}) => NotificationDays.extentOf(
    first: first,
    opensDay: i > 0 && dayGroupOf(items[i].createdAt, now) != dayGroupOf(items[i - 1].createdAt, now),
  );
}

/// The card of the list: as high as its lines when they all fit, and else down to the end of the page, with the pager at
/// its foot.
class _DaysCard extends StatelessWidget {
  const _DaysCard({required this.items, required this.hasMore, required this.child});

  final List<AppNotification> items;
  final bool hasMore;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final now = DateTime.now();
      var lines = NotificationDays.padding.vertical;
      for (var i = 0; i < items.length; i++) {
        lines += NotificationsScreen._extentOf(items, i, now, first: i == 0);
      }
      // Text enlarged by the device makes the lines higher than they are counted.
      final fits = !hasMore && MediaQuery.textScalerOf(context) == TextScaler.noScaling && lines < box.maxHeight;
      return Align(
        alignment: Alignment.topCenter,
        child: SizedBox(height: fits ? lines : box.maxHeight, child: AppCard.pane(child: child)),
      );
    },
  );
}
