import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/routing/back_navigation.dart';
import '../../../core/routing/list_offset.dart';
import '../../../core/routing/route_guard.dart' show Paths;
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../customers/widgets/customer_widgets.dart' show LoadMoreFooter;
import '../../settings/settings_paths.dart';
import '../../settings/state/settings_state.dart' show settingsViewerProvider;
import '../../settings/widgets/settings_workspace.dart' show openSettingsPage;
import '../state/past_chats_state.dart';
import '../widgets/past_chat_row.dart';
import 'past_chat_screen.dart';

/// "היסטוריה": the WhatsApp chats from before the studio worked here, the newest first, with a search. One that comes back
/// to life leaves for the inbox by itself.
///
/// On a computer the open chat ([selectedId], from the address) stands beside the list.
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key, this.selectedId});

  final String? selectedId;

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  late final _search = TextEditingController(text: ref.read(pastQueryProvider));
  late final _offset = ref.read(listOffsetProvider(Paths.history));
  late final ScrollController _scroll = ScrollController(initialScrollOffset: _offset.value)..addListener(() => _offset.value = _scroll.offset);
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  /// The server does the searching, so wait for a pause in typing before asking.
  void _onSearch(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) ref.read(pastQueryProvider.notifier).set(text);
    });
  }

  void _clearSearch() {
    _debounce?.cancel();
    _search.clear();
    ref.read(pastQueryProvider.notifier).set('');
  }

  void _open(String id) {
    final path = '${Paths.history}/$id';
    AppMotion.isWide(context) ? context.go(path) : context.push(path);
  }

  Widget _body(BuildContext context) {
    final list = ref.watch(pastChatsProvider);
    final state = list.value;
    final notifier = ref.read(pastChatsProvider.notifier);
    if (state == null && list.hasError) {
      final network = list.error is AppError && (list.error! as AppError).code == AppError.network.code;
      return Center(
        child: AppEmptyState(
          icon: AppIcons.alertCircle,
          title: 'לא הצלחנו לטעון את ההיסטוריה',
          description: network ? 'אין חיבור לשרת. בדקו את החיבור ונסו שוב.' : 'יש בעיה בחיבור לשרת. נסו שוב.',
          tells: network,
          actionLabel: 'ניסיון חוזר',
          onAction: () => ref.invalidate(pastChatsProvider),
        ),
      );
    }
    if (state == null) return const AppLoading();
    if (state.chats.isEmpty) {
      if (ref.watch(pastQueryProvider).isNotEmpty) {
        return Center(
          child: AppEmptyState(
            icon: AppIcons.search,
            title: 'לא נמצאו תוצאות',
            description: 'נסו שם או מספר אחר.',
            actionLabel: 'ניקוי החיפוש',
            onAction: _clearSearch,
          ),
        );
      }
      final admin = ref.watch(settingsViewerProvider).isAdmin;
      return Center(
        child: AppEmptyState(
          icon: AppIcons.archive,
          title: 'אין שיחות בהיסטוריה',
          description: 'כאן יחכו השיחות מוואטסאפ מלפני INKMIND.',
          tells: true,
          actionLabel: admin ? 'הבאת שיחות מקובץ' : null,
          onAction: admin ? () => openSettingsPage(context, SettingsPaths.pastChats) : null,
          primary: true,
        ),
      );
    }
    final now = DateTime.now(), chats = state.chats;
    Widget row(int i) =>
        PastChatRow(key: ValueKey(chats[i].id), chat: chats[i], now: now, selected: chats[i].id == widget.selectedId, onTap: () => _open(chats[i].id));
    final more = state.hasMore ? LoadMoreFooter(key: ValueKey(chats.length), failed: state.moreFailed, onLoad: notifier.loadMore) : null;
    final Widget rows = AppMotion.isWide(context)
        ? PagedList(
            count: chats.length,
            extent: 61,
            keyOf: (i) => chats[i].id,
            resetKey: ref.watch(pastQueryProvider),
            position: _offset.page,
            reveal: widget.selectedId,
            more: more,
            itemBuilder: (_, i) => row(i),
          )
        : AppRefresh(
            onRefresh: notifier.refresh,
            child: ListView.builder(
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: chats.length + (more == null ? 0 : 1),
              itemBuilder: (_, i) => i == chats.length ? more : row(i),
            ),
          );
    return Opacity(opacity: list.isLoading ? 0.5 : 1, child: rows);
  }

  @override
  Widget build(BuildContext context) {
    final wide = AppMotion.isWide(context);
    Widget list(BuildContext context) => Scaffold(
      backgroundColor: context.ground,
      body: Column(
        children: [
          AppTopBar(
            tabs: const [AppTabData('היסטוריה')],
            index: 0,
            onChanged: (_) {},
            // From a chat beside the list, back is to the conversations and not to the chat before it.
            onBack: () => wide ? context.go(Paths.chats) : goBack(context, fallback: Paths.chats),
            search: TopBarSearch(hint: 'חיפוש לפי שם או מספר', controller: _search, onChanged: _onSearch),
            actions: [
              if (ref.watch(settingsViewerProvider).isAdmin)
                AppButton(label: 'הבאת שיחות', style: AppButtonStyle.secondary, size: AppButtonSize.small, onPressed: () => openSettingsPage(context, SettingsPaths.pastChats)),
            ],
          ),
          Expanded(child: UnderTopBar(child: _body(context))),
        ],
      ),
    );
    if (!wide) return list(context);
    final id = widget.selectedId;
    return Scaffold(
      backgroundColor: context.ground,
      body: DeskPage(
        child: DeskPair(
          list: Builder(builder: list),
          detail: id == null
              ? const DeskNothingOpen(icon: AppIcons.archive, text: 'בחרו שיחה', description: 'השיחה מוואטסאפ תיפתח כאן, ומכאן אפשר לחדש אותה.')
              : PastChatScreen(key: ValueKey(id), id: id, embedded: true),
        ),
      ),
    );
  }
}
