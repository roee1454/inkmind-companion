import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../parked_questions/data/parked_question_models.dart';
import '../../parked_questions/state/parked_questions_state.dart';
import '../data/chat_models.dart';
import '../logic/attachment_picker.dart';
import '../logic/client_id.dart';
import '../logic/message_quote.dart';
import '../state/thread_state.dart';
import '../voice/voice_recorder.dart';

/// The composer of an open conversation: text, and pictures or files picked from the paperclip. Picked files wait in a
/// tray above the field, where each can be taken out; the text then goes as the first file's caption. With a waiting
/// [question], a box above the field sends the text as its answer instead (the question closes, and the customer's
/// conversation stays with whoever holds it).
class ThreadComposer extends ConsumerStatefulWidget {
  const ThreadComposer({super.key, required this.chatId, required this.hint, this.question, this.onReady});

  final String chatId;
  final String hint;
  final ParkedQuestion? question;

  /// Told when there is something to send, and when there is nothing again.
  final ValueChanged<bool>? onReady;

  @override
  ConsumerState<ThreadComposer> createState() => _ThreadComposerState();
}

class _ThreadComposerState extends ConsumerState<ThreadComposer> {
  /// WhatsApp shows at most this many files sent together as one group; more is rarely meant.
  static const _maxFiles = 10;
  final List<PickedAttachment> _files = [];

  /// The next text goes as the answer to [ThreadComposer.question].
  bool _asAnswer = false;
  bool _typed = false;

  /// Files were picked and are being made ready.
  bool _preparing = false;

  /// Where the last touch on the composer landed: the paperclip when it opens the picker, so the browser's menu opens
  /// from there.
  Offset? _touch;

  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _tellReady() => widget.onReady?.call(_typed || _files.isNotEmpty);

  void _toast(String message) => AppToast.show(context, message, tone: FeedbackTone.danger);

  /// The paperclip opens the phone's own picker straight away, or first asks for the [source] where the phone has a picker
  /// for each ([AttachmentPicker.sources]).
  Future<void> _attach([AttachmentSource? source]) async {
    final List<PickedAttachment> picked;
    try {
      final t = _touch;
      picked = await ref
          .read(attachmentPickerProvider)
          .pick(
            anchor: t == null ? null : Rect.fromCircle(center: t, radius: 22),
            source: source,
            onPreparing: () {
              if (mounted && !_preparing) setState(() => _preparing = true);
            },
          );
    } on AttachmentPickError catch (e) {
      if (mounted) _toast(e.message);
      return;
    } on PlatformException {
      if (mounted) _toast('אין גישה לקבצים. אפשר לאשר אותה בהגדרות.');
      return;
    } finally {
      if (mounted && _preparing) setState(() => _preparing = false);
    }
    if (!mounted || picked.isEmpty) return;
    final tooBig = picked.where((f) => f.size > attachmentMaxBytes).toList();
    if (tooBig.isNotEmpty) {
      _toast(tooBig.length == 1 ? '${tooBig.first.name} גדול מדי לשליחה (עד 25MB)' : '${tooBig.length} קבצים גדולים מדי לשליחה (עד 25MB)');
    }
    final fits = picked.where((f) => f.size <= attachmentMaxBytes);
    setState(() {
      _files.addAll(fits.take(_maxFiles - _files.length));
    });
    _tellReady();
  }

  Future<void> _answer(ParkedQuestion q, String text) async {
    setState(() => _asAnswer = false);
    final err = await ref
        .read(parkedQuestionsProvider.notifier)
        .answer(q, text, clientId: newClientId(), onSent: ref.read(threadProvider(widget.chatId).notifier).received);
    if (!mounted) return;
    AppToast.show(
      context,
      err == null ? 'התשובה נשלחה' : err.message,
      tone: err == null ? FeedbackTone.success : FeedbackTone.danger,
    );
  }

  void _send(String text) {
    final t = ref.read(threadProvider(widget.chatId).notifier);
    final q = widget.question;
    if (_asAnswer && q != null && _files.isEmpty && text.trim().isNotEmpty) {
      _answer(q, text.trim());
      return;
    }
    final answers = ref.read(answeringProvider(widget.chatId).notifier).take();
    if (_files.isEmpty) {
      t.send(text, answers: answers);
      return;
    }
    final files = List.of(_files);
    setState(_files.clear);
    _tellReady();
    // One after another, so they reach the customer in the order they were picked.
    () async {
      for (var i = 0; i < files.length; i++) {
        await t.sendAttachment(files[i], caption: i == 0 ? text : '', answers: i == 0 ? answers : null);
      }
    }();
  }

  AppMenuEntry _sourceEntry(AttachmentSource source) {
    final (label, icon) = switch (source) {
      AttachmentSource.library => ('ספריית התמונות', AppIcons.image),
      AttachmentSource.photo => ('צילום תמונה', AppIcons.camera),
      AttachmentSource.video => ('צילום סרטון', AppIcons.play),
      AttachmentSource.files => ('בחירת קבצים', AppIcons.folder),
    };
    return AppMenuEntry(label: label, icon: icon, onSelected: () => _attach(source));
  }

  @override
  Widget build(BuildContext context) {
    // Choosing what to answer goes on with the words. An iPhone's browser opens its keyboard only under a finger, so there
    // the field waits to be touched.
    ref.listen(answeringProvider(widget.chatId), (_, now) {
      if (now != null && (!kIsWeb || context.onDesk)) _focus.requestFocus();
    });
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnswerStrip(
          answering: switch (ref.watch(answeringProvider(widget.chatId))) {
            final QuotedMessage q => bubbleQuote(q, customer: ref.watch(threadProvider(widget.chatId).select((t) => t.value?.chat.customerName ?? ''))),
            null => null,
          },
          onClose: ref.read(answeringProvider(widget.chatId).notifier).none,
        ),
        if (widget.question != null && _files.isEmpty)
          Padding(
            padding: context.onDesk ? const EdgeInsets.fromLTRB(Space.xs, 0, Space.xs, 10) : const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, 0),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppCheckbox(
                value: _asAnswer,
                label: 'לשלוח כתשובה לשאלה על ${widget.question!.topic.label}',
                onChanged: (v) => setState(() => _asAnswer = v),
              ),
            ),
          ),
        if (_files.isNotEmpty || _preparing)
          AttachmentTray(
            children: [
              for (final f in _files)
                AttachmentTile(
                  key: ObjectKey(f),
                  name: f.name,
                  mime: f.mime,
                  size: f.bytes.length,
                  bytes: f.isPicture ? f.bytes : null,
                  onRemove: () {
                    setState(() => _files.remove(f));
                    _tellReady();
                  },
                ),
              if (_preparing) const AttachmentLoadingTile(),
            ],
          ),
        Listener(
          onPointerDown: (e) => _touch = e.position,
          child: ComposerBar(
            focusNode: _focus,
            onSend: _send,
            onTyped: (typed) {
              _typed = typed;
              _tellReady();
            },
            hint: widget.hint,
            onAttach: _preparing ? null : _attach,
            attachMenu: [for (final s in ref.watch(attachmentPickerProvider).sources) _sourceEntry(s)],
            hasAttachments: _files.isNotEmpty,
            // Files waiting to go hide the mic: the round button sends them.
            voice: ref.watch(voiceCaptureProvider),
            onVoice: (clip) => ref
                .read(threadProvider(widget.chatId).notifier)
                .sendVoice(clip, answers: ref.read(answeringProvider(widget.chatId).notifier).take()),
          ),
        ),
      ],
    );
  }
}
