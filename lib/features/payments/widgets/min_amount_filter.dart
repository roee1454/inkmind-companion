import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../logic/payment_format.dart';
import '../state/payments_state.dart';

/// "Show only amounts of at least this much", shared by the sheet of a phone and the small box of a computer. The choice
/// is kept in [paymentsMinAmountProvider]; clearing it shows everything again.
mixin MinAmountForm<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  void close();

  late final int? _saved = ref.read(paymentsMinAmountProvider);
  late final _controller = TextEditingController(text: _saved == null ? '' : formatAmount(_saved));
  late int? value = _saved;

  /// There is something to clear.
  bool get clears => _saved != null || value != null;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void apply(int? v) {
    ref.read(paymentsMinAmountProvider.notifier).set(v);
    close();
  }

  Widget amountField({bool autofocus = false, ValueChanged<String>? onSubmitted}) => AppTextField.currency(
    label: 'סכום מינימלי',
    helper: 'חובות ומקדמות מתחת לסכום הזה יוסתרו.',
    controller: _controller,
    autofocus: autofocus,
    onSubmitted: onSubmitted,
    onAmountChanged: (v) => setState(() => value = v),
  );
}

/// The amount filter on a computer: a button beside the search that opens a small box under itself. While it filters, the
/// button says from which sum.
class MinAmountButton extends ConsumerWidget {
  const MinAmountButton({super.key});

  static const _label = 'סינון לפי סכום';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final min = ref.watch(paymentsMinAmountProvider);
    return AppPopover(
      atEnd: true,
      panel: (context, close) => _MinAmountPanel(onClose: close),
      builder: (context, toggle, _) => min == null
          ? AppIconButton(icon: AppIcons.sliders, onPressed: toggle, semanticLabel: _label)
          : Pressable(
              onTap: toggle,
              borderRadius: 18,
              semanticLabel: '$_label, מ־${sumText(min)}',
              builder: (_, _) => Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(color: c.bgAccentSubtle, borderRadius: Radii.circular(18)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: Space.sm,
                  children: [
                    AppGlyphIcon(AppIcons.sliders, size: 18, color: c.textLink),
                    Text('מ־${sumText(min)}', style: AppText.labelMedium.copyWith(color: c.textLink)),
                  ],
                ),
              ),
            ),
    );
  }
}

class _MinAmountPanel extends ConsumerStatefulWidget {
  const _MinAmountPanel({required this.onClose});
  final VoidCallback onClose;

  @override
  ConsumerState<_MinAmountPanel> createState() => _MinAmountPanelState();
}

class _MinAmountPanelState extends ConsumerState<_MinAmountPanel> with MinAmountForm<_MinAmountPanel> {
  @override
  void close() => widget.onClose();

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 292,
    // The box is a menu to Flutter, and a menu keeps the arrow keys for itself: the field gets them back.
    child: DefaultTextEditingShortcuts(
      child: Padding(
        padding: const EdgeInsets.all(Space.xs),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(MinAmountButton._label, style: AppText.titleSmall.copyWith(color: context.colors.textBrand)),
            const SizedBox(height: Space.md),
            amountField(autofocus: true, onSubmitted: (_) => apply(value)),
            const SizedBox(height: Space.lg),
            Wrap(
              spacing: Space.sm,
              runSpacing: Space.sm,
              children: [
                AppButton(label: 'הצגת התוצאות', size: AppButtonSize.small, onPressed: () => apply(value)),
                AppButton(label: clears ? 'ניקוי הסינון' : 'ביטול', style: AppButtonStyle.tertiary, size: AppButtonSize.small, onPressed: clears ? () => apply(null) : close),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
