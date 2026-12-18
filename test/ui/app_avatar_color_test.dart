import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:companion/theme/app_colors.dart';
import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';

Color? fill(WidgetTester tester) {
  final box = tester.widget<Container>(find.byType(Container).first).decoration! as BoxDecoration;
  return box.color;
}

Future<Color?> colorOf(WidgetTester tester, String? key) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: AppAvatar(initials: 'דל', colorKey: key)),
    ),
  );
  return fill(tester);
}

void main() {
  testWidgets('the same customer always gets the same colour', (tester) async {
    final a = await colorOf(tester, 'דנה לוי');
    final b = await colorOf(tester, 'דנה לוי');
    expect(a, b);
  });

  testWidgets('without a colour key the avatar keeps the brand colour', (tester) async {
    final plain = await colorOf(tester, null);
    expect(plain, AppTheme.light.extension<AppColors>()!.bgAccentSubtle);
  });

  testWidgets('different customers do not all share one colour', (tester) async {
    final colors = <Color?>{};
    for (final name in ['דנה לוי', 'אורי כהן', 'מאיה אבן', 'יוסי שרון', 'נועה בר', 'רן גל']) {
      colors.add(await colorOf(tester, name));
    }
    expect(colors.length, greaterThan(2));
  });
}
