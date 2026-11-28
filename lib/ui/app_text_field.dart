import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_field.dart';
import 'app_icons.dart';
import 'pressable.dart';

/// Owns a FocusNode and rebuilds the frame when focus moves.
mixin _FocusTracking<T extends StatefulWidget> on State<T> {
  late final FocusNode focusNode = FocusNode()..addListener(_onFocus);
  bool focused = false;

  void _onFocus() {
    if (focused != focusNode.hasFocus) setState(() => focused = focusNode.hasFocus);
  }

  @override
  void dispose() {
    focusNode.dispose();
    super.dispose();
  }
}


/// Single-line text input. Give it `errorText` to show the error state.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    this.label,
    this.hint,
    this.helper,
    this.errorText,
    this.controller,
    this.leadingIcon,
    this.trailing,
    this.enabled = true,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.autofillHints,
    this.ltr = false,
  });

  final String? label;
  final String? hint;
  final String? helper;
  final String? errorText;
  final TextEditingController? controller;
  final IconData? leadingIcon;
  final Widget? trailing;
  final bool enabled;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Iterable<String>? autofillHints;

  /// Latin content (email, codes) typed inside a right-to-left screen.
  final bool ltr;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> with _FocusTracking {
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return FieldFrame(
      label: widget.label,
      helper: widget.helper,
      error: widget.errorText,
      enabled: widget.enabled,
      focused: focused,
      child: Row(
        children: [
          if (widget.leadingIcon != null) ...[
            Icon(widget.leadingIcon, color: widget.enabled ? c.iconSecondary : c.iconDisabled),
            const SizedBox(width: Space.sm),
          ],
          Expanded(
            child: TextField(
              controller: widget.controller,
              focusNode: focusNode,
              enabled: widget.enabled,
              obscureText: widget.obscureText,
              keyboardType: widget.keyboardType,
              textInputAction: widget.textInputAction,
              onChanged: widget.onChanged,
              onSubmitted: widget.onSubmitted,
              autofillHints: widget.autofillHints,
              textDirection: widget.ltr ? TextDirection.ltr : null,
              textAlign: widget.ltr ? TextAlign.right : TextAlign.start,
              cursorColor: c.borderFocus,
              style: AppText.bodyMedium.copyWith(
                color: widget.enabled ? c.textPrimary : c.textDisabled,
              ),
              decoration: bareInputDecoration(widget.hint, c.textTertiary, AppText.bodyMedium),
            ),
          ),
          if (widget.trailing != null) ...[const SizedBox(width: Space.sm), widget.trailing!],
        ],
      ),
    );
  }
}

/// Password input with the show/hide toggle.
class AppPasswordField extends StatefulWidget {
  const AppPasswordField({
    super.key,
    this.label = 'סיסמה',
    this.hint = 'הקלידו סיסמה',
    this.helper,
    this.errorText,
    this.controller,
    this.onChanged,
    this.enabled = true,
  });

  final String label;
  final String hint;
  final String? helper;
  final String? errorText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final bool enabled;

  @override
  State<AppPasswordField> createState() => _AppPasswordFieldState();
}

class _AppPasswordFieldState extends State<AppPasswordField> {
  bool _shown = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppTextField(
      label: widget.label,
      hint: widget.hint,
      helper: widget.helper,
      errorText: widget.errorText,
      controller: widget.controller,
      onChanged: widget.onChanged,
      enabled: widget.enabled,
      obscureText: !_shown,
      ltr: true,
      autofillHints: const [AutofillHints.password],
      trailing: Pressable(
        onTap: widget.enabled ? () => setState(() => _shown = !_shown) : null,
        borderRadius: Radii.full,
        semanticLabel: _shown ? 'הסתרת סיסמה' : 'הצגת סיסמה',
        builder: (_, _) => Icon(
          _shown ? AppIcons.eyeOff : AppIcons.eye,
          color: widget.enabled ? c.iconSecondary : c.iconDisabled,
        ),
      ),
    );
  }
}

/// Multi-line input with a character counter.
class AppTextArea extends StatefulWidget {
  const AppTextArea({
    super.key,
    this.label,
    this.hint,
    this.helper,
    this.errorText,
    this.controller,
    this.maxLength = 300,
    this.minLines = 3,
    this.maxLines = 6,
    this.enabled = true,
    this.onChanged,
  });

  final String? label;
  final String? hint;
  final String? helper;
  final String? errorText;
  final TextEditingController? controller;
  final int maxLength;
  final int minLines;
  final int maxLines;
  final bool enabled;
  final ValueChanged<String>? onChanged;

  @override
  State<AppTextArea> createState() => _AppTextAreaState();
}

class _AppTextAreaState extends State<AppTextArea> with _FocusTracking {
  late final TextEditingController _controller = widget.controller ?? TextEditingController();

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return FieldFrame(
      label: widget.label,
      helper: widget.helper,
      error: widget.errorText,
      enabled: widget.enabled,
      focused: focused,
      height: null,
      padding: const EdgeInsets.all(Space.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _controller,
            focusNode: focusNode,
            enabled: widget.enabled,
            minLines: widget.minLines,
            maxLines: widget.maxLines,
            maxLength: widget.maxLength,
            buildCounter: (_, {required currentLength, required isFocused, maxLength}) => null,
            onChanged: (v) {
              setState(() {});
              widget.onChanged?.call(v);
            },
            cursorColor: c.borderFocus,
            style: AppText.bodyMedium.copyWith(
              color: widget.enabled ? c.textPrimary : c.textDisabled,
            ),
            decoration: bareInputDecoration(widget.hint, c.textTertiary, AppText.bodyMedium),
          ),
          const SizedBox(height: Space.sm),
          Text(
            '${_controller.text.length}/${widget.maxLength}',
            style: AppText.caption.copyWith(color: c.textTertiary),
          ),
        ],
      ),
    );
  }
}

/// Pill-shaped search input with a clear button.
class AppSearchField extends StatefulWidget {
  const AppSearchField({
    super.key,
    this.hint = 'חיפוש',
    this.controller,
    this.onChanged,
    this.enabled = true,
  });

  final String hint;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final bool enabled;

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> with _FocusTracking {
  late final TextEditingController _controller = widget.controller ?? TextEditingController();

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return FieldFrame(
      enabled: widget.enabled,
      focused: focused,
      radius: Radii.full,
      fill: focused ? c.bgSurface : c.bgSubtle,
      child: Row(
        children: [
          Icon(AppIcons.search, color: c.iconSecondary),
          const SizedBox(width: Space.sm),
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: focusNode,
              enabled: widget.enabled,
              textInputAction: TextInputAction.search,
              onChanged: (v) {
                setState(() {});
                widget.onChanged?.call(v);
              },
              cursorColor: c.borderFocus,
              style: AppText.bodyMedium.copyWith(color: c.textPrimary),
              decoration: bareInputDecoration(widget.hint, c.textTertiary, AppText.bodyMedium),
            ),
          ),
          if (_controller.text.isNotEmpty)
            Pressable(
              borderRadius: Radii.full,
              semanticLabel: 'ניקוי חיפוש',
              onTap: () {
                _controller.clear();
                setState(() {});
                widget.onChanged?.call('');
              },
              builder: (_, _) => Icon(AppIcons.close, size: 20, color: c.iconSecondary),
            ),
        ],
      ),
    );
  }
}

/// Israeli mobile number: fixed +972 prefix, digits typed left to right.
class AppPhoneField extends StatefulWidget {
  const AppPhoneField({
    super.key,
    this.label = 'טלפון נייד',
    this.helper = 'לדוגמה: 050-123-4567',
    this.errorText,
    this.controller,
    this.onChanged,
    this.enabled = true,
  });

  final String label;
  final String? helper;
  final String? errorText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final bool enabled;

  @override
  State<AppPhoneField> createState() => _AppPhoneFieldState();
}

class _AppPhoneFieldState extends State<AppPhoneField> with _FocusTracking {
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return FieldFrame(
      label: widget.label,
      helper: widget.helper,
      error: widget.errorText,
      enabled: widget.enabled,
      focused: focused,
      child: Row(
        children: [
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              '+972',
              style: AppText.bodyMedium.copyWith(
                color: widget.enabled ? c.textSecondary : c.textDisabled,
              ),
            ),
          ),
          const SizedBox(width: Space.md),
          Container(width: 1, height: 24, color: c.borderDefault),
          const SizedBox(width: Space.md),
          Expanded(
            child: TextField(
              controller: widget.controller,
              focusNode: focusNode,
              enabled: widget.enabled,
              keyboardType: TextInputType.phone,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.right,
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9-]'))],
              onChanged: widget.onChanged,
              autofillHints: const [AutofillHints.telephoneNumberNational],
              cursorColor: c.borderFocus,
              style: AppText.bodyMedium.copyWith(
                color: widget.enabled ? c.textPrimary : c.textDisabled,
              ),
              decoration: bareInputDecoration('050-000-0000', c.textTertiary, AppText.bodyMedium),
            ),
          ),
        ],
      ),
    );
  }
}

/// Money input in whole currency units: a small symbol beside a big number.
class AppAmountField extends StatefulWidget {
  const AppAmountField({
    super.key,
    this.label,
    this.helper,
    this.errorText,
    this.symbol = '₪',
    this.value,
    this.onChanged,
    this.enabled = true,
  });

  final String? label;
  final String? helper;
  final String? errorText;
  final String symbol;
  final int? value;

  /// Null while the field is empty.
  final ValueChanged<int?>? onChanged;
  final bool enabled;

  @override
  State<AppAmountField> createState() => _AppAmountFieldState();
}

class _AppAmountFieldState extends State<AppAmountField> with _FocusTracking {
  late final TextEditingController _controller = TextEditingController(
    text: widget.value?.toString() ?? '',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final empty = _controller.text.isEmpty;
    final numberColor = empty ? c.textTertiary : c.textPrimary;
    return FieldFrame(
      label: widget.label,
      helper: widget.helper,
      error: widget.errorText,
      enabled: widget.enabled,
      focused: focused,
      height: 80,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.enabled ? focusNode.requestFocus : null,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IntrinsicWidth(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 24),
                  child: TextField(
                    controller: _controller,
                    focusNode: focusNode,
                    enabled: widget.enabled,
                    keyboardType: TextInputType.number,
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.right,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(7),
                    ],
                    onChanged: (v) {
                      setState(() {});
                      widget.onChanged?.call(v.isEmpty ? null : int.parse(v));
                    },
                    cursorColor: c.borderFocus,
                    style: AppText.amountFieldNumber.copyWith(
                      color: widget.enabled ? numberColor : c.textDisabled,
                    ),
                    decoration: bareInputDecoration('0', c.textTertiary, AppText.amountFieldNumber),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(widget.symbol, style: AppText.amountFieldSymbol.copyWith(color: numberColor)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Read-only look of a field that opens a picker (see `showAppOptionsSheet`).
class AppSelectField extends StatefulWidget {
  const AppSelectField({
    super.key,
    this.label,
    this.hint = 'בחרו אפשרות',
    this.helper,
    this.errorText,
    this.value,
    this.leadingIcon,
    required this.onTap,
    this.enabled = true,
  });

  final String? label;
  final String hint;
  final String? helper;
  final String? errorText;
  final String? value;
  final IconData? leadingIcon;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  State<AppSelectField> createState() => _AppSelectFieldState();
}

class _AppSelectFieldState extends State<AppSelectField> {
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final filled = widget.value != null;
    return Pressable(
      onTap: widget.enabled ? widget.onTap : null,
      semanticLabel: widget.label,
      builder: (_, pressed) => FieldFrame(
        label: widget.label,
        helper: widget.helper,
        error: widget.errorText,
        enabled: widget.enabled,
        focused: pressed,
        child: Row(
          children: [
            if (widget.leadingIcon != null) ...[
              Icon(widget.leadingIcon, color: widget.enabled ? c.iconSecondary : c.iconDisabled),
              const SizedBox(width: Space.sm),
            ],
            Expanded(
              child: Text(
                widget.value ?? widget.hint,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.bodyMedium.copyWith(
                  color: !widget.enabled
                      ? c.textDisabled
                      : filled
                      ? c.textPrimary
                      : c.textTertiary,
                ),
              ),
            ),
            Icon(AppIcons.chevronDown, color: widget.enabled ? c.iconSecondary : c.iconDisabled),
          ],
        ),
      ),
    );
  }
}
