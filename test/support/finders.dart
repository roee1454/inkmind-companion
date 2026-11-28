import 'package:companion/ui/ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The text input inside an [AppTextField] or [AppPasswordField] found by its label.
Finder inputLabelled(String label) {
  final text = find.widgetWithText(AppTextField, label);
  final password = find.widgetWithText(AppPasswordField, label);
  final owner = text.evaluate().isNotEmpty ? text : password;
  return find.descendant(of: owner, matching: find.byType(EditableText));
}

/// While a page transition runs the old page is still in the tree; the newest input is the last one.
Future<void> type(WidgetTester tester, String label, String value) => tester.enterText(inputLabelled(label).last, value);

Finder button(String label) => find.widgetWithText(AppButton, label);
