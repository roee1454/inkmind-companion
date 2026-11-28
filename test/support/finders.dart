import 'package:companion/ui/ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The text input inside an [AppTextField] found by its label.
Finder inputLabelled(String label) {
  return find.descendant(of: find.widgetWithText(AppTextField, label), matching: find.byType(EditableText));
}

/// While a page transition runs the old page is still in the tree; the newest input is the last one.
Future<void> type(WidgetTester tester, String label, String value) => tester.enterText(inputLabelled(label).last, value);

Finder button(String label) => find.widgetWithText(AppButton, label);

/// Types into the one-time code field; the sixth digit submits, as for a user.
Future<void> typeCode(WidgetTester tester, String value) =>
    tester.enterText(find.descendant(of: find.byType(AppCodeField).last, matching: find.byType(EditableText)), value);
