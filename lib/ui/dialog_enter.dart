import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Lets Enter do what the main button of a computer's dialog does, while a one-line field or nothing is focused. On a
/// button Enter presses that button, in a long text it is a new line, and in a search field it only searches. The main
/// button says who it is with [DialogEnterTarget].
class DialogEnter extends StatefulWidget {
  const DialogEnter({super.key, required this.child});

  final Widget child;

  @override
  State<DialogEnter> createState() => _DialogEnterState();
}

class _DialogEnterState extends State<DialogEnter> {
  final _node = FocusNode(debugLabel: 'DialogEnter', skipTraversal: true);
  _DialogEnterTargetState? _target;

  @override
  void initState() {
    super.initState();
    // A dialog with nothing focused would not hear the key. A field that asked for the keyboard keeps it: it gets it in a
    // microtask at the end of this frame, so this one looks after that.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => scheduleMicrotask(() {
        if (mounted && !_node.hasFocus) _node.requestFocus();
      }),
    );
  }

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || (event.logicalKey != LogicalKeyboardKey.enter && event.logicalKey != LogicalKeyboardKey.numpadEnter)) return KeyEventResult.ignored;
    final onEnter = _target?.widget.onEnter;
    if (onEnter == null || !_mayAnswer()) return KeyEventResult.ignored;
    onEnter();
    return KeyEventResult.handled;
  }

  bool _mayAnswer() {
    final focused = FocusManager.instance.primaryFocus;
    if (focused == _node) return true;
    final field = focused?.context?.findAncestorWidgetOfExactType<EditableText>();
    // A field with a submit of its own answers for itself.
    return field != null && field.maxLines == 1 && field.onSubmitted == null && field.textInputAction != TextInputAction.search;
  }

  @override
  Widget build(BuildContext context) => Focus(focusNode: _node, includeSemantics: false, onKeyEvent: _key, child: widget.child);
}

/// Around a dialog's main button: what Enter does. Null while it may not be pressed, and for one that destroys something,
/// which asks for a press of its own.
class DialogEnterTarget extends StatefulWidget {
  const DialogEnterTarget({super.key, required this.onEnter, required this.child});

  final VoidCallback? onEnter;
  final Widget child;

  @override
  State<DialogEnterTarget> createState() => _DialogEnterTargetState();
}

class _DialogEnterTargetState extends State<DialogEnterTarget> {
  _DialogEnterState? _dialog;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _dialog = context.findAncestorStateOfType<_DialogEnterState>()?.._target = this;
  }

  @override
  void dispose() {
    if (_dialog?._target == this) _dialog?._target = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
