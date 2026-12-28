import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../settings/widgets/settings_frame.dart' show SettingsColumn;
import '../logic/import_choice.dart';
import '../logic/past_words.dart';
import '../modals/peek_sheet.dart';
import '../state/import_state.dart';
import 'action_foot.dart';
import 'import_frame.dart';

/// "Which chats?": those that read like a conversation with a customer are ticked, the rest are not, and one tap on a
/// group's heading turns the whole of it. The bar at the foot always says how many come and how many stay.
class ImportChatsStep extends ConsumerStatefulWidget {
  const ImportChatsStep({super.key});

  @override
  ConsumerState<ImportChatsStep> createState() => _ImportChatsStepState();
}

class _ImportChatsStepState extends ConsumerState<ImportChatsStep> {
  final _search = TextEditingController();
  final _pages = PagedListPosition();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(ImportCandidate c, String query, String digits) =>
      query.isEmpty || c.chat.title.toLowerCase().contains(query) || digits.isNotEmpty && c.chat.phone.contains(digits);

  Future<void> _peek(ImportCandidate c) async {
    final import = ref.read(importProvider.notifier);
    final bring = await showPeekSheet(context, chat: c.chat, picked: ref.read(importProvider).picked(c));
    if (bring != null) import.pick([c], on: bring);
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(importProvider);
    final import = ref.read(importProvider.notifier);
    final query = _search.text.trim().toLowerCase();
    // Numbers are kept with the country code and typed without it.
    final digits = RegExp(r'^[\d\s+()-]+$').hasMatch(query) ? query.replaceAll(RegExp(r'\D'), '').replaceFirst(RegExp('^0'), '') : '';
    final likely = <ImportCandidate>[], others = <ImportCandidate>[];
    for (final c in s.candidates) {
      if (_matches(c, query, digits)) (c.likely ? likely : others).add(c);
    }
    final now = DateTime.now();

    Widget heading(String title, List<ImportCandidate> group, {String? detail}) {
      final all = group.every(s.picked);
      return _GroupHeading(
        title: '$title (${formatAmount(group.length)})',
        detail: detail,
        action: all ? 'לבטל את כולן' : 'לסמן את כולן',
        onAction: () => import.pick(group, on: !all),
      );
    }

    final rows = <(Object, Widget Function())>[
      for (final (id, group, head) in [
        ('likely', likely, () => heading('נראות כמו לקוחות', likely)),
        ('others', others, () => heading('כל השאר', others, detail: 'לא מצאנו בהן מילים של סטודיו, כמו קעקוע או מקדמה.')),
      ])
        if (group.isNotEmpty) ...[
          (id, head),
          for (final c in group)
            (
              c.chat.phone,
              () => _CandidateRow(
                candidate: c,
                picked: s.picked(c),
                now: now,
                onChanged: (on) => import.pick([c], on: on),
                onPeek: () => _peek(c),
              ),
            ),
        ],
    ];

    const headline = ImportHeadline('אילו שיחות להביא?', detail: 'סימנו את מי שנראה כמו לקוח.');
    final search = AppSearchField(hint: 'חיפוש לפי שם או מספר', controller: _search, onChanged: (_) => setState(() {}));
    final head = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StageStepper(labels: importSteps, current: 3),
        const SizedBox(height: Space.xl),
        // Side by side on a computer, so that a page of the list holds more chats.
        if (context.onCard) Row(spacing: Space.xl, children: [const Expanded(child: headline), Expanded(child: search)]) else ...[headline, const SizedBox(height: Space.lg), search],
        if (rows.isEmpty) const Padding(padding: EdgeInsets.symmetric(vertical: Space.xxl), child: AppEmptyState(icon: AppIcons.search, title: 'לא נמצאו שיחות', description: 'נסו שם או מספר אחר.')),
      ],
    );
    final count = s.chosen.length, left = s.candidates.length - count;
    final foot = ActionFoot(
      note: count == 0
          ? 'סמנו לפחות שיחה אחת'
          : left == 0
          ? 'כל השיחות מהתקופה מסומנות'
          : left == 1
          ? 'שיחה אחת לא מסומנת ולא תעלה'
          : '${chatsCount(left)} לא מסומנות ולא יעלו',
      label: count == 0 ? 'הבאת השיחות' : 'הבאת ${chatsCount(count)}',
      onPressed: count == 0 ? null : (_) => import.send(),
    );

    if (context.onCard) {
      return Column(
        children: [
          SettingsColumn(child: Padding(padding: const EdgeInsets.only(top: Space.sm), child: head)),
          Expanded(
            child: rows.isEmpty
                ? const SizedBox.shrink()
                : SettingsColumn(
                    child: FlushRows(
                      child: PagedList(
                        count: rows.length,
                        extent: 61,
                        keyOf: (i) => rows[i].$1,
                        resetKey: query,
                        position: _pages,
                        itemBuilder: (_, i) => rows[i].$2(),
                      ),
                    ),
                  ),
          ),
          foot,
        ],
      );
    }
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.only(top: Space.lg, bottom: Space.lg),
            itemCount: rows.length + 1,
            itemBuilder: (_, i) => i == 0
                ? Padding(padding: const EdgeInsets.symmetric(horizontal: Space.lg), child: head)
                : KeyedSubtree(key: ValueKey(rows[i - 1].$1), child: rows[i - 1].$2()),
          ),
        ),
        foot,
      ],
    );
  }
}

/// A group's name with how many are in it, and the words that tick or untick all of it.
class _GroupHeading extends StatelessWidget {
  const _GroupHeading({required this.title, required this.detail, required this.action, required this.onAction});

  final String title;
  final String? detail;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(context.onCard ? 0 : Space.lg, Space.xl, context.onCard ? 0 : Space.lg, Space.xs),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          spacing: Space.md,
          children: [
            Expanded(child: Text(title, style: AppText.titleSmall.copyWith(color: context.colors.textBrand))),
            AppButton(label: action, style: AppButtonStyle.secondary, size: AppButtonSize.small, onPressed: onAction),
          ],
        ),
        if (detail != null) Text(detail!, style: context.under.copyWith(color: context.colors.textSecondary)),
      ],
    ),
  );
}

/// A chat of the file: the box, who, the last thing written, and a look inside. The whole row ticks it.
class _CandidateRow extends StatelessWidget {
  const _CandidateRow({required this.candidate, required this.picked, required this.now, required this.onChanged, required this.onPeek});

  final ImportCandidate candidate;
  final bool picked;
  final DateTime now;
  final ValueChanged<bool> onChanged;
  final VoidCallback onPeek;

  @override
  Widget build(BuildContext context) {
    final chat = candidate.chat, last = chat.messages.last;
    return Semantics(
      checked: picked,
      child: AppListRow(
        leading: IgnorePointer(child: ExcludeSemantics(child: AppCheckbox(value: picked, onChanged: (_) {}))),
        title: chat.title,
        subtitle: '${pastTime(last.sentAt, now)} · ${lastLine(last)}',
        // There is one in every row, so on a phone it is quiet: a filled one would shout over the button that brings them.
        trailing: AppButton(
          label: 'הצצה',
          icon: AppIcons.eye,
          style: context.onCard ? AppButtonStyle.secondary : AppButtonStyle.tertiary,
          size: AppButtonSize.small,
          onPressed: onPeek,
        ),
        onTap: () => onChanged(!picked),
      ),
    );
  }
}
