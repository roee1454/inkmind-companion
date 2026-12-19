import 'dart:ui' show Size;

import 'package:companion/app/app_router.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show TextField;

import '../../support/fakes.dart';
import '../../support/test_app.dart';

void main() {
  testWidgets('Ctrl+K on a computer opens the palette; typing narrows it and Enter opens the chosen page', (tester) async {
    final app = TestApp(store: MemoryTokenStore(token: 'r'));
    await app.pump(tester, size: const Size(1440, 900));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await settle(tester);
    expect(find.byType(AppSearchField), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, 'הגדר');
    await settle(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(tester);
    // On a computer the settings open with their first page beside the list.
    expect(app.location, '/settings/whatsapp');
    expect(find.byType(AppSearchField), findsNothing, reason: 'the palette closes once it opened something');
    expect(app.container.read(routerProvider).routerDelegate.currentConfiguration.uri.path, '/settings/whatsapp');
  });
}
