import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';

/// Something in the conversation that waits for the staff: the bot's call, a customer's question, a decision card.
class WaitingItem {
  const WaitingItem({
    required this.id,
    required this.icon,
    this.tone = MarkTone.neutral,
    required this.title,
    required this.text,
    this.onWhy,
    this.action,
    this.second,
    this.onOpen,
    this.busy = false,
  });

  final String id;
  final AppGlyph icon;

  /// Red for a customer who waits for a person, amber for what should be looked at; the rest read alike.
  final MarkTone tone;
  final String title;
  final String text;

  /// Says why the bot called, from a link at the end of [text].
  final VoidCallback? onWhy;
  final (String, VoidCallback)? action;
  final (String, VoidCallback)? second;

  /// All the details and the other ways to decide.
  final VoidCallback? onOpen;
  final bool busy;
}

/// Everything that waits in a conversation, in one tile above the composer, on a computer. The first has the view's one
/// filled button, unless something else on the page is about to be sent ([soft]).
class WaitingList extends StatefulWidget {
  const WaitingList({super.key, required this.items, this.soft = false});

  final List<WaitingItem> items;
  final bool soft;

  @override
  State<WaitingList> createState() => _WaitingListState();
}

class _WaitingListState extends State<WaitingList> {
  static const _shown = 3;
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final items = widget.items;
    final more = items.length - _shown;
    final visible = _all || more <= 0 ? items : items.take(_shown).toList();
    return Container(
      // The conversation itself keeps most of the window; a longer list scrolls.
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.36),
      decoration: BoxDecoration(color: context.inset, borderRadius: Radii.circular(Radii.inner)),
      child: SingleChildScrollView(
        primary: false,
        padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.xs),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, item) in visible.indexed) ...[
              if (i > 0) Container(height: 1, color: c.borderDefault),
              _WaitingRow(key: ValueKey(item.id), item: item, lead: i == 0 && !widget.soft),
            ],
            if (more > 0) ...[
              Container(height: 1, color: c.borderDefault),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AppLinkText(
                    _all
                        ? 'הצגת פחות'
                        : more == 1
                        ? 'עוד החלטה אחת מחכה'
                        : 'עוד $more החלטות מחכות',
                    onTap: () => setState(() => _all = !_all),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _WaitingRow extends StatelessWidget {
  const _WaitingRow({super.key, required this.item, required this.lead});

  final WaitingItem item;
  final bool lead;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, ink) = switch (item.tone) {
      MarkTone.danger => (c.bgDangerSubtle, c.textDanger),
      MarkTone.warning => (c.bgWarningSubtle, c.textWarning),
      _ => (c.bgAccentSubtle, c.textBrand),
    };
    final text = AppText.bodySmall.copyWith(color: c.textSecondary);
    final buttons = [
      if (item.action case (final label, final run))
        AppButton(label: label, size: AppButtonSize.small, style: lead ? AppButtonStyle.primary : AppButtonStyle.secondary, loading: item.busy, onPressed: item.busy ? null : run),
      if (item.second case (final label, final run))
        AppButton(label: label, size: AppButtonSize.small, style: AppButtonStyle.secondary, onPressed: item.busy ? null : run),
    ];
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textDirection: wordsDirection(item.title),
          style: AppText.labelLarge.copyWith(color: c.textPrimary),
        ),
        if (item.text.isNotEmpty || item.onWhy != null)
          item.onWhy == null
              ? Text(item.text, maxLines: 3, overflow: TextOverflow.ellipsis, style: text)
              : Text.rich(
                  TextSpan(
                    text: '${item.text} ',
                    children: [
                      WidgetSpan(
                        alignment: PlaceholderAlignment.baseline,
                        baseline: TextBaseline.alphabetic,
                        child: AppLinkText('למה הבוט פנה אליכם?', onTap: item.onWhy, style: text.copyWith(fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                  style: text,
                ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: LayoutBuilder(
        builder: (_, box) {
          // Buttons beside the words only while the words keep a readable line.
          final under = box.maxWidth < (buttons.length > 1 ? 560 : 380);
          return Row(
            spacing: Space.md,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: bg, borderRadius: Radii.circular(Radii.md)),
                child: AppGlyphIcon(item.icon, size: 20, color: ink),
              ),
              Expanded(
                child: under && buttons.isNotEmpty
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: Space.sm,
                        children: [words, Wrap(spacing: Space.sm, runSpacing: Space.sm, children: buttons)],
                      )
                    : words,
              ),
              if (!under) ...buttons,
              if (item.onOpen != null) AppIconButton(icon: AppIcons.chevronUp, onPressed: item.onOpen, semanticLabel: 'כל הפרטים והאפשרויות'),
            ],
          );
        },
      ),
    );
  }
}
