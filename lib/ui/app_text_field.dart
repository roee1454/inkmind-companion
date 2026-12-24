import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_desk.dart';
import 'app_phone.dart';
import 'app_field.dart';
import 'app_icons.dart';
import 'motion/ink_squiggle.dart';
import 'pressable.dart';
import 'app_glyph.dart';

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


/// Keeps digits only (at most [maxDigits]) and groups them in thousands: 1250 → 1,250.
class ThousandsSeparatorFormatter extends TextInputFormatter {
  const ThousandsSeparatorFormatter({this.maxDigits = 7});
  final int maxDigits;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length > maxDigits) digits = digits.substring(0, maxDigits);
    digits = digits.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    final out = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) out.write(',');
      out.write(digits[i]);
    }
    final text = out.toString();
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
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
    this.currency,
    this.onAmountChanged,
    this.autofocus = false,
  });

  /// A money input: whole numbers with thousands separators and the [symbol] beside them, e.g. "₪ 1,250".
  const AppTextField.currency({
    Key? key,
    String? label,
    String? hint = '0',
    String? helper,
    String? errorText,
    TextEditingController? controller,
    bool enabled = true,
    String symbol = '₪',
    ValueChanged<int?>? onAmountChanged,
    ValueChanged<String>? onSubmitted,
    TextInputAction? textInputAction,
    bool autofocus = false,
  }) : this(
         key: key,
         label: label,
         hint: hint,
         helper: helper,
         errorText: errorText,
         controller: controller,
         enabled: enabled,
         currency: symbol,
         onAmountChanged: onAmountChanged,
         onSubmitted: onSubmitted,
         textInputAction: textInputAction,
         autofocus: autofocus,
       );

  /// The whole number in a currency text field's text ("1,250" → 1250), or null when empty.
  static int? parseAmount(String text) {
    final digits = text.replaceAll(RegExp(r'[^0-9]'), '');
    return digits.isEmpty ? null : int.parse(digits);
  }

  final String? label;
  final String? hint;
  final String? helper;
  final String? errorText;
  final TextEditingController? controller;
  final AppGlyph? leadingIcon;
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

  /// Currency symbol; set (see [AppTextField.currency]) to turn the field into a money input.
  final String? currency;

  /// Called with the whole amount (null when empty) for a currency field.
  final ValueChanged<int?>? onAmountChanged;

  /// Take the keyboard on first build, for the one field of a box that opens on demand.
  final bool autofocus;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> with _FocusTracking {
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final money = widget.currency != null;
    return FieldFrame(
      label: widget.label,
      helper: widget.helper,
      error: widget.errorText,
      enabled: widget.enabled,
      focused: focused,
      child: Row(
        children: [
          if (money) ...[
            Text(widget.currency!, style: AppText.labelLarge.copyWith(color: widget.enabled ? c.textSecondary : c.textDisabled)),
            const SizedBox(width: Space.sm),
          ],
          if (widget.leadingIcon != null) ...[
            AppGlyphIcon(widget.leadingIcon!, color: widget.enabled ? c.iconSecondary : c.iconDisabled),
            const SizedBox(width: Space.sm),
          ],
          Expanded(
            child: TextField(
              controller: widget.controller,
              focusNode: focusNode,
              enabled: widget.enabled,
              autofocus: widget.autofocus,
              obscureText: widget.obscureText,
              keyboardType: money ? TextInputType.number : widget.keyboardType,
              textInputAction: widget.textInputAction,
              inputFormatters: money ? [const ThousandsSeparatorFormatter()] : null,
              onChanged: money
                  ? (v) {
                      widget.onChanged?.call(v);
                      widget.onAmountChanged?.call(AppTextField.parseAmount(v));
                    }
                  : widget.onChanged,
              onSubmitted: widget.onSubmitted,
              autofillHints: widget.autofillHints,
              textDirection: widget.ltr || money ? TextDirection.ltr : null,
              textAlign: widget.ltr || money ? TextAlign.start : TextAlign.start,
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
    this.ltr = false,
    this.enforceMax = true,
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

  /// The text is in a left-to-right language (a message in English): it starts at the left, the label stays where it is.
  final bool ltr;
  /// False lets the text run past [maxLength] and counts it in the danger colour: a long paste is never cut without a
  /// word, and the form that owns the field refuses to save it.
  final bool enforceMax;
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
            textDirection: widget.ltr ? TextDirection.ltr : null,
            maxLengthEnforcement: widget.enforceMax ? null : MaxLengthEnforcement.none,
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
            style: _controller.text.length > widget.maxLength
                ? AppText.caption.copyWith(color: c.textDanger, fontWeight: FontWeight.w700)
                : context.meta.copyWith(color: c.textTertiary),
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
    this.autofocus = false,
    this.bare = false,
  });

  final String hint;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final bool enabled;

  /// Take the keyboard on first build, for a field that opens on demand.
  final bool autofocus;

  /// Without a frame of its own, as the head of a box that is all about the search.
  final bool bare;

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
    final field = Row(
      children: [
        AppGlyphIcon(AppIcons.search, color: c.iconSecondary),
        const SizedBox(width: Space.sm),
        Expanded(
          child: TextField(
            controller: _controller,
            focusNode: focusNode,
            enabled: widget.enabled,
            autofocus: widget.autofocus,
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
            builder: (_, _) => AppGlyphIcon(AppIcons.close, size: 20, color: c.iconSecondary),
          ),
      ],
    );
    if (widget.bare) return SizedBox(height: 60, child: field);
    return FieldFrame(
      enabled: widget.enabled,
      focused: focused,
      radius: Radii.full,
      fill: focused ? c.bgSurface : context.onDesk ? (context.onCard ? c.bgCanvas : c.bgSurface) : context.onPhone ? c.bgSurface : c.bgSubtle,
      child: field,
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
    this.autofocus = false,
  });

  final String label;
  final String? helper;
  final String? errorText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final bool enabled;
  final bool autofocus;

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
              autofocus: widget.autofocus,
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

/// Money input in whole currency units: a small symbol beside a big number. In the computer's card look it is a field like
/// the others.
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
    final desk = context.onDesk;
    final number = desk ? AppText.labelLarge : AppText.amountFieldNumber;
    return FieldFrame(
      label: widget.label,
      helper: widget.helper,
      error: widget.errorText,
      enabled: widget.enabled,
      focused: focused,
      height: desk ? Sizes.controlMd : 80,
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
                  constraints: BoxConstraints(minWidth: desk ? 10 : 24),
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
                    style: number.copyWith(
                      color: widget.enabled ? numberColor : c.textDisabled,
                    ),
                    decoration: bareInputDecoration('0', c.textTertiary, number),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(widget.symbol, style: (desk ? number : AppText.amountFieldSymbol).copyWith(color: numberColor)),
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
    this.semanticLabel,
    this.busy = false,
    this.open = false,
    this.endIcon,
  });

  final String? label;
  final String hint;
  final String? helper;
  final String? errorText;
  final String? value;
  final AppGlyph? leadingIcon;
  final VoidCallback? onTap;
  final bool enabled;

  /// What a screen reader calls the field when its name stands beside it and not in [label].
  final String? semanticLabel;

  /// The choice is being saved: a spinner stands in the arrow's place.
  final bool busy;

  /// What it opens hangs under it now.
  final bool open;

  /// In place of the arrow, for a field that opens something of its own kind (a calendar page).
  final AppGlyph? endIcon;

  @override
  State<AppSelectField> createState() => _AppSelectFieldState();
}

class _AppSelectFieldState extends State<AppSelectField> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final filled = widget.value != null;
    final desk = context.onDesk;
    return Pressable(
      onTap: widget.enabled ? widget.onTap : null,
      semanticLabel: widget.semanticLabel ?? widget.label,
      // In the card look only the box lights up, not the name above it.
      hoverTint: !desk,
      onFocusLit: desk ? (v) => setState(() => _focused = v) : null,
      builder: (_, pressed) => FieldFrame(
        label: widget.label,
        helper: widget.helper,
        error: widget.errorText,
        enabled: widget.enabled,
        focused: pressed || widget.open || (desk && _focused),
        child: Row(
          children: [
            if (widget.leadingIcon != null) ...[
              AppGlyphIcon(widget.leadingIcon!, color: widget.enabled ? c.iconSecondary : c.iconDisabled),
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
            if (widget.busy)
              InkSquiggle(width: 26, strokeWidth: 2, color: c.textLink, plateColor: c.textLink.withValues(alpha: 0.3))
            else
              AppGlyphIcon(widget.endIcon ?? AppIcons.chevronDown, color: widget.enabled ? c.iconSecondary : c.iconDisabled),
          ],
        ),
      ),
    );
  }
}
