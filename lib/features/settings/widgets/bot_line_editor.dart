import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../logic/customer_bot_format.dart';

/// Where a value of a step is written on a computer: the line itself opens into its field. Nothing is lost when a save is
/// refused: the text stays, with the reason under it.

/// A link or a short text. [check] returns the message to show under the field, or null.
class BotTextEditor extends StatefulWidget {
  const BotTextEditor({
    super.key,
    required this.title,
    required this.why,
    required this.initial,
    this.hint,
    this.link = false,
    this.multiline = false,
    this.check,
    required this.onSave,
    required this.onClose,
  });

  final String title;
  final String why;
  final String initial;
  final String? hint;
  final bool link;
  final bool multiline;
  final String? Function(String)? check;

  /// Throws an [AppError] when the server refuses.
  final Future<void> Function(String) onSave;
  final VoidCallback onClose;

  static const maxLength = 1000;

  @override
  State<BotTextEditor> createState() => _BotTextEditorState();
}

class _BotTextEditorState extends State<BotTextEditor> with _Editing {
  late final _ctrl = TextEditingController(text: widget.initial);
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _save() {
    final text = _ctrl.text.trim();
    final error = widget.check?.call(text);
    if (error != null) return setState(() => _error = error);
    if (text == widget.initial) return widget.onClose();
    run(() => widget.onSave(text), widget.onClose);
  }

  void _changed(String _) {
    if (_error != null || refusal != null) setState(() => _error = refusal = null);
  }

  @override
  Widget build(BuildContext context) => _EditorFrame(
    title: widget.title,
    why: widget.why,
    busy: busy,
    refusal: refusal,
    onSave: _save,
    onClose: widget.onClose,
    field: Semantics(
      container: true,
      label: widget.title,
      child: widget.multiline
          ? AppTextArea(
              hint: widget.hint,
              controller: _ctrl,
              maxLength: BotTextEditor.maxLength,
              enabled: !busy,
              errorText: _error,
              onChanged: _changed,
            )
          : AppTextField(
              hint: widget.hint,
              controller: _ctrl,
              ltr: widget.link,
              keyboardType: widget.link ? TextInputType.url : null,
              enabled: !busy,
              errorText: _error,
              onChanged: _changed,
              onSubmitted: (_) => _save(),
            ),
    ),
  );
}

/// The deposit of each kind of appointment, together: an amount, or empty for none. Only what changed is saved.
class BotAmountsEditor extends StatefulWidget {
  const BotAmountsEditor({super.key, required this.title, required this.why, required this.amounts, required this.onSave, required this.onClose});

  final String title;
  final String why;

  /// The name of each, the key it is saved under and what is saved now.
  final List<(String, String, int?)> amounts;
  final Future<void> Function(Map<String, Object?> changes) onSave;
  final VoidCallback onClose;

  @override
  State<BotAmountsEditor> createState() => _BotAmountsEditorState();
}

class _BotAmountsEditorState extends State<BotAmountsEditor> with _Editing {
  late final _ctrls = [for (final a in widget.amounts) TextEditingController(text: a.$3 == null ? '' : formatAmount(a.$3!))];
  Set<int> _wrong = const {};

  @override
  void dispose() {
    for (final c in _ctrls) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    final values = [for (final c in _ctrls) c.text.trim().isEmpty ? null : parseWhole(c.text)];
    final wrong = {
      for (final (i, c) in _ctrls.indexed)
        if (c.text.trim().isNotEmpty && (values[i] == null || values[i]! < 1 || values[i]! > 100000)) i,
    };
    if (wrong.isNotEmpty) return setState(() => _wrong = wrong);
    final changes = <String, Object?>{
      for (final (i, a) in widget.amounts.indexed)
        if (values[i] != a.$3) a.$2: values[i],
    };
    if (changes.isEmpty) return widget.onClose();
    run(() => widget.onSave(changes), widget.onClose);
  }

  @override
  Widget build(BuildContext context) => _EditorFrame(
    title: widget.title,
    why: widget.why,
    busy: busy,
    refusal: refusal,
    onSave: _save,
    onClose: widget.onClose,
    field: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Space.md,
      children: [
        for (final (i, a) in widget.amounts.indexed)
          Expanded(
            child: AppTextField.currency(
              label: a.$1,
              hint: 'בלי',
              controller: _ctrls[i],
              enabled: !busy,
              errorText: _wrong.contains(i) ? 'נא להזין סכום בין 1 ל־100,000, או להשאיר ריק' : null,
              onAmountChanged: (_) => setState(() {
                _wrong = {..._wrong}..remove(i);
                refusal = null;
              }),
              onSubmitted: (_) => _save(),
            ),
          ),
      ],
    ),
  );
}

/// The save of an editor: it waits in place, and a refusal is kept to be said under the field.
mixin _Editing<T extends StatefulWidget> on State<T> {
  var busy = false;
  String? refusal;

  Future<void> run(Future<void> Function() action, VoidCallback done) async {
    if (busy) return;
    setState(() {
      busy = true;
      refusal = null;
    });
    try {
      await action();
      if (!mounted) return;
      AppToast.show(context, 'נשמר');
      done();
    } on AppError catch (e) {
      if (mounted) {
        setState(() {
          busy = false;
          refusal = e.message;
        });
      }
    }
  }
}

class _EditorFrame extends StatefulWidget {
  const _EditorFrame({required this.title, required this.why, required this.busy, required this.refusal, required this.field, required this.onSave, required this.onClose});

  final String title;
  final String why;
  final bool busy;
  final String? refusal;
  final Widget field;
  final VoidCallback onSave;
  final VoidCallback onClose;

  @override
  State<_EditorFrame> createState() => _EditorFrameState();
}

class _EditorFrameState extends State<_EditorFrame> {
  final _fields = FocusNode(skipTraversal: true, canRequestFocus: false);

  @override
  void initState() {
    super.initState();
    // Whoever opened the line came to write.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _fields.traversalDescendants.firstOrNull?.requestFocus();
    });
  }

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final refusal = widget.refusal;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () {
          if (!widget.busy) widget.onClose();
        },
      },
      child: Padding(
        padding: const EdgeInsets.only(top: 14, bottom: Space.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.title, style: AppText.labelLarge.copyWith(color: c.textPrimary, height: 1.375)),
                Text(widget.why, style: AppText.bodySmall.copyWith(color: c.textSecondary)),
              ],
            ),
            Focus(focusNode: _fields, child: widget.field),
            if (refusal != null)
              Semantics(
                liveRegion: true,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: Space.sm,
                  children: [
                    AppGlyphIcon(AppIcons.alertCircle, size: 18, color: c.textDanger),
                    Expanded(child: Text(refusal, style: AppText.labelMedium.copyWith(color: c.textDanger))),
                  ],
                ),
              ),
            Row(
              spacing: Space.xs,
              children: [
                AppButton(label: widget.busy ? 'שומרים…' : 'שמירה', size: AppButtonSize.small, loading: widget.busy, onPressed: widget.onSave),
                AppButton(label: 'ביטול', style: AppButtonStyle.tertiary, size: AppButtonSize.small, onPressed: widget.busy ? null : widget.onClose),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
