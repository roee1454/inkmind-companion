import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/ui.dart';
import '../data/chat_models.dart';
import '../logic/attachment_picker.dart';
import '../state/thread_state.dart';
import '../voice/voice_recorder.dart';

/// The composer of an open conversation: text, and pictures or files picked from the paperclip. Picked files wait in a
/// tray above the field, where each can be taken out; the text then goes as the first file's caption.
class ThreadComposer extends ConsumerStatefulWidget {
  const ThreadComposer({super.key, required this.chatId, required this.hint});

  final String chatId;
  final String hint;

  @override
  ConsumerState<ThreadComposer> createState() => _ThreadComposerState();
}

class _ThreadComposerState extends ConsumerState<ThreadComposer> {
  /// WhatsApp shows at most this many files sent together as one group; more is rarely meant.
  static const _maxFiles = 10;
  final List<PickedAttachment> _files = [];

  /// Where the last touch on the composer landed: the paperclip when it opens the picker, so the browser's menu opens
  /// from there.
  Offset? _touch;

  void _toast(String message) => AppToast.show(context, message, tone: FeedbackTone.danger);

  /// The paperclip opens the phone's own picker straight away; it already offers photos, camera and files.
  Future<void> _attach() async {
    final List<PickedAttachment> picked;
    try {
      final t = _touch;
      picked = await ref.read(attachmentPickerProvider).pick(anchor: t == null ? null : Rect.fromCircle(center: t, radius: 22));
    } on PlatformException {
      if (mounted) _toast('אין גישה לקבצים. אפשר לאשר אותה בהגדרות.');
      return;
    }
    if (!mounted || picked.isEmpty) return;
    final tooBig = picked.where((f) => f.bytes.length > attachmentMaxBytes).toList();
    if (tooBig.isNotEmpty) {
      _toast(tooBig.length == 1 ? '${tooBig.first.name} גדול מדי לשליחה (עד 25MB)' : '${tooBig.length} קבצים גדולים מדי לשליחה (עד 25MB)');
    }
    final fits = picked.where((f) => f.bytes.length <= attachmentMaxBytes);
    setState(() {
      _files.addAll(fits.take(_maxFiles - _files.length));
    });
  }

  void _send(String text) {
    final t = ref.read(threadProvider(widget.chatId).notifier);
    if (_files.isEmpty) {
      t.send(text);
      return;
    }
    final files = List.of(_files);
    setState(_files.clear);
    // One after another, so they reach the customer in the order they were picked.
    () async {
      for (var i = 0; i < files.length; i++) {
        await t.sendAttachment(files[i], caption: i == 0 ? text : '');
      }
    }();
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (_files.isNotEmpty)
        AttachmentTray(
          children: [
            for (final f in _files)
              AttachmentTile(
                key: ObjectKey(f),
                name: f.name,
                mime: f.mime,
                size: f.bytes.length,
                bytes: f.isPicture ? f.bytes : null,
                onRemove: () => setState(() => _files.remove(f)),
              ),
          ],
        ),
      Listener(
        onPointerDown: (e) => _touch = e.position,
        child: ComposerBar(
          onSend: _send,
          hint: widget.hint,
          onAttach: _attach,
          hasAttachments: _files.isNotEmpty,
          // Files waiting to go hide the mic: the round button sends them.
          voice: ref.watch(voiceCaptureProvider),
          onVoice: ref.read(threadProvider(widget.chatId).notifier).sendVoice,
        ),
      ),
    ],
  );
}
