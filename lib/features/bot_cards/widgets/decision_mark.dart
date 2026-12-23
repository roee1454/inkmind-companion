import 'package:material_ui/material_ui.dart';

import '../../../ui/ui.dart';
import '../logic/decisions.dart';

/// The icon of a decision type, on its [ToneMark].
AppGlyph decisionIcon(DecisionType t) => switch (t) {
  DecisionType.call => AppIcons.bot,
  DecisionType.question => AppIcons.helpCircle,
  DecisionType.draft => AppIcons.edit,
  DecisionType.estimate => AppIcons.price,
  DecisionType.approval => AppIcons.calendar,
  DecisionType.proof => AppIcons.wallet,
  DecisionType.healthForm => AppIcons.health,
  DecisionType.settlement => AppIcons.deposit,
};

/// The tone of a decision type: red only for a customer who waits for a human.
MarkTone decisionTone(DecisionType t) => switch (t) {
  DecisionType.call => MarkTone.danger,
  DecisionType.question => MarkTone.warning,
  DecisionType.estimate => MarkTone.info,
  DecisionType.approval => MarkTone.brand,
  DecisionType.proof => MarkTone.success,
  DecisionType.healthForm => MarkTone.warning,
  DecisionType.draft || DecisionType.settlement => MarkTone.neutral,
};

/// The customer's initials with the decision type's mark on the corner. [blackened] for a blacklisted customer.
Widget decisionAvatar(String initials, DecisionType t, {String? colorKey, bool blackened = false}) =>
    MarkedAvatar(initials: initials, icon: decisionIcon(t), tone: decisionTone(t), colorKey: colorKey, blackened: blackened);
