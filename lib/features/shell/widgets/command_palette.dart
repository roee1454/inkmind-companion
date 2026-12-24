import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../chats/state/chats_state.dart';
import '../../customers/state/customers_state.dart';
import '../../projects/state/projects_state.dart';
import '../../settings/settings_paths.dart';
import '../../../core/auth/session_controller.dart' show isAdminProvider;
import '../destinations.dart';

/// One thing the palette can open.
class PaletteItem {
  const PaletteItem({required this.icon, required this.title, this.subtitle, required this.path, required this.kind});
  final AppGlyph icon;
  final String title;
  final String? subtitle;
  final String path;

  /// "עמוד", "שיחה", "פרויקט", "לקוח", shown at the end of the row.
  final String kind;

  bool matches(String q, String digits) {
    if (q.isEmpty) return true;
    final hay = '$title ${subtitle ?? ''}'.toLowerCase();
    if (hay.contains(q)) return true;
    return digits.length >= 3 && (subtitle ?? '').replaceAll(RegExp(r'\D'), '').contains(digits);
  }
}

const _settingsPages = [
  ('וואטסאפ', SettingsPaths.whatsapp),
  ('יומן גוגל', SettingsPaths.calendar),
  ('עוזרי AI', SettingsPaths.ai),
  ('עלויות חודשיות', SettingsPaths.costs),
  ('בוט לקוחות', SettingsPaths.customerBot),
  ('מעקב לקוחות', SettingsPaths.tracking),
  ('הרשאות', SettingsPaths.permissions),
];

/// What the palette offers for [query]: the pages first, then conversations, projects and customers already loaded on
/// this device. An empty query lists the pages.
List<PaletteItem> paletteResults(WidgetRef ref, String query) {
  final q = query.trim().toLowerCase();
  final digits = q.replaceAll(RegExp(r'\D'), '');
  final pages = [
    for (final d in listedDestinations(admin: ref.read(isAdminProvider))) PaletteItem(icon: d.icon, title: d.label, path: d.path, kind: 'עמוד'),
    for (final (label, path) in _settingsPages) PaletteItem(icon: AppIcons.settings, title: label, subtitle: 'הגדרות', path: path, kind: 'עמוד'),
  ];
  if (q.isEmpty) return pages;
  final chats = ref.read(chatListProvider).value?.chats ?? const [];
  final projects = ref.read(projectBoardProvider).value?.board.projects ?? const [];
  final customers = ref.read(customerListProvider).value?.items ?? const [];
  Iterable<PaletteItem> take(Iterable<PaletteItem> items, int n) => items.where((i) => i.matches(q, digits)).take(n);
  return [
    ...take(pages, 5),
    ...take([
      for (final c in chats) PaletteItem(icon: AppIcons.chat, title: c.customerName, subtitle: c.customerPhone, path: '/chats/${c.id}', kind: 'שיחה'),
    ], 5),
    ...take([
      for (final p in projects)
        PaletteItem(icon: AppIcons.folder, title: p.title, subtitle: (p.customerName ?? '').trim().isEmpty ? p.customerPhone : p.customerName, path: '/projects/${p.projectId}', kind: 'פרויקט'),
    ], 5),
    ...take([
      for (final c in customers)
        PaletteItem(icon: AppIcons.user, title: (c.name ?? '').trim().isEmpty ? c.phone : c.name!, subtitle: c.phone, path: '/customers/${c.id}', kind: 'לקוח'),
    ], 5),
  ];
}

/// Ctrl+K (⌘K on a Mac) on a computer: one field that finds a page, a conversation, a project or a customer, and opens
/// it. The arrow keys move through the results, Enter opens the chosen one and Esc closes. In the looks that flow it
/// swells out of the button that opened it, or out of [commandPaletteButton] when the keys did.
Future<void> showCommandPalette(BuildContext context, {required ValueChanged<String> onOpen}) {
  final from = PressTouch.recent ?? _paletteButton();
  return showDialog<void>(
    context: context,
    barrierColor: context.colors.bgOverlay,
    animationStyle: InkSwell.routeStyle(context),
    builder: (_) => _Palette(onOpen: onOpen, from: from),
  );
}

/// The key of the button on the home page that opens the palette.
final commandPaletteButton = GlobalKey(debugLabel: 'command palette button');

/// The middle of that button, when its page is the one on the screen.
Offset? _paletteButton() {
  final context = commandPaletteButton.currentContext, box = context?.findRenderObject();
  if (context == null || box is! RenderBox || !box.hasSize || !TickerMode.valuesOf(context).enabled) return null;
  return box.localToGlobal(box.size.center(Offset.zero));
}

class _Palette extends ConsumerStatefulWidget {
  const _Palette({required this.onOpen, this.from});
  final ValueChanged<String> onOpen;
  final Offset? from;

  @override
  ConsumerState<_Palette> createState() => _PaletteState();
}

class _PaletteState extends ConsumerState<_Palette> {
  final _query = TextEditingController();
  final _rows = <int, GlobalKey>{};
  var _index = 0;

  GlobalKey _rowKey(int i) => _rows.putIfAbsent(i, GlobalKey.new);

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _open(PaletteItem item) {
    Navigator.of(context).pop();
    widget.onOpen(item.path);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final results = paletteResults(ref, _query.text);
    final index = results.isEmpty ? 0 : _index.clamp(0, results.length - 1);
    void move(int by) {
      if (results.isEmpty) return;
      setState(() => _index = (index + by) % results.length);
      // Keep the chosen row in sight when the arrows walk past the visible ones.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final row = _rows[_index]?.currentContext;
        if (row == null || !row.mounted) return;
        Scrollable.ensureVisible(
          row,
          alignmentPolicy: by > 0 ? ScrollPositionAlignmentPolicy.keepVisibleAtEnd : ScrollPositionAlignmentPolicy.keepVisibleAtStart,
        );
      });
    }

    return DeskScope(
      desk: Desk.card,
      child: Align(
        alignment: const Alignment(0, -0.6),
        child: InkSwell(
          color: c.bgSurface,
          radius: Radii.xl,
          from: widget.from,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560, maxHeight: 560),
            child: CallbackShortcuts(
              bindings: {
                const SingleActivator(LogicalKeyboardKey.arrowDown): () => move(1),
                const SingleActivator(LogicalKeyboardKey.arrowUp): () => move(-1),
                const SingleActivator(LogicalKeyboardKey.enter): () {
                  if (results.isNotEmpty) _open(results[index]);
                },
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: DeskSizes.edge),
                    child: AppSearchField(
                      bare: true,
                      hint: 'חיפוש עמוד, שיחה, פרויקט או לקוח',
                      controller: _query,
                      autofocus: true,
                      onChanged: (_) => setState(() => _index = 0),
                    ),
                  ),
                  Container(height: 1, color: c.borderHair),
                  Flexible(
                    child: results.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(Space.xl),
                            child: Text('לא נמצא דבר. נסו שם או טלפון אחרים.', textAlign: TextAlign.center, style: AppText.bodyMedium.copyWith(color: c.textTertiary)),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            padding: const EdgeInsets.symmetric(vertical: Space.sm),
                            itemCount: results.length,
                            itemBuilder: (_, i) {
                              final r = results[i];
                              return AppListRow(
                                key: _rowKey(i),
                                title: r.title,
                                subtitle: r.subtitle,
                                selected: i == index,
                                dense: true,
                                showDivider: false,
                                leading: AppGlyphIcon(r.icon, size: 20, color: c.textBrand),
                                trailing: Text(r.kind, style: AppText.caption.copyWith(color: c.textTertiary)),
                                onTap: () => _open(r),
                              );
                            },
                          ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: DeskSizes.edge, vertical: 10),
                    color: c.bgCanvas,
                    child: Text('↑ ↓ לבחירה · Enter לפתיחה · Esc לסגירה', style: AppText.caption.copyWith(color: c.textTertiary)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
