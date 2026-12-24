import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../customers/data/customer_models.dart' show Customer;
import '../../customers/state/customers_state.dart' show blacklistProvider;
import '../data/notification_models.dart';
import '../logic/notification_format.dart';
import 'notification_widgets.dart';

/// The columns of the list on a computer; a wider window gives the names more room.
class _Columns {
  _Columns(double width)
    : day = width >= DeskSizes.large ? 150 : (width >= Breakpoints.wide ? 122 : 82),
      when = width >= DeskSizes.large ? 104 : 90,
      who = width >= DeskSizes.large ? 250 : (width >= Breakpoints.wide ? 190 : 138),
      gap = width >= Breakpoints.wide ? 14 : 10;

  factory _Columns.of(BuildContext context) => _Columns(MediaQuery.sizeOf(context).width);

  final double day;
  final double when;
  final double who;
  final double gap;

  static const double dot = 8;
  static const double actions = 2 * Sizes.controlSm;
}

/// The notifications on a computer, on one card: the name of each day stands once at the side, and beside it a line per
/// notification (when, who or what, the text) with its actions at the end, and the same actions on a right click. An
/// unread line has a dot and dark words, a read one steps back. A click on the line opens what it is about.
class NotificationDays extends ConsumerWidget {
  const NotificationDays({
    super.key,
    required this.groups,
    required this.now,
    required this.onOpen,
    required this.onMarkRead,
    required this.onDelete,
  });

  final List<(DayGroup, List<AppNotification>)> groups;
  final DateTime now;
  final ValueChanged<AppNotification> onOpen;
  final ValueChanged<AppNotification> onMarkRead;
  final ValueChanged<AppNotification> onDelete;

  /// Around the days, inside the card.
  static const padding = EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.sm);

  static const double _line = 56;

  /// Between two days: a line with room on both its sides.
  static const double _between = 13;

  /// The height a notification takes, for cutting the list into pages: its line, and over the first one of another day
  /// ([opensDay]) the line between the two.
  static double extentOf({required bool first, required bool opensDay}) => _line + (!first && opensDay ? _between : 0);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final blacklisted = {for (final m in ref.watch(blacklistProvider).value?.values ?? const <Customer>[]) ?m.chatId};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, (group, items)) in groups.indexed) ...[
          if (i > 0) Container(height: 1, margin: const EdgeInsets.symmetric(vertical: (_between - 1) / 2), color: c.borderDefault),
          _Day(
            name: Semantics(
              header: true,
              child: Text(group.label, maxLines: 2, style: AppText.labelLarge.copyWith(color: c.textBrand)),
            ),
            lines: [
              for (final n in items)
                _Line(
                  key: ValueKey(n.id),
                  notification: n,
                  now: now,
                  blacklisted: n.isWhatsApp && blacklisted.contains(conversationOf(n.link)),
                  onOpen: () => onOpen(n),
                  onMarkRead: () => onMarkRead(n),
                  onDelete: () => onDelete(n),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// A day's name beside its lines, with a hairline between the lines.
class _Day extends StatelessWidget {
  const _Day({required this.name, required this.lines});

  final Widget name;
  final List<Widget> lines;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: _Columns.of(context).day,
        height: NotificationDays._line,
        alignment: AlignmentDirectional.centerStart,
        padding: const EdgeInsetsDirectional.only(start: Space.sm),
        child: name,
      ),
      const SizedBox(width: Space.sm),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, line) in lines.indexed) ...[
              if (i > 0) Container(height: 1, margin: const EdgeInsets.symmetric(horizontal: Space.sm), color: context.colors.borderHair),
              ConstrainedBox(
                constraints: BoxConstraints(minHeight: NotificationDays._line - (i > 0 ? 1 : 0)),
                child: line,
              ),
            ],
          ],
        ),
      ),
    ],
  );
}

class _Line extends StatelessWidget {
  const _Line({
    super.key,
    required this.notification,
    required this.now,
    required this.blacklisted,
    required this.onOpen,
    required this.onMarkRead,
    required this.onDelete,
  });

  final AppNotification notification;
  final DateTime now;
  final bool blacklisted;
  final VoidCallback onOpen;
  final VoidCallback onMarkRead;
  final VoidCallback onDelete;

  static final _phone = RegExp(r'^[+\d]');
  static final _letter = RegExp(r'\p{L}', unicode: true);

  /// The words of a name that have letters: a sign or an emoji is nobody's initial.
  static String _lettered(String title) => _phone.hasMatch(title) ? title : title.split(RegExp(r'\s+')).where(_letter.hasMatch).join(' ');

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final n = notification;
    final unread = !n.read;
    final columns = _Columns.of(context);
    final title = n.title.trim();
    final message = _CutText(
      n.message,
      style: AppText.bodySmall.copyWith(color: unread ? c.textPrimary : c.textTertiary, height: 1.35),
    );
    return AppContextMenu(
      entries: [
        if (appRouteForLink(n.link) != null) AppMenuEntry(label: 'פתיחה', icon: AppIcons.forward, onSelected: onOpen),
        if (unread) AppMenuEntry(label: 'סימון כנקראה', icon: AppIcons.check, onSelected: onMarkRead),
        AppMenuEntry(label: 'מחיקה', icon: AppIcons.trash, danger: true, onSelected: onDelete),
      ],
      child: HoverLit(
        builder: (context, lit) => Pressable(
          onTap: onOpen,
          borderRadius: Radii.inner,
          motion: PressMotion.none,
          semanticLabel: [if (unread) 'לא נקראה', if (blacklisted) 'לקוח מושחר', if (title.isNotEmpty) title, n.message].join('. '),
          builder: (_, pressed) => Container(
            padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: 6),
            decoration: BoxDecoration(color: pressed ? c.bgSubtle : null, borderRadius: Radii.circular(Radii.inner)),
            child: Row(
              spacing: columns.gap,
              children: [
                Container(
                  width: _Columns.dot,
                  height: _Columns.dot,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: unread ? c.borderFocus : null),
                ),
                SizedBox(
                  width: columns.when,
                  child: Text(
                    notificationTimeInDay(n.createdAt, now),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.bodySmall.copyWith(fontSize: 13, color: unread ? c.textSecondary : c.textTertiary),
                  ),
                ),
                n.isWhatsApp
                    ? AppAvatar(initials: NotificationRow.initialsFor(_lettered(title)), colorKey: title, blackened: blacklisted)
                    : NotificationIcon(n.type, link: n.link),
                // Without a title the words of the notification take its place.
                if (title.isNotEmpty)
                  SizedBox(
                    width: columns.who,
                    child: _CutText(
                      title,
                      direction: _phone.hasMatch(title) ? TextDirection.ltr : null,
                      style: AppText.labelMedium.copyWith(
                        color: unread ? c.textPrimary : c.textSecondary,
                        fontWeight: unread ? FontWeight.w600 : FontWeight.w500,
                        height: 1.35,
                      ),
                    ),
                  ),
                Expanded(child: message),
                SizedBox(
                  width: _Columns.actions,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (unread) AppIconButton(icon: AppIcons.check, onPressed: onMarkRead, semanticLabel: 'סימון כנקראה', quiet: !lit),
                      AppIconButton(icon: AppIcons.trash, onPressed: onDelete, semanticLabel: 'מחיקה', quiet: !lit),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Up to two lines of somebody's words, at the line's start whatever language they are in. When they are cut, the mouse
/// over them shows the rest.
class _CutText extends StatelessWidget {
  const _CutText(this.text, {required this.style, this.direction});

  final String text;
  final TextStyle style;

  /// Null for the direction the words themselves read in.
  final TextDirection? direction;

  @override
  Widget build(BuildContext context) {
    // The server may send a list, a name on each line: two lines hold more of it when it runs on.
    final flat = text.trim().replaceAll(RegExp(r'\s+'), ' ');
    final way = direction ?? wordsDirection(flat) ?? Directionality.of(context);
    final start = Directionality.of(context) == TextDirection.rtl ? TextAlign.right : TextAlign.left;
    return LayoutBuilder(
      builder: (context, box) {
        final painter = TextPainter(
          text: TextSpan(text: flat, style: DefaultTextStyle.of(context).style.merge(style)),
          textDirection: way,
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: 2,
        )..layout(maxWidth: box.maxWidth);
        final cut = painter.didExceedMaxLines;
        painter.dispose();
        final words = Text(flat, maxLines: 2, overflow: TextOverflow.ellipsis, textDirection: way, textAlign: start, style: style);
        if (!cut) return words;
        return Tooltip(
          message: text.trim(),
          excludeFromSemantics: true,
          waitDuration: const Duration(milliseconds: 500),
          constraints: const BoxConstraints(maxWidth: 420),
          child: words,
        );
      },
    );
  }
}

/// The list while it loads for the first time.
class NotificationDaysSkeleton extends StatelessWidget {
  const NotificationDaysSkeleton({super.key});

  static const _names = [84.0, 121.0, 98.0, 135.0, 112.0];
  static const _words = [0.34, 0.57, 0.40, 0.63, 0.46];

  @override
  Widget build(BuildContext context) {
    final columns = _Columns.of(context);
    return LayoutBuilder(
      builder: (context, box) => Padding(
        padding: NotificationDays.padding,
        child: _Day(
          name: const AppSkeleton.line(width: 48),
          lines: [
            for (var i = 0; i < ((box.maxHeight - NotificationDays.padding.vertical) / NotificationDays._line).floor(); i++)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Space.sm),
                child: Row(
                  spacing: columns.gap,
                  children: [
                    const SizedBox(width: _Columns.dot),
                    SizedBox(
                      width: columns.when,
                      child: const Align(alignment: AlignmentDirectional.centerStart, child: AppSkeleton(width: 62, height: 11)),
                    ),
                    i % 3 == 2 ? const AppSkeleton(width: 40, height: 40, radius: Radii.md) : const AppSkeleton.circle(),
                    SizedBox(
                      width: columns.who,
                      child: Align(alignment: AlignmentDirectional.centerStart, child: AppSkeleton.line(width: _names[i % _names.length])),
                    ),
                    Expanded(
                      child: FractionallySizedBox(
                        alignment: AlignmentDirectional.centerStart,
                        widthFactor: _words[i % _words.length],
                        child: const AppSkeleton(height: 12),
                      ),
                    ),
                    const SizedBox(width: _Columns.actions),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
