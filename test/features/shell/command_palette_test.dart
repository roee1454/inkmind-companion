import 'dart:async';
import 'dart:ui' show Size;

import 'package:companion/app/app_router.dart';
import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/customers/state/customers_state.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show TextField;

import '../../support/fakes.dart';
import '../../support/test_app.dart';

class _Customers extends CustomerListController {
  _Customers(this.answer);

  final Future<CustomerListState> Function() answer;

  @override
  Future<CustomerListState> build() => answer();
}

Future<void> _search(WidgetTester tester, String words) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  await settle(tester);
  await tester.enterText(find.byType(TextField).last, words);
  await settle(tester);
}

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

  testWidgets('it says which list is still loading, and drops the line once the list is here', (tester) async {
    final answer = Completer<CustomerListState>();
    final app = TestApp(store: MemoryTokenStore(token: 'r'), overrides: [customerListProvider.overrideWith(() => _Customers(() => answer.future))]);
    await app.pump(tester, size: const Size(1440, 900));
    await _search(tester, 'אין כזה שם');
    expect(find.textContaining('עוד מחפשים ב'), findsOneWidget);
    expect(find.textContaining('לקוחות…'), findsOneWidget);
    answer.complete(const CustomerListState(items: []));
    await settle(tester);
    expect(find.textContaining('לקוחות…'), findsNothing);
  });

  testWidgets('a list that did not load is said, not taken for "nothing found"', (tester) async {
    final app = TestApp(store: MemoryTokenStore(token: 'r'), overrides: [customerListProvider.overrideWith(() => _Customers(() async => throw AppError.network))]);
    await app.pump(tester, size: const Size(1440, 900));
    await _search(tester, 'אין כזה שם');
    expect(find.descendant(of: find.byType(AppBanner), matching: find.textContaining('לקוחות')), findsOneWidget);
    expect(find.text('ניסיון חוזר'), findsWidgets);
  });
}
