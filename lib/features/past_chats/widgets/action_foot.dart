import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../settings/widgets/settings_frame.dart' show SettingsFoot;

/// The bar at the foot of a page: a line that says what the button is about to do, the button, and at most one other way.
/// Whole width and one under the other on a phone, side by side on a computer.
class ActionFoot extends StatelessWidget {
  const ActionFoot({super.key, this.note, required this.label, required this.onPressed, this.loading = false, this.otherLabel, this.onOther});

  final String? note;
  final String label;

  /// Where the button is, for a menu that opens from it. Null switches it off.
  final ValueChanged<Rect?>? onPressed;
  final bool loading;
  final String? otherLabel;
  final ValueChanged<Rect?>? onOther;

  @override
  Widget build(BuildContext context) {
    final c = context.colors, card = context.onCard;
    Widget button(String label, ValueChanged<Rect?>? onPressed, AppButtonStyle style, {bool loading = false}) => Builder(
      builder: (context) => AppButton(
        label: label,
        style: style,
        expand: !card,
        loading: loading,
        onPressed: onPressed == null || loading ? null : () => onPressed(_placeOf(context)),
      ),
    );
    final buttons = [
      button(label, onPressed, AppButtonStyle.primary, loading: loading),
      if (otherLabel != null) button(otherLabel!, loading ? null : onOther, card ? AppButtonStyle.secondary : AppButtonStyle.tertiary),
    ];
    final words = note == null ? null : Text(note!, textAlign: card ? TextAlign.start : TextAlign.center, style: context.under.copyWith(color: c.textSecondary));
    return SettingsFoot(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.sm,
        children: [
          if (card)
            Wrap(
              spacing: Space.sm,
              runSpacing: Space.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [...buttons, if (words != null) Padding(padding: const EdgeInsetsDirectional.only(start: Space.sm), child: words)],
            )
          else ...[?words, ...buttons],
        ],
      ),
    );
  }

  static Rect? _placeOf(BuildContext context) {
    final box = context.findRenderObject() as RenderBox?;
    return box == null || !box.hasSize ? null : box.localToGlobal(Offset.zero) & box.size;
  }
}
