import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/chat_models.dart';
import '../modals/sheet_frame.dart';
import '../state/bot_draft_state.dart';

/// The reply the bot wrote and kept for you (the supervised level): above the composer, with send, edit-then-send and
/// drop. It is shown only while the draft is waiting; sending or dropping it, or another person doing so, takes it away.
class BotDraftBar extends ConsumerStatefulWidget {
  const BotDraftBar({
    super.key,
    required this.chatId,
    required this.draft,
    required this.notify,
  });

  final String chatId;
  final BotDraft draft;

  /// Says what happened. The bar leaves with the draft it showed, so the page that holds it shows the message.
  final void Function(String message, FeedbackTone tone) notify;

  @override
  ConsumerState<BotDraftBar> createState() => _BotDraftBarState();
}

class _BotDraftBarState extends ConsumerState<BotDraftBar> {
  bool _busy = false;

  BotDraftController get _controller =>
      ref.read(botDraftProvider(widget.chatId).notifier);

  Future<void> _run(Future<String?> Function() action, String done) async {
    setState(() => _busy = true);
    final err = await action();
    if (mounted) setState(() => _busy = false);
    widget.notify(
      err ?? done,
      err == null ? FeedbackTone.success : FeedbackTone.danger,
    );
  }

  Future<void> _edit() async {
    final text = await showSheet<String>(
      context,
      (_) => _EditDraftSheet(initial: widget.draft.text),
    );
    if (text == null || !mounted) return;
    await _run(
      () => _controller.send(widget.draft, text: text),
      'ההודעה נשלחה',
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (context.onDesk) return _desk(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.bgAccentSubtle,
        border: Border(top: BorderSide(color: c.borderDefault)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          Space.lg,
          Space.md,
          Space.lg,
          Space.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: Space.sm,
          children: [
            Row(
              spacing: Space.sm,
              children: [
                AppGlyphIcon(AppIcons.sparkle, size: 18, color: c.textLink),
                Expanded(
                  child: Text(
                    context.onPhone ? 'טיוטה מהבוט' : 'טיוטה מהבוט · לא נשלחה ללקוח',
                    style: AppText.labelMedium.copyWith(color: c.textLink),
                  ),
                ),
              ],
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 140),
              child: Container(
                padding: const EdgeInsets.all(Space.md),
                decoration: BoxDecoration(
                  color: c.bgSurface,
                  borderRadius: Radii.circular(Radii.md),
                  border: Border.all(color: c.borderDefault),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    widget.draft.text,
                    style: AppText.bodyMedium.copyWith(color: c.textPrimary),
                  ),
                ),
              ),
            ),
            Row(
              spacing: Space.sm,
              children: [
                Expanded(
                  flex: 2,
                  child: AppButton(
                    label: 'שליחה',
                    icon: AppIcons.send,
                    size: AppButtonSize.small,
                    expand: true,
                    loading: _busy,
                    onPressed: _busy
                        ? null
                        : () => _run(
                            () => _controller.send(widget.draft),
                            'ההודעה נשלחה',
                          ),
                  ),
                ),
                Expanded(
                  child: AppButton(
                    label: 'עריכה',
                    icon: AppIcons.edit,
                    size: AppButtonSize.small,
                    style: AppButtonStyle.secondary,
                    expand: true,
                    onPressed: _busy ? null : _edit,
                  ),
                ),
                Expanded(
                  child: AppButton(
                    label: 'מחיקה',
                    size: AppButtonSize.small,
                    style: AppButtonStyle.tertiary,
                    expand: true,
                    onPressed: _busy
                        ? null
                        : () => _run(
                            () => _controller.discard(widget.draft),
                            'הטיוטה נמחקה',
                          ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// As the message it will become, where it will stand, in a dashed outline until it is sent.
  Widget _desk(BuildContext context) {
    final c = context.colors;
    Widget button(String label, AppButtonStyle style, VoidCallback onPressed, {AppGlyph? icon, bool loading = false}) =>
        AppButton(label: label, style: style, icon: icon, size: AppButtonSize.small, loading: loading, onPressed: _busy ? null : onPressed);
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 40),
      child: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: DeskBubble.maxWidth),
          child: CustomPaint(
            foregroundPainter: TimeGridDashedBorder(color: c.borderFocus, radius: DeskBubble.radius),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: Space.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                spacing: 10,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: [
                      AppGlyphIcon(AppIcons.sparkle, size: 18, color: c.textLink),
                      Flexible(
                        child: Text('טיוטה מהבוט · לא נשלחה ללקוח', style: AppText.labelMedium.copyWith(color: c.textLink)),
                      ),
                    ],
                  ),
                  Text(widget.draft.text, textDirection: wordsDirection(widget.draft.text), style: AppText.bodyMedium.copyWith(color: c.textPrimary)),
                  Wrap(
                    spacing: Space.sm,
                    runSpacing: Space.sm,
                    children: [
                      button('שליחה', AppButtonStyle.primary, () => _run(() => _controller.send(widget.draft), 'ההודעה נשלחה'), icon: AppIcons.send, loading: _busy),
                      button('עריכה', AppButtonStyle.secondary, _edit),
                      button('מחיקה', AppButtonStyle.tertiary, () => _run(() => _controller.discard(widget.draft), 'הטיוטה נמחקה')),
                    ],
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

class _EditDraftSheet extends StatefulWidget {
  const _EditDraftSheet({required this.initial});

  final String initial;

  @override
  State<_EditDraftSheet> createState() => _EditDraftSheetState();
}

class _EditDraftSheetState extends State<_EditDraftSheet> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  bool get _valid => _text.text.trim().isNotEmpty && _text.text.length <= 4096;

  @override
  Widget build(BuildContext context) => SheetFrame(
    title: 'עריכת הטיוטה',
    footer: SheetActions(
      primaryLabel: 'שליחה ללקוח',
      onPrimary: _valid
          ? () => Navigator.of(context).pop(_text.text.trim())
          : null,
      secondaryLabel: 'ביטול',
      onSecondary: () => Navigator.of(context).pop(),
    ),
    body: AppTextArea(
      label: 'ההודעה',
      helper: 'נשלחת ללקוח כמו שהיא כתובה, ובשמכם.',
      controller: _text,
      maxLength: 4096,
      minLines: 5,
      maxLines: 12,
      onChanged: (_) => setState(() {}),
    ),
  );
}
