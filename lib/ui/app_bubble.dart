import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_message_mark.dart';
import 'app_message_touch.dart';
import 'app_messaging.dart';
import 'motion/message_ink.dart';

final _strongLetter = RegExp('[A-Za-z\u00C0-\u024F\u0400-\u04FF]|[\u0590-\u08FF\uFB1D-\uFEFC]');
final _rtlLetter = RegExp('[\u0590-\u08FF\uFB1D-\uFEFC]');

/// The direction somebody's own words read in, by their first letter: an English message in a Hebrew conversation
/// starts at the left. Null when no letter says, for the direction around it.
TextDirection? wordsDirection(String text) {
  final letter = _strongLetter.firstMatch(text)?.group(0);
  if (letter == null) return null;
  return _rtlLetter.hasMatch(letter) ? TextDirection.rtl : TextDirection.ltr;
}

/// A message bubble in the computer's card look, for words and for media alike: soft and without an outline, with one
/// quiet line at its end that says who wrote, when, and what became of it. Words share that line when there is room.
class DeskBubble extends StatelessWidget {
  /// Words.
  const DeskBubble.words({super.key, required this.sender, required this.time, required String text, this.senderLabel, this.status})
    : child = null,
      width = null,
      full = false,
      caption = text;

  /// A picture, a file or a recording, [width] wide, with an optional [caption] under it.
  const DeskBubble.media({
    super.key,
    required this.sender,
    required this.time,
    required Widget this.child,
    required double this.width,
    this.caption = '',
    this.senderLabel,
    this.status,
    this.full = false,
  });

  final MessageSender sender;
  final String time;
  final Widget? child;
  final double? width;
  final String caption;
  final String? senderLabel;
  final DeliveryStatus? status;

  /// See [BubbleFill.full].
  final bool full;

  static const double maxWidth = 460;
  static const double radius = 18;

  /// Around a picture or a file.
  static const double inset = 6;

  @override
  Widget build(BuildContext context) {
    final tones = BubbleTones.of(context, sender);
    final client = sender == MessageSender.client, status = this.status;
    final line = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            [?senderLabel, time].join(' · '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.caption.copyWith(color: tones.quiet),
          ),
        ),
        if (status != null && !client) ...[
          const SizedBox(width: Space.xs),
          MessageMark(status, color: tones.quiet, ground: tones.ink),
        ],
      ],
    );
    final words = Text(caption, textDirection: wordsDirection(caption), textWidthBasis: TextWidthBasis.longestLine, style: AppText.bodyMedium.copyWith(color: tones.on));
    final media = child, scope = BubbleScope.of(context), quote = scope?.quote;
    final said = Wrap(alignment: WrapAlignment.end, crossAxisAlignment: WrapCrossAlignment.end, spacing: 14, runSpacing: 2, children: [words, line]);
    final Widget content = media == null
        ? Padding(
            padding: const EdgeInsets.fromLTRB(14, 9, 14, 8),
            child: quote == null
                ? said
                : BubbleWords(quote: quote, spacing: 6, children: [QuoteBlock(quote, onPrimary: sender == MessageSender.staff), said]),
          )
        : Padding(
            padding: const EdgeInsets.fromLTRB(inset, inset, inset, Space.sm),
            child: SizedBox(
              width: width,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  media,
                  if (caption.trim().isNotEmpty) Padding(padding: const EdgeInsets.fromLTRB(Space.sm, Space.sm, Space.sm, 0), child: words),
                  const SizedBox(height: Space.xs),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Padding(padding: const EdgeInsets.symmetric(horizontal: Space.sm), child: line),
                  ),
                ],
              ),
            ),
          );
    return Padding(
      // The far side stays open even in a narrow conversation, so it always shows whose side a message is on. Buttons
      // beside the bubble keep it open too.
      padding: EdgeInsetsDirectional.only(start: client || scope != null ? 0 : 40, end: client && scope == null ? 40 : 0),
      child: Align(
        alignment: client ? AlignmentDirectional.centerStart : AlignmentDirectional.centerEnd,
        child: BubbleScope.framed(
          context,
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: maxWidth),
            child: BubbleFill(sender: sender, status: status, radius: radius, full: full, child: content),
          ),
        ),
      ),
    );
  }
}
