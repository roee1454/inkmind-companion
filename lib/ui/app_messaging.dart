import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_phone.dart';
import 'app_bubble.dart';
import 'app_button.dart';
import 'app_desk.dart';
import 'app_field.dart';
import 'app_icons.dart';
import 'app_menu.dart';
import 'app_message_touch.dart';
import 'app_voice.dart';
import 'app_glyph.dart';

enum MessageSender { client, bot, staff }

/// One chat message. The client's messages start on the reading side, the
/// studio's (bot and staff) end on the opposite side.
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.text,
    required this.sender,
    required this.time,
    this.delivered = false,
    this.pending = false,
    this.senderLabel,
  });

  final String text;

  /// Who wrote it, above the text: "הבוט" or a staff member's name. Null for the customer.
  final String? senderLabel;
  final MessageSender sender;
  final String time;

  /// Shows the double check on messages the studio sent.
  final bool delivered;

  /// Shows a clock: the message is on its way to the server.
  final bool pending;

  @override
  Widget build(BuildContext context) {
    if (context.onDesk) return DeskBubble.words(sender: sender, time: time, text: text, senderLabel: senderLabel, delivered: delivered, pending: pending);
    final c = context.colors;
    final (Color bg, Color fg, Color meta, bool border) = switch (sender) {
      MessageSender.client => (c.bgSurface, c.textPrimary, c.textTertiary, true),
      MessageSender.bot => (c.bgAccentSubtle, c.textPrimary, c.textSecondary, false),
      MessageSender.staff => (c.actionPrimary, c.textOnPrimary, c.textOnPrimary.withValues(alpha: 0.72), false),
    };
    final quote = BubbleScope.of(context)?.quote;
    return BubbleSide(
      sender: sender,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 270),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: Radii.circular(Radii.lg),
            border: border ? Border.all(color: c.borderDefault) : null,
          ),
          child: BubbleWords(
            quote: quote,
            children: [
              if (senderLabel != null) ...[
                Text(senderLabel!, style: AppText.caption.copyWith(color: meta, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
              ],
              if (quote != null) ...[
                const SizedBox(height: 2),
                QuoteBlock(quote, onPrimary: sender == MessageSender.staff),
                const SizedBox(height: 6),
              ],
              Text(text, style: AppText.bodyMedium.copyWith(color: fg)),
              const SizedBox(height: Space.xs),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(time, style: AppText.caption.copyWith(color: meta)),
                  if (pending && sender != MessageSender.client) ...[
                    const SizedBox(width: Space.xs),
                    AppGlyphIcon(AppIcons.clock, size: 14, color: meta, semanticLabel: 'נשלחת'),
                  ] else if (delivered && sender != MessageSender.client) ...[
                    const SizedBox(width: Space.xs),
                    AppGlyphIcon(AppIcons.checkDouble, size: 14, color: meta),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A small line beside a message that says what happened to it, on the side of its bubble: "השאלה הועברה לצוות" under
/// the customer's question, "תשובה לשאלה: …" above the staff answer. Quiet (caption size, secondary colour), one line.
class MessageNote extends StatelessWidget {
  const MessageNote({super.key, required this.text, required this.side, this.icon = AppIcons.helpCircle});

  final String text;

  /// Whose bubble it belongs to: the customer's start on the reading side, the studio's end on the other.
  final MessageSender side;
  final AppGlyph icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Align(
      alignment: side == MessageSender.client ? AlignmentDirectional.centerStart : AlignmentDirectional.centerEnd,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: context.onDesk ? DeskBubble.maxWidth : 270),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.xs, vertical: Space.xxs),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: Space.xs,
            children: [
              AppGlyphIcon(icon, size: 14, color: c.textTertiary),
              Flexible(
                child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.meta.copyWith(color: c.textSecondary)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Someone's words quoted where they are answered (a sheet): who wrote them, the words on a tinted block with a bar on
/// the reading side, and a line of facts under it. In the computer's card look all three stand on one plain tile.
class QuotedText extends StatelessWidget {
  const QuotedText({super.key, required this.text, this.label, this.meta, this.strong = false});

  final String text;

  /// Above the block: "דנה שאל/ה:".
  final String? label;

  /// Under the block: when, how often, the context.
  final String? meta;

  /// On a computer: the words are what the page is about, and stand out from what is around them.
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (context.onDesk) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: Space.md),
        decoration: BoxDecoration(color: context.inset, borderRadius: Radii.circular(Radii.inner)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.xs,
          children: [
            if (label != null) Text(label!, style: context.under.copyWith(color: c.textSecondary)),
            Text(text, textDirection: wordsDirection(text), style: (strong ? AppText.labelLarge.copyWith(height: 1.5) : AppText.bodyMedium).copyWith(color: c.textPrimary)),
            if ((meta ?? '').isNotEmpty) Text(meta!, style: context.meta.copyWith(color: c.textSecondary)),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Space.xs,
      children: [
        if (label != null) Text(label!, style: AppText.labelMedium.copyWith(color: c.textSecondary)),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(Space.md),
          decoration: BoxDecoration(
            color: c.bgSubtle,
            borderRadius: Radii.circular(Radii.md),
            border: BorderDirectional(start: BorderSide(color: c.borderStrong, width: Strokes.thick)),
          ),
          child: Text(text, style: AppText.bodyMedium.copyWith(color: c.textPrimary)),
        ),
        if ((meta ?? '').isNotEmpty) Text(meta!, style: context.meta.copyWith(color: c.textTertiary)),
      ],
    );
  }
}

/// "The customer is typing" bubble with three pulsing dots.
class TypingIndicator extends StatefulWidget {
  const TypingIndicator({super.key, this.sender = MessageSender.client});

  /// Who is typing: the customer's bubble starts on the reading side, the bot's ends on the studio's side.
  final MessageSender sender;

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator> with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final studio = widget.sender != MessageSender.client;
    final dots = AnimatedBuilder(
      animation: _anim,
      builder: (_, _) => Row(
        mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) const SizedBox(width: Space.xs),
            Opacity(
              opacity: 0.35 + 0.65 * _pulse((_anim.value - i * 0.18) % 1),
              child: Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(color: c.textTertiary, shape: BoxShape.circle),
              ),
            ),
          ],
        ],
      ),
    );
    if (context.onDesk) {
      return Align(
        alignment: studio ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(color: DeskBubble.colors(c, widget.sender).$1, borderRadius: Radii.circular(DeskBubble.radius)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: Space.sm,
            children: [
              if (studio) Text('הבוט מקליד…', style: context.under.copyWith(color: c.textSecondary)),
              dots,
            ],
          ),
        ),
      );
    }
    return Align(
      alignment: studio ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
      child: Container(
        width: studio ? 104 : 56,
        height: studio ? 48 : 36,
        decoration: BoxDecoration(
          color: studio ? c.bgAccentSubtle : c.bgSurface,
          borderRadius: Radii.circular(Radii.lg),
          border: studio ? null : Border.all(color: c.borderDefault),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (studio) ...[
              Text('הבוט מקליד…', style: context.meta.copyWith(color: c.textSecondary)),
              const SizedBox(height: 2),
            ],
            dots,
          ],
        ),
      ),
    );
  }

  /// 0..1 wave, one period per cycle.
  double _pulse(double t) => (math.sin(2 * math.pi * t) + 1) / 2;
}

/// Date label between messages of different days.
class DaySeparator extends StatelessWidget {
  const DaySeparator(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (context.onDesk || context.onPhone) return Center(child: Text(label, style: context.meta.copyWith(color: c.textSecondary)));
    return Center(
      child: Container(
        height: 24,
        padding: const EdgeInsets.symmetric(horizontal: Space.md),
        alignment: Alignment.center,
        decoration: BoxDecoration(color: c.bgSubtle, borderRadius: Radii.circular(Radii.full)),
        child: Text(label, style: context.meta.copyWith(color: c.textSecondary)),
      ),
    );
  }
}

/// Message input: attach, text, send. Send is active once there is text, or once files wait to be sent
/// ([hasAttachments], shown above the bar in an [AttachmentTray]). With [voice], an empty field shows a mic
/// instead: hold it to record a voice note, release to send, slide to cancel or up to lock ([VoiceRecordController]).
class ComposerBar extends StatefulWidget {
  const ComposerBar({
    super.key,
    required this.onSend,
    this.onAttach,
    this.attachMenu = const [],
    this.hint = 'כתבו הודעה…',
    this.enabled = true,
    this.voice,
    this.onVoice,
    this.hasAttachments = false,
    this.onTyped,
    this.focusNode,
  });

  final ValueChanged<String> onSend;
  final VoidCallback? onAttach;

  /// Where to attach from, asked in a menu on the paperclip instead of calling [onAttach] straight away. The paperclip is
  /// off without [onAttach] in both cases.
  final List<AppMenuEntry> attachMenu;
  final String hint;
  final bool enabled;
  final bool hasAttachments;

  /// The microphone; null leaves the composer text only.
  final VoiceCapture? voice;
  final ValueChanged<VoiceClip>? onVoice;

  /// Lets the page put the cursor in the field.
  final FocusNode? focusNode;

  /// Told when the field gets its first words, and when it is empty again.
  final ValueChanged<bool>? onTyped;

  @override
  State<ComposerBar> createState() => _ComposerBarState();
}

class _ComposerBarState extends State<ComposerBar> {
  final TextEditingController _controller = TextEditingController();
  VoiceRecordController? _voice;

  bool get _hasText => _controller.text.trim().isNotEmpty;
  bool get _ready => _hasText || widget.hasAttachments;

  @override
  void initState() {
    super.initState();
    _bindVoice();
  }

  @override
  void didUpdateWidget(ComposerBar old) {
    super.didUpdateWidget(old);
    if (old.voice != widget.voice) {
      _voice?.dispose();
      _bindVoice();
    }
  }

  void _bindVoice() {
    final capture = widget.voice;
    _voice = capture == null
        ? null
        : (VoiceRecordController(
            capture: capture,
            onClip: (clip) => widget.onVoice?.call(clip),
            onMessage: (m) {
              // The words name the phone's settings; a computer has its own.
              if (mounted) showVoiceHint(context, m == VoiceRecordController.noMicrophone && context.onDesk ? 'אין גישה למיקרופון. אפשר לאשר אותה בהגדרות.' : m);
            },
          )..addListener(_changed));
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _voice?.dispose();
    _controller.dispose();
    super.dispose();
  }

  String _lastText = '';
  bool _toldTyped = false;

  void _tellTyped() {
    if (_hasText == _toldTyped) return;
    _toldTyped = _hasText;
    widget.onTyped?.call(_hasText);
  }

  /// With a physical keyboard (a computer), Enter sends and Shift+Enter starts a new line. The new line is let in and then
  /// taken out again, instead of catching the key, because the browser inserts it on its own whatever the app does with
  /// the key. A phone's on-screen keyboard presses no physical key, so there Enter always starts a new line.
  void _onChanged(String text) {
    final before = _lastText;
    _lastText = text;
    final keys = HardwareKeyboard.instance;
    final sel = _controller.selection;
    final typedNewline =
        text.length == before.length + 1 && sel.isCollapsed && sel.baseOffset > 0 && sel.baseOffset <= text.length && text[sel.baseOffset - 1] == '\n';
    if (typedNewline && keys.isLogicalKeyPressed(LogicalKeyboardKey.enter) && !keys.isShiftPressed) {
      final without = text.replaceRange(sel.baseOffset - 1, sel.baseOffset, '');
      _controller.value = TextEditingValue(text: without, selection: TextSelection.collapsed(offset: sel.baseOffset - 1));
      _lastText = without;
      if (widget.enabled) _send();
      return;
    }
    _tellTyped();
    setState(() {});
  }

  void _send() {
    if (!_ready) return;
    widget.onSend(_controller.text.trim());
    _controller.clear();
    _lastText = '';
    _tellTyped();
    setState(() {});
  }

  Widget _paperclip() {
    final on = widget.enabled && widget.onAttach != null;
    Widget button(VoidCallback? onPressed) => AppIconButton(icon: AppIcons.paperclip, onPressed: on ? onPressed : null, semanticLabel: 'צירוף קובץ');
    if (widget.attachMenu.isEmpty) return button(widget.onAttach);
    return AppMenuButton(entries: widget.attachMenu, builder: (_, toggle) => button(toggle));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final canSend = widget.enabled && _ready;
    final voice = widget.enabled ? _voice : null;
    final recording = voice?.recording ?? false;
    final field = TextField(
      controller: _controller,
      focusNode: widget.focusNode,
      enabled: widget.enabled,
      minLines: 1,
      maxLines: context.onDesk ? 6 : 4,
      textInputAction: TextInputAction.newline,
      onChanged: _onChanged,
      cursorColor: c.borderFocus,
      style: AppText.bodyMedium.copyWith(color: c.textPrimary),
      decoration: bareInputDecoration(widget.hasAttachments ? 'הוסיפו כיתוב…' : widget.hint, c.textTertiary, AppText.bodyMedium),
    );
    final send = ComposerActionButton(showMic: voice != null && !_ready, canSend: canSend, onSend: _send, voice: voice);
    if (context.onDesk) {
      final locked = voice?.phase == VoiceRecordPhase.locked;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: Space.sm,
        children: [
          if (locked)
            AppIconButton(icon: AppIcons.trash, onPressed: () => unawaited(voice!.cancel()), semanticLabel: 'מחיקת ההקלטה')
          else if (!recording)
            _paperclip(),
          Expanded(
            child: recording
                ? VoiceRecordingStrip(controller: voice!)
                : Container(
                    constraints: const BoxConstraints(minHeight: 44),
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                    decoration: BoxDecoration(color: context.inset, borderRadius: Radii.circular(22), border: Border.all(color: c.borderDefault)),
                    child: field,
                  ),
          ),
          send,
        ],
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.bgSurface,
        // With a tray above, the bar continues it instead of drawing a line under it.
        border: Border(top: BorderSide(color: widget.hasAttachments ? c.bgSurface : c.borderDefault)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.md, 10, Space.md, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (!recording) ...[
                _paperclip(),
                const SizedBox(width: Space.sm),
              ],
              Expanded(
                child: recording
                    ? VoiceRecordingStrip(controller: voice!)
                    : Container(
                        constraints: const BoxConstraints(minHeight: 44),
                        padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: 10),
                        decoration: BoxDecoration(color: c.bgSubtle, borderRadius: Radii.circular(Radii.full)),
                        child: field,
                      ),
              ),
              const SizedBox(width: Space.sm),
              send,
            ],
          ),
        ),
      ),
    );
  }
}

/// Banner under a conversation that says who is answering and lets the staff
/// take over from the bot, or hand back.
class TakeoverBar extends StatelessWidget {
  const TakeoverBar.botActive({super.key, required VoidCallback this.onTakeover}) : onReturnToBot = null;

  const TakeoverBar.youReply({super.key, required VoidCallback this.onReturnToBot}) : onTakeover = null;

  final VoidCallback? onTakeover;
  final VoidCallback? onReturnToBot;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (onReturnToBot != null) {
      // On a phone the header says already who answers; this is only the way back.
      if (context.onPhone) {
        return Container(
          padding: const EdgeInsetsDirectional.only(start: Space.lg, end: Space.sm),
          decoration: BoxDecoration(color: c.bgSurface, border: Border(top: BorderSide(color: c.borderDefault))),
          child: Row(
            children: [
              Expanded(child: Text('הבוט מושהה', style: AppText.labelLarge.copyWith(color: c.textSecondary))),
              AppButton(label: 'החזרה לבוט', onPressed: onReturnToBot, style: AppButtonStyle.tertiary, size: AppButtonSize.small),
            ],
          ),
        );
      }
      return Container(
        color: c.bgWarningSubtle,
        padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.sm),
        child: Row(
          children: [
            AppGlyphIcon(AppIcons.user, color: c.textWarning),
            const SizedBox(width: Space.sm),
            Expanded(
              child: Text(
                'אתם עונים ללקוח. הבוט מושהה.',
                style: AppText.bodySmall.copyWith(color: c.textPrimary),
              ),
            ),
            AppButton(
              label: 'החזרה לבוט',
              onPressed: onReturnToBot,
              style: AppButtonStyle.tertiary,
              size: AppButtonSize.small,
            ),
          ],
        ),
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.bgSurface,
        border: Border(top: BorderSide(color: c.borderDefault)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.lg, 14, Space.lg, Space.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Space.md,
            children: [
              if (!context.onPhone)
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(color: c.bgAccentSubtle, shape: BoxShape.circle),
                      child: AppGlyphIcon(AppIcons.bot, color: c.textBrand),
                    ),
                    const SizedBox(width: Space.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('הבוט מנהל את השיחה', style: AppText.labelLarge.copyWith(color: c.textPrimary, height: 1.375)),
                          Text('אפשר להשתלט בכל רגע', style: context.under.copyWith(color: c.textSecondary)),
                        ],
                      ),
                    ),
                  ],
                ),
              AppButton(label: 'קחו את השיחה', onPressed: onTakeover, expand: true),
            ],
          ),
        ),
      ),
    );
  }
}
