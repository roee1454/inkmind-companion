import 'package:material_ui/material_ui.dart';

import '../../../ui/ui.dart';
import '../../chats/logic/chat_format.dart' show initialsOf;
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
  DecisionType.arrival => AppIcons.clock,
};

/// The tone of a decision type: red only for a customer who waits for a human.
MarkTone decisionTone(DecisionType t) => switch (t) {
  DecisionType.call => MarkTone.danger,
  DecisionType.question => MarkTone.warning,
  DecisionType.estimate => MarkTone.info,
  DecisionType.approval => MarkTone.brand,
  DecisionType.proof => MarkTone.success,
  DecisionType.healthForm => MarkTone.warning,
  DecisionType.arrival => MarkTone.info,
  DecisionType.draft || DecisionType.settlement => MarkTone.neutral,
};

/// On a computer only a customer who waits for a person, and what should be looked at before it is approved, have a colour
/// of their own.
MarkTone deskDecisionTone(Decision d) => switch (d.type) {
  DecisionType.call => MarkTone.danger,
  DecisionType.question => MarkTone.warning,
  DecisionType.healthForm when d.card?.flagged == true => MarkTone.warning,
  _ => MarkTone.brand,
};

/// The avatar of a decision on a computer: in its row ([ring] is the row's own colour while it is open), or [large] in its
/// head.
Widget deskDecisionAvatar(Decision d, {bool blackened = false, bool large = false, Color? ring}) => MarkedAvatar(
  initials: d.named ? initialsOf(d.card?.customerName ?? d.customerName) : null,
  icon: decisionIcon(d.type),
  tone: deskDecisionTone(d),
  colorKey: d.customerId,
  blackened: blackened,
  size: large ? AvatarSize.large : AvatarSize.medium,
  ring: ring,
);

/// The customer's initials with the decision type's mark on the corner. [blackened] for a blacklisted customer.
Widget decisionAvatar(String initials, DecisionType t, {String? colorKey, bool blackened = false}) =>
    MarkedAvatar(initials: initials, icon: decisionIcon(t), tone: decisionTone(t), colorKey: colorKey, blackened: blackened);
