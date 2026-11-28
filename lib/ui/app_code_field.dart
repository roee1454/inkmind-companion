import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// A one-time code as [length] boxes over one hidden text field, so the keyboard, paste and the platform's
/// code autofill work as on any field. Calls [onCompleted] once every box is filled.
class AppCodeField extends StatefulWidget {
  const AppCodeField({
    super.key,
    this.length = 6,
    this.label,
    this.helper,
    this.errorText,
    this.controller,
    this.enabled = true,
    this.autofocus = false,
    this.onChanged,
    this.onCompleted,
  });

  final int length;
  final String? label;
  final String? helper;
  final String? errorText;
  final TextEditingController? controller;
  final bool enabled;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;

  @override
  State<AppCodeField> createState() => _AppCodeFieldState();
}

class _AppCodeFieldState extends State<AppCodeField> {
  late final TextEditingController _controller = widget.controller ?? TextEditingController();
  late final FocusNode _focus = FocusNode()..addListener(_rebuild);

  void _rebuild() => setState(() {});

  @override
  void initState() {
    super.initState();
    _controller.addListener(_rebuild);
  }

  @override
  void dispose() {
    _controller.removeListener(_rebuild);
    if (widget.controller == null) _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _changed(String value) {
    widget.onChanged?.call(value);
    if (value.length == widget.length) widget.onCompleted?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final digits = _controller.text;
    final hasError = widget.errorText != null && widget.enabled;
    final below = widget.errorText ?? widget.helper;
    final active = _focus.hasFocus && widget.enabled ? digits.length.clamp(0, widget.length - 1) : -1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.xs),
            child: Text(
              widget.label!,
              style: AppText.labelMedium.copyWith(color: widget.enabled ? c.textSecondary : c.textDisabled),
            ),
          ),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.enabled ? _focus.requestFocus : null,
          child: Stack(
            children: [
              // Codes are digits, so the boxes read left to right even on a right-to-left screen.
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  spacing: Space.sm,
                  children: [
                    for (var i = 0; i < widget.length; i++)
                      Expanded(
                        child: _Box(
                          digit: i < digits.length ? digits[i] : '',
                          active: i == active,
                          error: hasError,
                          enabled: widget.enabled,
                        ),
                      ),
                  ],
                ),
              ),
              // Hidden but real: it holds focus and the text, and the platform types into it.
              Positioned.fill(
                child: Opacity(
                  opacity: 0,
                  child: TextField(
                    controller: _controller,
                    focusNode: _focus,
                    enabled: widget.enabled,
                    autofocus: widget.autofocus,
                    keyboardType: TextInputType.number,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    textDirection: TextDirection.ltr,
                    showCursor: false,
                    enableInteractiveSelection: false,
                    maxLength: widget.length,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(counterText: '', border: InputBorder.none),
                    onChanged: _changed,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (below != null)
          Padding(
            padding: const EdgeInsets.only(top: Space.xs),
            child: Text(
              below,
              style: AppText.caption.copyWith(
                color: !widget.enabled
                    ? c.textDisabled
                    : hasError
                    ? c.textDanger
                    : c.textSecondary,
              ),
            ),
          ),
      ],
    );
  }
}

class _Box extends StatelessWidget {
  const _Box({required this.digit, required this.active, required this.error, required this.enabled});

  final String digit;
  final bool active;
  final bool error;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final border = !enabled
        ? c.borderDefault
        : error
        ? c.borderDanger
        : active
        ? c.borderFocus
        : c.borderStrong;
    return Container(
      height: Sizes.controlLg,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: enabled ? c.bgSurface : c.bgSubtle,
        borderRadius: Radii.circular(Radii.md),
        border: Border.all(color: border, width: active && enabled ? Strokes.thick : Strokes.thin),
      ),
      child: Text(digit, style: AppText.titleMedium.copyWith(color: enabled ? c.textPrimary : c.textDisabled)),
    );
  }
}
