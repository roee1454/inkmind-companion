import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/session_controller.dart' show myStaffIdProvider;
import '../../../core/routing/app_links.dart';
import '../../../core/row_actions.dart' show lastingContext, providersOf;
import '../../../ui/ui.dart';
import '../data/chat_models.dart';
import '../modals/chat_modals.dart';
import '../state/chats_state.dart';
import 'chat_widgets.dart';

/// What staff do with a conversation without opening it: read or unread, pinned, muted, put away, and who answers.
class ChatRowActions {
  ChatRowActions(this.context, this.chat) : _app = providersOf(context), _page = lastingContext(context);

  /// The row's own. It may be gone by the time something was done, and "undo" always comes after that: then these two
  /// are still there.
  final BuildContext context;
  final ProviderContainer _app;
  final BuildContext _page;
  final ChatSummary chat;

  late final String? _me = _app.read(myStaffIdProvider);

  bool get pinned => chat.pinnedFor(_me);
  bool get muted => chat.mutedFor(_me);

  ChatListController get _list => _app.read(chatListProvider.notifier);

  /// Says what went wrong, or [done] with a way back.
  void _say(String? error, {String? done, Future<String?> Function()? undo}) {
    if (!_page.mounted || error == null && done == null) return;
    AppToast.show(
      _page,
      error ?? done!,
      tone: error == null ? FeedbackTone.success : FeedbackTone.danger,
      duration: Duration(seconds: undo == null || error != null ? 4 : 5),
      actionLabel: undo == null || error != null ? null : 'ביטול',
      onAction: undo == null || error != null ? null : () async => _say(await undo()),
    );
  }

  Future<void> read() async => _say(await (chat.unread ? _list.seen(chat.id) : _list.mark(chat.id, unread: true)));

  Future<void> pin() async => _say(await _list.mark(chat.id, pinned: !pinned));

  Future<void> mute() async {
    final on = !muted;
    _say(await _list.mark(chat.id, muted: on), done: on ? 'לא תקבלו התראות על הודעות בשיחה הזאת' : 'ההתראות על השיחה הזאת חזרו');
  }

  /// The way back is offered at once, before the server has answered: the row is already gone.
  Future<void> archive() async {
    final on = !chat.archived;
    final sent = _list.mark(chat.id, archived: on);
    _say(null, done: on ? 'השיחה הועברה לארכיון' : 'השיחה חזרה לרשימה', undo: () => _list.mark(chat.id, archived: !on));
    final error = await sent;
    if (error != null) _say(error);
  }

  /// To staff, or back to the bot. When the customer waits for an answer, whether the bot gives it now is asked first.
  Future<void> handOver() async {
    final id = chat.id, now = DateTime.now(), until = chat.pausedUntil;
    if (chat.botActive) {
      return _say(
        await runOnChat(_app, id, (r) => r.takeOver(id)),
        done: 'השיחה אצלכם',
        undo: () => runOnChat(_app, id, (r) => r.resume(id, answerNow: false)),
      );
    }
    if (chat.lastMessageSender == MessageSender.client && chat.windowOpen(now)) {
      await showResumeBotSheet(context, chat: chat);
      return;
    }
    _say(
      await runOnChat(_app, id, (r) => r.resume(id, answerNow: false)),
      done: 'השיחה חזרה לבוט',
      undo: () => runOnChat(_app, id, (r) => chat.paused && until != null && until.isAfter(DateTime.now()) ? r.pause(id, until) : r.takeOver(id)),
    );
  }

  /// A finger moving left: read or unread at a full pull, and the pin.
  List<PullAction> get left => [
    PullAction(label: chat.unread ? 'נקרא' : 'לא נקרא', icon: chat.unread ? AppIcons.markRead : AppIcons.markUnread, onDone: read, early: true),
    if (!chat.putAway) PullAction(label: pinned ? 'שחרור' : 'הצמדה', icon: pinned ? AppIcons.pinOff : AppIcons.pin, onDone: pin),
  ];

  /// A finger moving right: to the archive and back at a full pull, and who answers. [leaves] says that the row is not
  /// in this list once it is done.
  List<PullAction> right({required bool leaves}) => [
    if (chat.archived || !chat.putAway)
      PullAction(label: chat.archived ? 'החזרה' : 'לארכיון', icon: chat.archived ? AppIcons.unarchive : AppIcons.archive, onDone: archive, leaves: leaves),
    if (!chat.blocked) PullAction(label: chat.botActive ? 'לצוות' : 'לבוט', icon: chat.botActive ? AppIcons.user : AppIcons.bot, onDone: handOver),
  ];

  /// Everything, for the menu.
  List<AppMenuEntry> menu(VoidCallback open) => [
    AppMenuEntry(label: 'פתיחת השיחה', icon: AppIcons.chat, onSelected: open),
    AppMenuEntry(label: chat.unread ? 'סימון כנקרא' : 'סימון כלא נקרא', icon: chat.unread ? AppIcons.markRead : AppIcons.markUnread, onSelected: read),
    if (!chat.putAway) AppMenuEntry(label: pinned ? 'ביטול ההצמדה' : 'הצמדה למעלה', icon: pinned ? AppIcons.pinOff : AppIcons.pin, onSelected: pin),
    AppMenuEntry(label: muted ? 'ביטול ההשתקה' : 'השתקה', icon: muted ? AppIcons.bell : AppIcons.bellOff, onSelected: mute),
    if (!chat.blocked)
      AppMenuEntry(label: chat.botActive ? 'קחו את השיחה' : 'החזרה לבוט', icon: chat.botActive ? AppIcons.user : AppIcons.bot, onSelected: handOver),
    AppMenuEntry(label: 'כרטיס הלקוח', icon: AppIcons.contacts, onSelected: () => AppLinks.customer(context, chat.customerId)),
    if (context.onDesk)
      AppMenuEntry(label: 'העתקת הטלפון', icon: AppIcons.copy, onSelected: () => copyText(context, chat.customerPhone, done: 'הטלפון הועתק')),
    if (chat.archived || !chat.putAway)
      AppMenuEntry(label: chat.archived ? 'החזרה מהארכיון' : 'העברה לארכיון', icon: chat.archived ? AppIcons.unarchive : AppIcons.archive, onSelected: archive),
    if (chat.blocked)
      AppMenuEntry(label: 'ביטול חסימת הלקוח', icon: AppIcons.user, onSelected: () => unblockCustomer(context, chatId: chat.id))
    else
      AppMenuEntry(label: 'חסימת הלקוח', icon: AppIcons.userBlock, danger: true, onSelected: () => confirmBlockCustomer(context, chatId: chat.id)),
  ];
}

/// A row of the inbox with what can be done to it: pulled aside or held with a finger, and on a computer the right mouse
/// button and the buttons that show under the mouse.
class InboxRow extends ConsumerStatefulWidget {
  const InboxRow({super.key, required this.chat, required this.now, this.cardWaiting = false, this.selected = false, this.closesGroup = false, this.searching = false, required this.onOpen});

  final ChatSummary chat;
  final DateTime now;
  final bool cardWaiting;
  final bool selected;

  /// The last of the pinned ones.
  final bool closesGroup;

  /// Among the results of a search, where what is put away shows too.
  final bool searching;
  final VoidCallback onOpen;

  @override
  ConsumerState<InboxRow> createState() => _InboxRowState();
}

class _InboxRowState extends ConsumerState<InboxRow> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    ref.watch(myStaffIdProvider);
    final chat = widget.chat, desk = context.onDesk;
    final actions = ChatRowActions(context, chat);
    final row = ChatRow(
      chat: chat,
      now: widget.now,
      cardWaiting: widget.cardWaiting,
      selected: widget.selected,
      closesGroup: widget.closesGroup,
      tools: desk && _hover ? _tools(actions) : null,
      onTap: widget.onOpen,
    );
    if (desk) {
      return MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: AppContextMenu(entries: actions.menu(widget.onOpen), child: row),
      );
    }
    return AppPullRow(
      left: actions.left,
      right: actions.right(leaves: !widget.searching),
      child: AppLift(entries: () => actions.menu(widget.onOpen), inset: 10, radius: 18, child: row),
    );
  }

  Widget _tools(ChatRowActions actions) {
    final chat = widget.chat;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppIconButton(icon: chat.unread ? AppIcons.markRead : AppIcons.markUnread, onPressed: actions.read, semanticLabel: chat.unread ? 'סימון כנקרא' : 'סימון כלא נקרא'),
        if (!chat.putAway)
          AppIconButton(icon: actions.pinned ? AppIcons.pinOff : AppIcons.pin, onPressed: actions.pin, semanticLabel: actions.pinned ? 'ביטול ההצמדה' : 'הצמדה למעלה'),
        if (chat.archived || !chat.putAway)
          AppIconButton(icon: chat.archived ? AppIcons.unarchive : AppIcons.archive, onPressed: actions.archive, semanticLabel: chat.archived ? 'החזרה מהארכיון' : 'העברה לארכיון'),
      ],
    );
  }
}
