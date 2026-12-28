import 'dart:io';
import 'dart:ui' as ui;

import 'package:chat_export/screens/export_page.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inkmind_ui/theme/app_theme.dart';
import 'package:inkmind_ui/ui/ui.dart';
import 'package:material_ui/material_ui.dart';

import 'every_step.dart';
import 'stand_ins.dart';

/// `PICTURES=/some/folder flutter test test/screens_test.dart` also leaves a picture of every step there.
final _pictures = Platform.environment['PICTURES'];

Future<void> _loadFonts() async {
  for (final family in ['Heebo', 'SecularOne', 'JetBrainsMono']) {
    await (FontLoader(family)..addFont(rootBundle.load('assets/fonts/$family.ttf'))).load();
  }
}

void main() {
  setUpAll(_loadFonts);

  for (final MapEntry(key: name, value: (step, tools)) in everyStep.entries) {
    for (final (look, size, theme) in [
      ('window', const Size(1040, 700), AppTheme.light),
      ('small', const Size(640, 560), AppTheme.light),
      ('dark', const Size(1040, 700), AppTheme.dark),
    ]) {
      testWidgets('$name stands in a $look window', (tester) async {
        tester.view
          ..physicalSize = size * 2
          ..devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        final key = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: theme,
              locale: const Locale('he'),
              supportedLocales: const [Locale('he')],
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              home: DeskScope(
                desk: Desk.page,
                child: ExportPage(session: StillSession(step, tools: tools)),
              ),
            ),
          ),
        );
        // Every step has one main thing to do at most.
        expect(tester.widgetList<AppButton>(find.byType(AppButton)).where((b) => b.style == AppButtonStyle.primary).length, lessThan(2));
        for (var i = 0; i < 12; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5))); // the icons are read from files
          await tester.pump(const Duration(milliseconds: 200));
        }
        if (_pictures case final folder?) {
          final picture = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          await tester.runAsync(() async {
            final image = await picture.toImage(pixelRatio: 2);
            final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
            await File('$folder/$look-$name.png').writeAsBytes(bytes!.buffer.asUint8List());
          });
        }
        await tester.pumpWidget(const SizedBox());
      });
    }
  }
}
