import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';

void main() {
  testWidgets('a list under the top bar starts right under it on a phone with a notch', (tester) async {
    Widget page(bool wrapped) => MaterialApp(
      theme: AppTheme.light,
      home: MediaQuery(
        data: const MediaQueryData(size: Size(390, 844), padding: EdgeInsets.only(top: 59)),
        child: Scaffold(
          body: Column(
            children: [
              AppTopBar(title: 'שיחות', tabs: const [AppTabData('הכל'), AppTabData('בוט')], index: 0, onChanged: (_) {}),
              Expanded(
                child: wrapped
                    ? UnderTopBar(child: ListView(children: const [SizedBox(key: Key('first'), height: 50)]))
                    : ListView(children: const [SizedBox(key: Key('first'), height: 50)]),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpWidget(page(false));
    final bare = tester.getTopLeft(find.byKey(const Key('first'))).dy;
    final bar = tester.getBottomLeft(find.byType(AppTopBar)).dy;
    expect(bare - bar, 59, reason: 'without the wrapper the list leaves a band of the status bar height');
    await tester.pumpWidget(page(true));
    expect(tester.getTopLeft(find.byKey(const Key('first'))).dy, tester.getBottomLeft(find.byType(AppTopBar)).dy);
  });
}
