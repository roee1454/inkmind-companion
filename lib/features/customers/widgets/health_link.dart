import 'package:material_ui/material_ui.dart';

import '../../../ui/ui.dart';
import '../data/customer_models.dart';
import '../logic/customer_format.dart';
import 'customer_widgets.dart';

/// The customer's health declaration as a row of related things: its state, what to be careful with, and a click away
/// every answer. One that was never filled in has nothing to open.
AppLinkRow healthLinkRow(BuildContext context, Customer customer) {
  final (state, _) = healthState(customer);
  final answers = customer.healthAnswers.length;
  final allergies = customer.allergies?.trim() ?? '';
  final filled = customer.healthSigned || answers > 0;
  return AppLinkRow(
    icon: customer.healthSigned ? AppIcons.healthSigned : AppIcons.shield,
    label: 'הצהרת בריאות',
    value: customer.healthDate == null || !customer.healthSigned ? state : '$state · ${dateText(customer.healthDate!)}',
    detail: [
      if (allergies.isNotEmpty) 'אלרגיות: $allergies',
      if (answers > 0) 'כל $answers התשובות',
    ].join(' · ').nullIfEmpty,
    onTap: filled ? () => showHealthDeclarationSheet(context, customer) : null,
  );
}

extension on String {
  String? get nullIfEmpty => isEmpty ? null : this;
}
