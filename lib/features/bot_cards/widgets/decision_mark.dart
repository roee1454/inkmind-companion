import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../logic/decisions.dart';

/// The icon of a decision type. The type's colour sits only on this mark and on the question line, so a long list
/// stays quiet and the eye still finds the kind.
IconData decisionIcon(DecisionType t) => switch (t) {
  DecisionType.call => AppIcons.bot,
  DecisionType.draft => AppIcons.edit,
  DecisionType.estimate => AppIcons.price,
  DecisionType.approval => AppIcons.calendar,
  DecisionType.proof => AppIcons.wallet,
  DecisionType.healthForm => AppIcons.health,
  DecisionType.settlement => AppIcons.deposit,
};

/// Background and foreground of a type's mark, from the semantic colours: red only for a customer waiting for a human.
(Color, Color) decisionColors(AppColors c, DecisionType t) => switch (t) {
  DecisionType.call => (c.bgDangerSubtle, c.textDanger),
  DecisionType.estimate => (c.bgAccentSubtle, c.textLink),
  DecisionType.approval => (c.bgSubtle, c.textBrand),
  DecisionType.proof => (c.bgSuccessSubtle, c.textSuccess),
  DecisionType.healthForm => (c.bgWarningSubtle, c.textWarning),
  DecisionType.draft || DecisionType.settlement => (c.bgSubtle, c.textSecondary),
};

/// A round mark with the type's icon.
class DecisionMark extends StatelessWidget {
  const DecisionMark(this.type, {super.key, this.size = 22, this.ring});

  final DecisionType type;
  final double size;

  /// An outline in this colour, when the mark sits on an avatar.
  final Color? ring;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = decisionColors(context.colors, type);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: ring == null ? null : Border.all(color: ring!, width: 2),
      ),
      child: Icon(decisionIcon(type), size: size * 0.55, color: fg),
    );
  }
}

/// The customer's initials with the type's mark on the corner.
class DecisionAvatar extends StatelessWidget {
  const DecisionAvatar({super.key, required this.initials, required this.type});

  final String initials;
  final DecisionType type;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      AppAvatar(initials: initials),
      PositionedDirectional(bottom: -4, end: -6, child: DecisionMark(type, ring: context.colors.bgCanvas)),
    ],
  );
}
